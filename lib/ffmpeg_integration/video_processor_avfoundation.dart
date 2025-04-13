import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Alignment;
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path; // 경로 생성을 위해 추가

import 'video_processor.dart';

/// iOS 플랫폼에서 AVFoundation을 사용하여 비디오를 처리하는 클래스.
class AVFoundationVideoProcessor implements VideoProcessor {
  // 네이티브 코드와 통신하기 위한 메서드 채널
  static const MethodChannel _channel = MethodChannel('com.example.app/ffmpeg');

  @override
  Future<VideoProcessingResult> cropVideoToAspectRatio({
    required String videoPath,
    required String aspectRatio,
    required Alignment alignment, // 크롭 계산에 사용될 정렬
    required String outputDir,
    int? quality, // AVFoundation에서는 품질 프리셋으로 대체될 수 있음
    String? videoCodec, // AVFoundation은 내부적으로 결정 (주로 H.264/HEVC)
    String? audioCodec, // AVFoundation은 내부적으로 결정 (주로 AAC)
    // bitrate 파라미터 추가 (네이티브 시그니처와 맞추기 위해)
    int? bitrate,
  }) async {
    if (!Platform.isIOS) {
       return VideoProcessingResult.failure("AVFoundationVideoProcessor는 iOS에서만 사용 가능합니다.");
    }

    // --- 1. 출력 파일 경로 생성 (FFmpegVideoProcessor와 유사) ---\
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final inputFileName = path.basename(videoPath);
    final extension = '.mp4'; // AVFoundation은 mp4 또는 mov 권장
    final outputFileName = 'cropped_${aspectRatio.replaceAll(':', '-')}_$timestamp$extension';
    final outputPath = path.join(outputDir, outputFileName);

    // --- 2. 크롭 영역 계산 (네이티브 코드로 전달하기 위해) ---\
    // !!! 중요: 이 부분은 FFmpegVideoProcessor의 크롭 계산 로직과 동일해야 합니다.
    // 비디오 크기를 알아야 하므로, probeVideo 또는 유사 기능 필요.
    // TODO: 실제 비디오 크기를 가져오는 로직 추가 (예: 별도 probeVideo 호출)
    // FFprobe 기능이 제거되었으므로, 비디오 메타데이터를 얻기 위한
    // 새로운 방법(예: AVFoundation 사용 또는 다른 패키지 활용)이 필요합니다.
    // 우선 임시값을 사용합니다.
    int inputWidth = 1080; // 임시값 - 반드시 실제 값으로 대체되어야 함!
    int inputHeight = 1920; // 임시값 - 반드시 실제 값으로 대체되어야 함!

    // 비디오 메타데이터 가져오기 (임시 비활성화 - 구현 필요)
    /*
    try {
       // probeVideo 또는 유사 함수 호출하여 width, height 얻기
       final videoInfo = await probeVideo(videoPath); // 예시 함수 호출
       inputWidth = videoInfo['width'] as int? ?? 1080;
       inputHeight = videoInfo['height'] as int? ?? 1920;
     } catch (e) {
       print("비디오 정보 가져오기 실패: $e");
       return VideoProcessingResult.failure("비디오 정보를 가져올 수 없습니다.");
     }
     */


    final Map<String, double>? cropDimensions = _calculateCropDimensions(
      inputWidth,
      inputHeight,
      aspectRatio,
      alignment,
    );

    if (cropDimensions == null) {
      // aspectRatio가 지원되지 않는 경우
      return VideoProcessingResult.failure('지원하지 않는 화면 비율입니다: $aspectRatio');
      // 또는 크롭 없이 원본 복사 등의 로직 추가 가능
    }

    // --- 3. 네이티브 코드 호출 ---\
    try {
      print('Calling native AVFoundation cropVideo...');
      // 네이티브 코드(AppDelegate.swift)에서 기대하는 모든 파라미터를 전달
      final bool success = await _channel.invokeMethod('cropVideo', {
        'inputPath': videoPath,
        'outputPath': outputPath,
        // AppDelegate에서 받는 키 이름과 일치해야 함
        'cropX': cropDimensions['x'],
        'cropY': cropDimensions['y'],
        'cropWidth': cropDimensions['width'],
        'cropHeight': cropDimensions['height'],
        // 아래 파라미터들은 AVFoundation에서는 직접 사용되지 않을 수 있으나,
        // 채널 시그니처를 맞추기 위해 포함 (또는 네이티브에서 제거)
        'videoCodec': videoCodec, // AVFoundation에서 무시될 수 있음
        'audioCodec': audioCodec, // AVFoundation에서 무시될 수 있음
        'bitrate': bitrate ?? 5000000, // 기본 비트레이트 제공
      });

      // 네이티브 코드의 결과는 성공 시 true, 실패 시 PlatformException
      if (success) { // success가 boolean 타입이라고 가정
        print('AVFoundation cropVideo successful. Output: $outputPath');
        return VideoProcessingResult.success(outputPath);
      } else {
         // 네이티브에서 FlutterError를 발생시키지 않고 false를 반환하는 경우는 드물지만 처리
         print('AVFoundation cropVideo returned false.');
         return VideoProcessingResult.failure('네이티브 AVFoundation 처리 실패 (반환값 false)');
      }
    } on PlatformException catch (e) {
      // 네이티브 코드에서 FlutterError를 발생시킨 경우
      print('Error calling AVFoundation cropVideo: ${e.code} - ${e.message}');
      return VideoProcessingResult.failure('네이티브 AVFoundation 처리 오류: ${e.message} (코드: ${e.code})');
    } catch (e) {
      // 기타 예외 처리
      print('Unknown error during AVFoundation cropVideo call: $e');
      return VideoProcessingResult.failure('알 수 없는 오류 발생: $e');
    }
  }

