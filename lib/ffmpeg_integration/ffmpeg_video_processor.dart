import 'dart:io';
import 'dart:math';
import 'dart:convert'; // JSON 파싱을 위해 추가
import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart'; // compute 함수 사용을 위해 추가
import 'package:flutter/material.dart' show Alignment;
import 'package:path/path.dart' as path;
import 'ffmpeg_bindings.dart';
import 'video_processor.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:image/image.dart' as img;

// compute 함수에 전달될 데이터 구조체
class _FFmpegExecutionParams {
  final String videoPath;
  final String outputPath;
  final String? filterDesc;
  final String videoCodec;
  final String audioCodec;

  _FFmpegExecutionParams({
    required this.videoPath,
    required this.outputPath,
    this.filterDesc, // 필터는 없을 수도 있으므로 nullable
    required this.videoCodec,
    required this.audioCodec,
  });
}

// compute 함수에 의해 백그라운드 Isolate에서 실행될 최상위 함수
Future<VideoProcessingResult> _executeFFmpegInBackground(_FFmpegExecutionParams params) async {
  // 백그라운드 Isolate에서는 새로운 바인딩 객체를 생성해야 합니다.
  final bindings = FFmpegBindings();
  print('Executing FFmpeg in background isolate for output: ${params.outputPath}');

  try {
    // 네이티브 FFmpeg 명령 실행
    final returnCode = bindings.executeCommand(
      inputFile: params.videoPath,
      outputFile: params.outputPath,
      filterDesc: params.filterDesc,
      videoCodec: params.videoCodec,
      audioCodec: params.audioCodec,
      // 필요한 경우 추가 옵션 전달 (quality 등)
    );

    // 실행 결과 확인
    if (returnCode == 0) {
      final outputFile = File(params.outputPath);
      // 파일 존재 및 크기 확인
      if (await outputFile.exists() && await outputFile.length() > 0) {
        print('Background FFmpeg execution successful. Output: ${params.outputPath}');
        return VideoProcessingResult.success(params.outputPath);
      } else {
        print('Background FFmpeg execution returned 0, but output file is missing or empty.');
        // 실패 시 생성된 불완전한 파일 삭제 시도
        if (await outputFile.exists()) {
          await outputFile.delete();
        }
        return VideoProcessingResult.failure('FFmpeg execution failed: Output file error');
      }
    } else {
      print('Background FFmpeg execution failed with return code: $returnCode');
      // 실패 시 생성된 불완전한 파일 삭제 시도
      final outputFile = File(params.outputPath);
       if (await outputFile.exists()) {
          await outputFile.delete();
        }
      return VideoProcessingResult.failure('FFmpeg execution failed with code $returnCode');
    }
  } catch (e, stacktrace) {
    print('Error executing FFmpeg command in background isolate: $e\n$stacktrace');
     // 실패 시 생성된 불완전한 파일 삭제 시도
      final outputFile = File(params.outputPath);
       if (await outputFile.exists()) {
          await outputFile.delete();
        }
    return VideoProcessingResult.failure('FFmpeg execution failed in background: $e');
  }
}


class FFmpegVideoProcessor implements VideoProcessor {
  // final FFmpegBindings _bindings; // 인스턴스 변수 제거, 백그라운드에서 새로 생성

  // FFmpegVideoProcessor() : _bindings = FFmpegBindings(); // 생성자 수정

