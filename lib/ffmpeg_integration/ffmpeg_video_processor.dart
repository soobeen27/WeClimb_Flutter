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

    // --- 1. 출력 파일 경로 생성 --- 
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
    String? pixelFormat; // 픽셀 포맷 추가
    AVRational? framerate; // 프레임레이트 추가 (AVRational 타입 처리 필요)
    AVRational? sampleAspectRatio; // SAR 추가
    AVRational? timeBase; // 타임베이스 추가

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
              final tags = stream['tags'] as Map<String, dynamic>?;
              if (tags != null && tags.containsKey('rotate')) {
                rotation = int.tryParse(tags['rotate'].toString()) ?? 0;
              }
              originalCodec = stream['codec_name'] as String?;
              originalBitrate = int.tryParse(stream['bit_rate']?.toString() ?? '');
              pixelFormat = stream['pix_fmt'] as String?;
              // TODO: framerate, sample_aspect_ratio, time_base 파싱 (문자열 "num/den" 형태)
              break; 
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

    int actualWidth = inputWidth; int actualHeight = inputHeight;
    if (rotation == 90 || rotation == 270) { /* ... 회전 시 크기 교환 ... */ }

    // --- 3. 목표 비율 및 크롭 계산 --- 
    double targetRatioValue = 0.0;
    if (aspectRatio == '1:1') {
      targetRatioValue = 1.0;
    } else if (aspectRatio == '4:5') {
      targetRatioValue = 4.0 / 5.0;
    } else if (aspectRatio == '16:9') {
      targetRatioValue = 16.0 / 9.0;
    } else {
      return VideoProcessingResult.failure('Unsupported aspect ratio: $aspectRatio');
    }
    String? filterDescription;

    if (aspectRatio == '16:9') {
      filterDescription = null; 
    } else {
      int cropWidth = 0, cropHeight = 0, offsetX = 0, offsetY = 0; 
      
      if (targetRatioValue == 1.0) { // 1:1
        cropWidth = min(actualWidth, actualHeight);
        cropHeight = cropWidth;
        if (actualWidth > actualHeight) {
          offsetX = (actualWidth - cropWidth) ~/ 2;
          offsetY = 0; // 가로 영상 1:1 크롭 시 Y 오프셋은 0
        } else {
          final totalOffsetY = actualHeight - cropHeight;
          offsetY = (totalOffsetY / 2 * (1 + alignment.y)).round();
          offsetY = max(0, min(actualHeight - cropHeight, offsetY));
          offsetX = 0; // 세로 영상 1:1 크롭 시 X 오프셋은 0
        }
      } else { // 4:5
        if (actualHeight >= actualWidth) {
            cropWidth = actualWidth;
            cropHeight = (actualWidth * 5.0 / 4.0).round();
            if (cropHeight > actualHeight) { 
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
        } else { // 가로 영상
             cropHeight = actualHeight;
             cropWidth = (actualHeight * 4.0 / 5.0).round();
             if (cropWidth > actualWidth) {
                 cropWidth = actualWidth;
                 cropHeight = (actualWidth * 5.0 / 4.0).round();
                 offsetY = (actualHeight - cropHeight) ~/ 2;
                 offsetX = 0;
             } else {
                 final totalOffsetX = actualWidth - cropWidth;
                 offsetX = (totalOffsetX / 2).round(); 
                 offsetY = 0;
             }
        }
      }
      print('Crop Params - Size: ${cropWidth}x$cropHeight, Offset: ($offsetX, $offsetY)');
      
      String baseFilter = "crop=$cropWidth:$cropHeight:$offsetX:$offsetY";
      if (rotation != 0 && rotation != 180) {
        int transposeVal = (rotation == 90) ? 1 : 2;
        filterDescription = "transpose=$transposeVal,$baseFilter";
      } else {
        filterDescription = baseFilter;
      }
    }

    // --- 4. 코덱 및 옵션 결정 --- 
    final effectiveVideoCodec = videoCodec ?? (Platform.isIOS ? 'h264_videotoolbox' : 'mpeg4');
    final effectiveAudioCodec = audioCodec ?? 'copy';
    // TODO: 비트레이트, 품질 옵션 처리 필요

    // --- 5. 네이티브 함수 호출 --- 
    print('Calling native ffmpeg_execute...');
    try {
      final returnCode = _bindings.executeCommand(
        inputFile: videoPath,
        outputFile: outputPath,
        filterDesc: filterDescription, 
        videoCodec: effectiveVideoCodec,
        audioCodec: effectiveAudioCodec,
      );

      // --- 6. 결과 확인 --- 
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
      print('Error executing FFmpeg command via FFI: $e');
      return VideoProcessingResult.failure('FFmpeg execution failed via FFI: $e');
    }
  }
}

// AVRational 타입 처리를 위한 임시 구조체 또는 클래스 (실제 FFmpeg 헤더 바인딩 필요)
class AVRational {
  final int num;
  final int den;
  AVRational(this.num, this.den);
} 