  // --- 크롭 계산 로직 (FFmpegVideoProcessor에서 가져오거나 공유) ---\
  // TODO: 회전(orientation) 정보를 고려한 계산 로직으로 개선 필요
  Map<String, double>? _calculateCropDimensions(
    int inputWidth,
    int inputHeight,
    String aspectRatio,
    Alignment alignment,
  ) {
    print("Calculating crop dimensions for ${inputWidth}x$inputHeight -> $aspectRatio with $alignment");
    double targetRatioValue;
    // aspectRatio 문자열 파싱
    final parts = aspectRatio.split(':');
    if (parts.length == 2) {
      final w = double.tryParse(parts[0]);
      final h = double.tryParse(parts[1]);
      if (w != null && h != null && h != 0) {
        targetRatioValue = w / h;
      } else {
         print("Invalid aspect ratio format: $aspectRatio");
         return null;
      }
    } else {
       print("Invalid aspect ratio format: $aspectRatio");
       return null;
    }


    double currentRatio = inputWidth / inputHeight;
    double cropWidth, cropHeight, offsetX, offsetY;

    // TODO: 비디오 회전을 고려해야 함. 현재는 회전 없다고 가정.
    // 실제 계산용 너비/높이 (회전 고려)
    int calcWidth = inputWidth;
    int calcHeight = inputHeight;
    // if (rotation == 90 || rotation == 270) { swap width/height }

    if (currentRatio > targetRatioValue) {
      // Pillarbox (너비 크롭)
      cropHeight = calcHeight.toDouble();
      cropWidth = (cropHeight * targetRatioValue).roundToDouble();
      final totalOffsetX = calcWidth - cropWidth;
      // Alignment x 범위: -1(왼쪽) ~ 1(오른쪽)
      offsetX = (totalOffsetX * (alignment.x + 1.0) / 2.0).roundToDouble();
      offsetX = offsetX.clamp(0.0, (calcWidth - cropWidth).toDouble()); // 범위 보장
      offsetY = 0.0;
    } else {
      // Letterbox (높이 크롭)
      cropWidth = calcWidth.toDouble();
      cropHeight = (cropWidth / targetRatioValue).roundToDouble();
      final totalOffsetY = calcHeight - cropHeight;
       // Alignment y 범위: -1(위쪽) ~ 1(아래쪽)
      offsetY = (totalOffsetY * (alignment.y + 1.0) / 2.0).roundToDouble();
      offsetY = offsetY.clamp(0.0, (calcHeight - cropHeight).toDouble()); // 범위 보장
      offsetX = 0.0;
    }

    print('Calculated Crop Params - Size: ${cropWidth}x$cropHeight, Offset: ($offsetX, $offsetY)');

    // double 값으로 반환 (Swift에서 Double로 받음)
    return {
      'x': offsetX,
      'y': offsetY,
      'width': cropWidth,
      'height': cropHeight,
    };
  }

  // TODO: probeVideo 기능이 필요하다면 AVFoundation 또는 다른 방식으로 구현
  // 예시:
  // Future<Map<String, dynamic>> probeVideo(String path) async {
  //   // 네이티브 AVFoundation 호출하여 비디오 정보 얻기
  //   try {
  //     final Map<dynamic, dynamic>? videoInfo = await _channel.invokeMethod('probeVideoAV', {'inputPath': path});
  //     if (videoInfo != null) {
  //       // 필요한 타입으로 캐스팅
  //       return videoInfo.map((key, value) => MapEntry(key.toString(), value));
  //     } else {
  //       throw Exception("네이티브에서 비디오 정보를 받지 못했습니다.");
  //     }
  //   } catch (e) {
  //      print("probeVideoAV 호출 오류: $e");
  //      rethrow;
  //   }
  // }

  // --- 썸네일 생성 메서드 구현 추가 ---
  @override
  Future<String?> generateThumbnail({
    required String videoPath,
    required String outputDir,
    required int timeMs,
    // 크롭 정보 추가
    required double cropX,
    required double cropY,
    required double cropWidth,
    required double cropHeight,
    required String originalAspectRatio, // 크롭 계산 참조용 원본 비율 추가
  }) async {
     if (!Platform.isIOS) {
       print("generateThumbnail is only supported on iOS in AVFoundationVideoProcessor");
       return null; 
    }
    
    // 썸네일 출력 파일 경로 생성 (기존 유지)
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = '.jpg'; 
    final outputFileName = 'thumbnail_${timestamp}_${timeMs}ms$extension';
    final outputPath = path.join(outputDir, outputFileName);
    
    // 16:9 비율인지 확인
    final bool needsCrop = originalAspectRatio != '16:9';
    
    try {
      print('Calling native AVFoundation generateThumbnail (needsCrop: $needsCrop)...');
      final String? thumbnailPath = await _channel.invokeMethod('generateThumbnailAV', {
        'inputPath': videoPath,
        'outputPath': outputPath,
        'timeMs': timeMs,
        'needsCrop': needsCrop, // 크롭 필요 여부 전달
        // 크롭 정보는 needsCrop이 true일 때만 네이티브에서 사용됨
        'cropX': cropX,
        'cropY': cropY,
        'cropWidth': cropWidth,
        'cropHeight': cropHeight,
      });
      
      if (thumbnailPath != null && thumbnailPath == outputPath) {
         print('AVFoundation generateThumbnail successful. Output: $thumbnailPath');
         return thumbnailPath;
      } else {
         print('AVFoundation generateThumbnail failed or returned unexpected path.');
         return null;
      }
    } on PlatformException catch (e) {
      print('Error calling AVFoundation generateThumbnail: ${e.message}');
      return null;
    } catch (e) {
      print('Unknown error during AVFoundation generateThumbnail call: $e');
      return null;
    }
  }
}