  @override
  Future<VideoProcessingResult> cropVideoToAspectRatio({
    required String videoPath,
    required String aspectRatio,
    required Alignment alignment,
    required String outputDir,
    int? quality, // 품질 파라미터 추가
    String? videoCodec,
    String? audioCodec, // 기본값 제거
    int? bitrate, // bitrate 파라미터 추가
  }) async {
    final inputFile = File(videoPath);
    if (!await inputFile.exists()) {
      return VideoProcessingResult.failure('Input video file does not exist: $videoPath');
    }

    // --- 1. 출력 파일 경로 생성 ---
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final inputFileName = path.basename(videoPath);
    final extension = path.extension(inputFileName);
    // 파일명에 aspectRatio 포함 (경로 구분자 ':' -> '-'로 변경)
    final outputFileName = 'cropped_${aspectRatio.replaceAll(':', '-')}_$timestamp$extension';
    final outputPath = path.join(outputDir, outputFileName);

    // --- 2. ffprobe 실행하여 비디오 정보 가져오기 ---
    // ffprobe는 비교적 빠르므로 메인 Isolate에서 실행. 필요시 이것도 compute로 분리 가능.
    final bindings = FFmpegBindings(); // ffprobe 실행 위해 임시 생성
    int inputWidth = 0;
    int inputHeight = 0;
    int rotation = 0; // 회전 정보 저장
    String? originalCodec;
    int? originalBitrate;
    // ... (기타 필요한 메타데이터 변수)

    // ffprobe 실행 (기존 로직과 유사하게 처리)
    final probeCommand = '-v quiet -print_format json -show_format -show_streams "$videoPath"';
    print('Running FFprobe on main isolate: $probeCommand');
    final probeOutput = bindings.runProbe(probeCommand);

    if (probeOutput != null) {
      try {
        final jsonData = json.decode(probeOutput);
        print('FFprobe Result: $jsonData');
        final streams = jsonData['streams'] as List<dynamic>?;
        if (streams != null) {
          for (final stream in streams) {
            if (stream['codec_type'] == 'video') {
              inputWidth = stream['width'] as int? ?? 0;
              inputHeight = stream['height'] as int? ?? 0;
              // 회전 메타데이터 파싱 (tags -> rotate)
              final tags = stream['tags'] as Map<String, dynamic>?;
              if (tags != null && tags.containsKey('rotate')) {
                rotation = int.tryParse(tags['rotate'].toString()) ?? 0;
              }
              originalCodec = stream['codec_name'] as String?;
              originalBitrate = int.tryParse(stream['bit_rate']?.toString() ?? '');
              // ... (기타 메타데이터 파싱)
              break; // 첫 번째 비디오 스트림 정보만 사용
            }
          }
        }
      } catch (e) {
        print('Error parsing FFprobe output: $e');
        return VideoProcessingResult.failure('Failed to parse video metadata');
      }
    } else {
      print('FFprobe failed to get video metadata.');
      return VideoProcessingResult.failure('Failed to get video metadata');
    }

    if (inputWidth <= 0 || inputHeight <= 0) {
      return VideoProcessingResult.failure('Invalid video dimensions found');
    }
    print('Video Info - Width: $inputWidth, Height: $inputHeight, Rotation: $rotation');

    // 회전에 따른 실제 계산용 너비/높이 조정
    int calcWidth = inputWidth;
    int calcHeight = inputHeight;
    if (rotation == 90 || rotation == 270) {
      calcWidth = inputHeight; // 너비와 높이 교환
      calcHeight = inputWidth;
    }

    // --- 3. 목표 비율 및 크롭 필터 계산 ---
    double targetRatioValue = 0.0;
    // ... (기존 aspectRatio 파싱 로직)
    if (aspectRatio == '1:1') {
      targetRatioValue = 1.0;
    } else if (aspectRatio == '4:5') {
      targetRatioValue = 4.0 / 5.0;
    } else if (aspectRatio == '16:9') {
       targetRatioValue = 16.0 / 9.0;
    } else {
       return VideoProcessingResult.failure('Unsupported aspect ratio: $aspectRatio');
    }

    String? filterDescription; // 최종 FFmpeg 필터 문자열

    // 16:9 비율이고 회전이 없는 경우 크롭 불필요
    if (aspectRatio == '16:9' && rotation == 0) {
      filterDescription = null;
    } else {
      int cropWidth = 0, cropHeight = 0, offsetX = 0, offsetY = 0;

      // 실제 계산된 너비/높이(calcWidth, calcHeight)를 기준으로 크롭 계산
      if (calcWidth / calcHeight > targetRatioValue) {
        // Pillarbox (너비 크롭)
        cropHeight = calcHeight;
        cropWidth = (calcHeight * targetRatioValue).round();
        // alignment.x 를 사용하여 오프셋 계산
        final totalOffsetX = calcWidth - cropWidth;
        offsetX = (totalOffsetX / 2 * (1 + alignment.x)).round();
        offsetX = max(0, min(calcWidth - cropWidth, offsetX)); // 범위 보장
        offsetY = 0;
      } else {
        // Letterbox (높이 크롭)
        cropWidth = calcWidth;
        cropHeight = (calcWidth / targetRatioValue).round();
         // alignment.y 를 사용하여 오프셋 계산
        final totalOffsetY = calcHeight - cropHeight;
        offsetY = (totalOffsetY / 2 * (1 + alignment.y)).round();
        offsetY = max(0, min(calcHeight - cropHeight, offsetY)); // 범위 보장
        offsetX = 0;
      }

      print('Calculated Crop Params - Size: ${cropWidth}x$cropHeight, Offset: ($offsetX, $offsetY) based on ${calcWidth}x$calcHeight');
      String baseFilter = "crop=$cropWidth:$cropHeight:$offsetX:$offsetY";

      // 회전 필터 추가 (필요한 경우)
      // 주의: VideoToolbox 같은 하드웨어 가속 코덱은 메타데이터로 회전을 처리할 수 있음.
      // FFmpeg 필터로 회전시키는 것이 항상 최선은 아닐 수 있음. 여기서는 기존 로직 유지.
      if (rotation != 0) {
        int transposeVal = -1; // transpose 값 초기화
        if (rotation == 90) transposeVal = 1;       // 90도 반시계방향
        else if (rotation == 270) transposeVal = 2;  // 90도 시계방향
        else if (rotation == 180) transposeVal = 3; // 180도 (잘 사용 안됨)

        if (transposeVal != -1) {
          // transpose 필터를 crop 필터 앞에 적용
          filterDescription = "transpose=$transposeVal,$baseFilter";
        } else {
           filterDescription = baseFilter; // 180도 회전 등은 크롭으로만 처리될 수 있음
        }
      } else {
        filterDescription = baseFilter; // 회전 없을 시 크롭만 적용
      }
       print('Generated Filter: $filterDescription');
    }


    // --- 4. 코덱 및 옵션 결정 ---
    final effectiveVideoCodec = videoCodec ?? (Platform.isIOS ? 'h264_videotoolbox' : 'h264_mediacodec');
    final effectiveAudioCodec = audioCodec ?? 'copy';
    // TODO: quality 파라미터를 네이티브 코드나 FFmpeg 옵션으로 전달하는 로직 추가 필요
    // 예: -qscale:v $quality (mpeg4) 또는 -crf $quality (h264) 등

    // --- 5. 네이티브 함수 호출 (compute 사용) ---
    print('Preparing to call native ffmpeg_execute via compute...');
    final params = _FFmpegExecutionParams(
      videoPath: videoPath,
      outputPath: outputPath,
      filterDesc: filterDescription, // 계산된 필터 전달
      videoCodec: effectiveVideoCodec,
      audioCodec: effectiveAudioCodec,
      // quality: quality, // 필요시 파라미터 클래스에 추가
    );

    // compute를 사용하여 백그라운드 Isolate에서 _executeFFmpegInBackground 실행
    final result = await compute(_executeFFmpegInBackground, params);

    // --- 6. 결과 반환 ---
    return result;
  }

