import 'dart:io';
import 'dart:math';
import 'dart:convert'; // JSON 파싱을 위해 추가
import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart' show Alignment;
import 'package:path/path.dart' as path;
import 'ffmpeg_bindings.dart';
import 'video_processor.dart';

class FFmpegVideoProcessor implements VideoProcessor {
  final FFmpegBindings _bindings;

  FFmpegVideoProcessor() : _bindings = FFmpegBindings();

  @override
  Future<VideoProcessingResult> cropVideoToAspectRatio({
    required String videoPath,
    required String aspectRatio,
    required Alignment alignment,
    required String outputDir,
    int? quality,
    String? videoCodec,
    String? audioCodec = 'copy',
  }) async {
    final inputFile = File(videoPath);
    if (!await inputFile.exists()) {
      return VideoProcessingResult.failure('Input video file does not exist: $videoPath');
    }

    // --- 1. 출력 파일 경로 생성 (이전과 동일) ---
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final inputFileName = path.basename(videoPath);
    final extension = path.extension(inputFileName);
    final baseName = path.basenameWithoutExtension(inputFileName);
    final outputFileName = 'cropped_${aspectRatio.replaceAll(':', '-')}_$timestamp$extension';
    final outputPath = path.join(outputDir, outputFileName);

    // --- 2. ffprobe 실행하여 비디오 정보 가져오기 ---
    int inputWidth = 0;
    int inputHeight = 0;
    int rotation = 0;
    String? originalCodec;
    int? originalBitrate;

    final probeCommand = '-v quiet -print_format json -show_format -show_streams "$videoPath"';
    print('Running FFprobe: $probeCommand');
    final probeOutput = _bindings.runProbe(probeCommand);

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
              // 회전 정보 가져오기 (tags 안의 rotate 값)
              final tags = stream['tags'] as Map<String, dynamic>?;
              if (tags != null && tags.containsKey('rotate')) {
                rotation = int.tryParse(tags['rotate'].toString()) ?? 0;
              }
              originalCodec = stream['codec_name'] as String?;
              originalBitrate = int.tryParse(stream['bit_rate']?.toString() ?? '');
              break; // 첫 번째 비디오 스트림만 사용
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

    print('Video Info - Width: $inputWidth, Height: $inputHeight, Rotation: $rotation, Codec: $originalCodec, Bitrate: $originalBitrate');

    // 회전에 따른 실제 너비/높이 계산
    int actualWidth = inputWidth;
    int actualHeight = inputHeight;
    if (rotation == 90 || rotation == 270) {
      actualWidth = inputHeight;
      actualHeight = inputWidth;
      print('Rotated video detected. Actual dimensions: ${actualWidth}x$actualHeight');
    }

    // --- 3. 목표 비율 및 크롭 계산 (동적 값 사용) ---
    double targetRatioValue;
    if (aspectRatio == '1:1') {
      targetRatioValue = 1.0;
    } else if (aspectRatio == '4:5') {
      targetRatioValue = 4.0 / 5.0;
    } else if (aspectRatio == '16:9') {
      targetRatioValue = 16.0 / 9.0;
    } else {
      return VideoProcessingResult.failure('Unsupported aspect ratio: $aspectRatio');
    }

    String ffmpegCommand;

    if (aspectRatio == '16:9') {
      // --- 3a. 16:9 비율 (크롭 없음, 단순 복사) ---
      ffmpegCommand = '-y -i "$videoPath" -c copy "$outputPath"';
      print('FFmpeg Copy Command: $ffmpegCommand');
    } else {
      // --- 3b. 1:1 또는 4:5 비율 크롭 ---
      int cropWidth, cropHeight;
      int offsetX = 0, offsetY = 0;

      // 실제 비디오 크기(actualWidth, actualHeight)를 기준으로 계산
      if (targetRatioValue == 1.0) { // 1:1
        cropWidth = min(actualWidth, actualHeight);
        cropHeight = cropWidth;
        if (actualWidth > actualHeight) {
          offsetX = (actualWidth - cropWidth) ~/ 2;
        } else {
          final totalOffsetY = actualHeight - cropHeight;
          offsetY = (totalOffsetY / 2 * (1 + alignment.y)).round();
          offsetY = max(0, min(actualHeight - cropHeight, offsetY));
        }
      } else { // 4:5
        // 세로 영상(높이가 너비보다 큰 경우) 기준으로 4:5 계산 (기존 로직 유사)
        if (actualHeight >= actualWidth) {
            cropWidth = actualWidth;
            cropHeight = (actualWidth * 5.0 / 4.0).round();
            if (cropHeight > actualHeight) { // 계산된 높이가 실제보다 크면 조정
                cropHeight = actualHeight;
                cropWidth = (actualHeight * 4.0 / 5.0).round();
                offsetX = (actualWidth - cropWidth) ~/ 2;
                offsetY = 0;
            } else {
                final totalOffsetY = actualHeight - cropHeight;
                offsetY = (totalOffsetY / 2 * (1 + alignment.y)).round();
                offsetY = max(0, min(actualHeight - cropHeight, offsetY));
                offsetX = 0;
            }
        } else { // 가로 영상(너비가 높이보다 큰 경우) - 4:5는 세로형으로 가정, 일단 중앙 크롭
             cropHeight = actualHeight;
             cropWidth = (actualHeight * 4.0 / 5.0).round();
             if (cropWidth > actualWidth) {
                 cropWidth = actualWidth;
                 cropHeight = (actualWidth * 5.0 / 4.0).round();
                 offsetY = (actualHeight - cropHeight) ~/ 2;
                 offsetX = 0;
             } else {
                 final totalOffsetX = actualWidth - cropWidth;
                 offsetX = (totalOffsetX / 2).round(); // 가운데 정렬
                 offsetY = 0;
             }
        }
      }

      print('Crop Params - Size: ${cropWidth}x$cropHeight, Offset: ($offsetX, $offsetY)');

      // 비디오 필터 문자열 생성 (회전 고려)
      String videoFilter;
      if (rotation != 0 && rotation != 180) { // 90, 270도 회전 시 transpose 필요
        // 회전 값에 따른 transpose 파라미터 (FFmpeg 문서 참고)
        // 90도 시계방향: 1, 90도 반시계방향: 2
        int transposeVal = (rotation == 90) ? 1 : (rotation == 270 ? 2 : 0);
        if (transposeVal != 0) {
          videoFilter = 'transpose=$transposeVal,crop=$cropWidth:$cropHeight:$offsetX:$offsetY';
        } else { // 180도 등은 crop만
          videoFilter = 'crop=$cropWidth:$cropHeight:$offsetX:$offsetY';
        }
      } else { // 회전 없거나 180도
        videoFilter = 'crop=$cropWidth:$cropHeight:$offsetX:$offsetY';
      }
      // 180도 회전 처리가 필요하다면 vf 앞에 "rotate=PI:bilinear=0," 추가 가능

      final effectiveVideoCodec = videoCodec ?? (Platform.isIOS ? 'h264_videotoolbox' : 'libx264');
      final effectiveAudioCodec = audioCodec ?? 'copy';
      
      // 비트레이트 설정 (원본 비트레이트 활용 시도)
      String bitrateOptions = '';
      if (originalBitrate != null && originalBitrate > 0) {
          final targetBitrate = max(4000000, originalBitrate); // 최소 4Mbps 보장 또는 원본 유지
          bitrateOptions = '-b:v ${targetBitrate ~/ 1000}k -maxrate ${(targetBitrate * 1.5) ~/ 1000}k -bufsize ${(targetBitrate * 2) ~/ 1000}k';
      } else {
          bitrateOptions = '-b:v 6000k -maxrate 9000k -bufsize 12000k'; // 기본값
      }
      
      final qualityOptions = (effectiveVideoCodec == 'libx264') ? '-preset ultrafast' : '';

      ffmpegCommand = '-y -i "$videoPath" -vf "$videoFilter" -c:v $effectiveVideoCodec -c:a $effectiveAudioCodec $bitrateOptions $qualityOptions -pix_fmt yuv420p "$outputPath"';
      print('FFmpeg Crop Command: $ffmpegCommand');
    }

    // --- 4. FFmpeg 명령어 실행 (이전과 동일) ---
    try {
      final returnCode = _bindings.executeCommand(ffmpegCommand);

      if (returnCode == 0) {
        final outputFile = File(outputPath);
        if (await outputFile.exists() && await outputFile.length() > 0) {
          print('FFmpeg execution successful. Output: $outputPath');
          return VideoProcessingResult.success(outputPath);
        } else {
          print('FFmpeg execution returned 0, but output file is missing or empty.');
          return VideoProcessingResult.failure('FFmpeg execution failed: Output file error');
        }
      } else {
        print('FFmpeg execution failed with return code: $returnCode');
        return VideoProcessingResult.failure('FFmpeg execution failed with code $returnCode');
      }
    } catch (e) {
      print('Error executing FFmpeg command: $e');
      return VideoProcessingResult.failure('FFmpeg execution failed: $e');
    }
  }
} 