  // --- 썸네일 생성 메서드 구현 추가 ---
  @override
  Future<String?> generateThumbnail({
    required String videoPath,
    required String outputDir,
    required int timeMs,
    // 인터페이스에 맞춰 파라미터 추가 (안드로이드에서는 사용 안 함)
    required double cropX,
    required double cropY,
    required double cropWidth,
    required double cropHeight,
    required String originalAspectRatio,
  }) async {
    if (!Platform.isAndroid) {
      print("generateThumbnail (FFmpeg) is only supported on Android in FFmpegVideoProcessor");
      return null; // 또는 에러 발생
    }

    // video_thumbnail 패키지 사용
    try {
      // 썸네일 출력 파일 경로 생성
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = '.jpg'; // 썸네일은 JPEG로 저장
      final outputFileName = 'thumbnail_${timestamp}_${timeMs}ms$extension';
      final outputFilePath = path.join(outputDir, outputFileName);
      
      print('Generating thumbnail with VideoThumbnail (Android): $videoPath at $timeMs ms');
      
      // 원본 썸네일 생성
      final thumbnailPath = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: outputDir,  // 파일 경로가 아닌 디렉토리 경로 전달
        imageFormat: ImageFormat.JPEG,
        quality: 75,
        timeMs: timeMs,
      );
      
      if (thumbnailPath != null && File(thumbnailPath).existsSync()) {
        // 원본 썸네일 정보 확인
        final bytes = await File(thumbnailPath).readAsBytes();
        final originalImage = img.decodeImage(bytes);
        
        if (originalImage != null) {
          print('Original thumbnail resolution: ${originalImage.width}x${originalImage.height}');
          
          // 원하는 비율로 크롭
          img.Image croppedImage;
          
          // 비율에 따라 크롭 계산
          if (originalAspectRatio == '1:1') {
            // 1:1 비율로 크롭
            final size = min(originalImage.width, originalImage.height);
            final x = (originalImage.width - size) ~/ 2;
            final y = (originalImage.height - size) ~/ 2;
            croppedImage = img.copyCrop(
              originalImage,
              x: x,
              y: y,
              width: size,
              height: size,
            );
          } else if (originalAspectRatio == '4:5') {
            // 4:5 비율로 크롭
            final width = originalImage.width;
            final height = (width * 5 / 4).round();
            if (height <= originalImage.height) {
              final y = (originalImage.height - height) ~/ 2;
              croppedImage = img.copyCrop(
                originalImage,
                x: 0,
                y: y,
                width: width,
                height: height,
              );
            } else {
              // 높이 기준으로 계산
              final height = originalImage.height;
              final width = (height * 4 / 5).round();
              final x = (originalImage.width - width) ~/ 2;
              croppedImage = img.copyCrop(
                originalImage,
                x: x,
                y: 0,
                width: width,
                height: height,
              );
            }
          } else if (originalAspectRatio == '16:9') {
            // 16:9 비율은 크롭하지 않고 원본 사용
            print('16:9 비율 비디오는 크롭하지 않고 원본 썸네일 사용');
            return thumbnailPath; // 원본 썸네일 경로 반환
          } else {
            // 기본값: 원본 사용
            croppedImage = originalImage;
          }
          
          // 크롭된 이미지 저장
          final croppedBytes = img.encodeJpg(croppedImage, quality: 90);
          final croppedPath = path.join(outputDir, 'cropped_$outputFileName');
          await File(croppedPath).writeAsBytes(croppedBytes);
          
          print('Cropped thumbnail resolution: ${croppedImage.width}x${croppedImage.height}');
          print('Cropped thumbnail saved to: $croppedPath');
          
          // 크롭된 이미지 경로 반환
          return croppedPath;
        } else {
          print('Failed to decode thumbnail image');
          return thumbnailPath; // 원본 반환
        }
      } else {
        print('VideoThumbnail generation failed or returned empty path.');
        return null;
      }
    } catch (e, stacktrace) {
      print('Error generating thumbnail with VideoThumbnail: $e\n$stacktrace');
      return null;
    }
  }
}

// AVRational 타입 처리를 위한 임시 구조체 또는 클래스 (실제 FFmpeg 헤더 바인딩 필요)
class AVRational {
  final int num;
  final int den;
  AVRational(this.num, this.den);
} 