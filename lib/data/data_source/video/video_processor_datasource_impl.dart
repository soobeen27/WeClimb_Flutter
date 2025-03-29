import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart' show Alignment;
import 'package:flutter_native_image/flutter_native_image.dart';
import 'package:ffmpeg_kit_flutter_full_gpl/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_full_gpl/return_code.dart';
import 'package:ffmpeg_kit_flutter_full_gpl/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_full_gpl/session.dart';
import 'package:path_provider/path_provider.dart';
import 'package:weclimbRevive/data/data_source/video/video_processor_datasource.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as path;

class VideoProcessorDataSourceImpl implements VideoProcessorDataSource {
  @override
  Future<String> cropVideoToAspectRatio(
    String videoPath,
    dynamic aspectRatio,
    Alignment alignment,
  ) async {
    try {
      // 입력 비디오 파일이 존재하는지 확인
      final inputFile = File(videoPath);
      if (!inputFile.existsSync()) {
        throw Exception('입력 비디오 파일이 존재하지 않습니다: $videoPath');
      }

      final tempDir = await getTemporaryDirectory();
      final outputPath = path.join(tempDir.path, 'cropped_${DateTime.now().millisecondsSinceEpoch}.mp4');
      
      // aspectRatio 처리 (String이나 double 모두 처리)
      double ratio;
      if (aspectRatio is double) {
        ratio = aspectRatio;
      } else if (aspectRatio is String) {
        // String인 경우 변환
        if (aspectRatio == '1:1') {
          ratio = 1.0;
        } else if (aspectRatio == '16:9') {
          ratio = 9 / 16;
        } else {
          // 기본값
          ratio = 9 / 16;
        }
      } else {
        // 기본값
        ratio = 9 / 16;
      }
      
      // 1:1 비율인 경우만 크롭 처리
      if (ratio == 1.0) {
        try {
          // FFprobe로 비디오 메타데이터 가져오기
          final probeSession = await FFprobeKit.execute('-v quiet -print_format json -show_format -show_streams "$videoPath"');
          final information = await probeSession.getOutput();
          
          print('FFprobe 결과: $information');
          
          if (information != null && information.isNotEmpty) {
            // JSON 파싱
            final jsonData = json.decode(information);
            
            // 비디오 스트림 찾기
            final streams = jsonData['streams'] as List<dynamic>;
            Map<String, dynamic>? videoStream;
            
            for (final stream in streams) {
              if (stream['codec_type'] == 'video') {
                videoStream = stream as Map<String, dynamic>;
                break;
              }
            }
            
            if (videoStream != null) {
              // 실제 비디오 크기 가져오기
              final width = videoStream['width'] as int;
              final height = videoStream['height'] as int;
              
              print('비디오 크기: ${width}x${height}');
              
              // 크롭 계산 - 정사각형 크기는 작은 쪽에 맞춤
              final cropSize = min(width, height);
              
              // x, y 오프셋 계산
              int xOffset = 0;
              int yOffset = 0;
              
              if (width > height) {
                // 가로가 더 길면 가운데 정렬
                xOffset = (width - cropSize) ~/ 2;
              } else if (height > width) {
                // 세로가 더 길면 alignment에 따라 조정
                if (alignment.y < 0) {
                  // OverflowBox와 일치하게 Alignment(0, 0) 기준으로 정확히 중앙에서 크롭
                  // 카메라 미리보기와 같이 중앙에서 정확히 cropSize x cropSize 영역 크롭
                  yOffset = (height - cropSize) ~/ 2;
                  
                  // alignment.y 값 반영 (미세 조정): 
                  // -0.2는 살짝 위로 배치 = 약 10% 위로 이동
                  double shift = (height - cropSize) * (alignment.y * -0.5); // -0.5: 음수일 때 위로, 양수일 때 아래로
                  yOffset += shift.round();
                  
                  print('위쪽 정렬, alignment: ${alignment.y}, 중앙에서 ${shift.round()}px 이동, 최종 offset: $yOffset');
                } else if (alignment.y > 0) {
                  // 중앙에서 아래쪽 배치
                  yOffset = (height - cropSize) ~/ 2;
                  
                  // alignment.y 값 반영 (미세 조정)
                  double shift = (height - cropSize) * (alignment.y * 0.5); // 양수일 때 아래로 이동
                  yOffset += shift.round();
                  
                  print('아래쪽 정렬, alignment: ${alignment.y}, 중앙에서 ${shift.round()}px 이동, 최종 offset: $yOffset');
                } else {
                  // 정확히 가운데 정렬
                  yOffset = (height - cropSize) ~/ 2;
                  print('가운데 정렬, offset: $yOffset (정중앙)');
                }
              }
              
              print('계산된 크롭 값: 크기=$cropSize, X=$xOffset, Y=$yOffset');
              
              // 크롭 명령어 생성 - 인코딩 옵션 추가하여 안정성 향상
              final cropCommand = '-i "$videoPath" -vf "crop=$cropSize:$cropSize:$xOffset:$yOffset" -c:v libx264 -preset fast -crf 23 -pix_fmt yuv420p -c:a aac "$outputPath"';
              
              print('FFmpeg 크롭 명령어: $cropCommand');
              
              // FFmpeg 실행
              final cropSession = await FFmpegKit.execute(cropCommand);
              final cropReturnCode = await cropSession.getReturnCode();
              final cropLog = await cropSession.getOutput();
              
              print('FFmpeg 크롭 결과: ${ReturnCode.isSuccess(cropReturnCode) ? "성공" : "실패"}');
              if (cropLog != null && cropLog.isNotEmpty) {
                print('FFmpeg 크롭 로그 (일부): ${cropLog.substring(0, min(cropLog.length, 200))}');
              }
              
              // 실행 결과 확인
              if (ReturnCode.isSuccess(cropReturnCode)) {
                // 출력 파일이 생성되었는지 확인
                final outputFile = File(outputPath);
                if (outputFile.existsSync() && outputFile.lengthSync() > 0) {
                  print('크롭 성공: $outputPath (${outputFile.lengthSync()} bytes)');
                  return outputPath;
                } else {
                  print('결과 파일 검증 실패: 존재=${outputFile.existsSync()}, 크기=${outputFile.existsSync() ? outputFile.lengthSync() : 'N/A'}');
                }
              } else {
                print('FFmpeg 처리 실패: $cropReturnCode');
              }
            } else {
              print('비디오 스트림을 찾을 수 없음');
            }
          } else {
            print('FFprobe 결과가 비어있음');
          }
        } catch (e) {
          // 메타데이터 가져오기 실패, 기본 방식으로 진행
          print('메타데이터 가져오기 예외: $e');
        }
        
        // 동적 방식 실패시 기본 정적 방식 시도
        try {
          print('기본 정적 방식으로 시도');
          // 720x1280 비디오 형식을 가정하고 크롭 (대부분의 iOS/Android 카메라)
          String basicCommand;
          
          // 미리보기와 동일하게 중앙 기준 (1280x720)으로 크롭
          // 일반적인 세로 비디오 가정: 720x1280
          // 중앙 위치 = (1280 - 720) / 2 = 280
          int baseCenterOffset = 280; // 중앙 위치
          
          // alignment 값에 따라 조정
          int offsetY;
          if (alignment.y < 0) {
            // 위쪽으로 조정 - alignment.y가 -0.2일 때 중앙보다 약간 위로 이동
            // -0.2 * -0.5 * (1280 - 720) = 0.1 * 560 = 약 56px 위로
            offsetY = baseCenterOffset + (alignment.y * -0.5 * (1280 - 720)).round();
            offsetY = max(0, offsetY); // 범위 제한
            print('정적 방식 - 위쪽 정렬: $offsetY');
          } else if (alignment.y > 0) {
            // 아래쪽으로 조정
            offsetY = baseCenterOffset + (alignment.y * 0.5 * (1280 - 720)).round();
            offsetY = min(560, offsetY); // 범위 제한 (1280 - 720 = 560)
            print('정적 방식 - 아래쪽 정렬: $offsetY');
          } else {
            // 정확히 중앙
            offsetY = baseCenterOffset;
            print('정적 방식 - 중앙 정렬: $offsetY');
          }
          
          // 향상된 인코딩 옵션 적용
          basicCommand = '-i "$videoPath" -vf "crop=720:720:0:$offsetY" -c:v libx264 -preset fast -crf 23 -pix_fmt yuv420p -c:a aac "$outputPath"';
          
          print('기본 방식 FFmpeg 명령어: $basicCommand');
          
          // FFmpeg 실행
          final session = await FFmpegKit.execute(basicCommand);
          final returnCode = await session.getReturnCode();
          final output = await session.getOutput();
          
          print('기본 방식 FFmpeg 실행 결과: $output');
          print('기본 방식 FFmpeg 반환 코드: $returnCode');
          
          // 실행 결과 확인
          if (ReturnCode.isSuccess(returnCode)) {
            // 출력 파일이 생성되었는지 확인
            final outputFile = File(outputPath);
            if (outputFile.existsSync() && outputFile.lengthSync() > 0) {
              print('기본 방식 크롭 성공: $outputPath (${outputFile.lengthSync()} bytes)');
              return outputPath;
            } else {
              print('기본 방식 결과 파일 검증 실패: 존재=${outputFile.existsSync()}, 크기=${outputFile.existsSync() ? outputFile.lengthSync() : 'N/A'}');
            }
          } else {
            print('기본 방식 FFmpeg 처리 실패: $returnCode');
          }
        } catch (e) {
          // 정적 방식도 실패하면 원본 반환
          print('기본 방식 예외 발생: $e');
          return videoPath;
        }
      } else {
        // 1:1이 아닌 비율은 원본 복사
        try {
          print('1:1이 아닌 비율 ($ratio)은 원본 복사');
          
          String copyCommand = '-i "$videoPath" -c copy "$outputPath"';
          
          print('복사 명령어: $copyCommand');
          
          // FFmpeg 실행
          final copySession = await FFmpegKit.execute(copyCommand);
          final copyReturnCode = await copySession.getReturnCode();
          final copyOutput = await copySession.getOutput();
          
          print('복사 결과: $copyOutput');
          print('복사 반환 코드: $copyReturnCode');
          
          // 실행 결과 확인
          if (ReturnCode.isSuccess(copyReturnCode)) {
            // 출력 파일이 생성되었는지 확인
            final outputFile = File(outputPath);
            if (outputFile.existsSync() && outputFile.lengthSync() > 0) {
              print('복사 성공: $outputPath (${outputFile.lengthSync()} bytes)');
              return outputPath;
            } else {
              print('복사 결과 파일 검증 실패: 존재=${outputFile.existsSync()}, 크기=${outputFile.existsSync() ? outputFile.lengthSync() : 'N/A'}');
            }
          } else {
            print('복사 실패: $copyReturnCode');
          }
        } catch (e) {
          // 복사 실패시 원본 반환
          print('복사 예외 발생: $e');
          return videoPath;
        }
      }
      
      // 여기까지 왔으면 모든 처리 시도가 실패한 것이므로 원본 반환
      return videoPath;
    } catch (e) {
      // 오류 발생 시 원본 반환
      return videoPath;
    }
  }

  @override
  Future<String> cropThumbnailToAspectRatio(
    String thumbnailPath,
    dynamic aspectRatio,
    Alignment alignment,
  ) async {
    try {
      // 입력 파일 확인
      final inputFile = File(thumbnailPath);
      if (!inputFile.existsSync() || inputFile.lengthSync() == 0) {
        return thumbnailPath;
      }
      
      // aspectRatio 처리 (String이나 double 모두 처리)
      double ratio;
      if (aspectRatio is double) {
        ratio = aspectRatio;
      } else if (aspectRatio is String) {
        // String인 경우 변환
        if (aspectRatio == '1:1') {
          ratio = 1.0;
        } else if (aspectRatio == '16:9') {
          ratio = 9 / 16;
        } else {
          // 기본값
          ratio = 9 / 16;
        }
      } else {
        // 기본값
        ratio = 9 / 16;
      }
      
      // 1:1 비율이 아니면 원본 반환
      if (ratio != 1.0) {
        return thumbnailPath;
      }

      // 경로에 확장자가 있는지 확인
      if (!thumbnailPath.toLowerCase().endsWith('.jpg') && 
          !thumbnailPath.toLowerCase().endsWith('.jpeg') && 
          !thumbnailPath.toLowerCase().endsWith('.png')) {
        return thumbnailPath;
      }

      try {
        // 썸네일 파일 처리
        final tempDir = await getTemporaryDirectory();
        final outputPath = path.join(
          tempDir.path, 
          'cropped_thumb_${DateTime.now().millisecondsSinceEpoch}.jpg'
        );
        
        // 먼저 이미지 복사본 생성 (원본을 보존하기 위해)
        await inputFile.copy(outputPath);
        
        // 이미지를 FlutterNativeImage로 처리 (더 안정적인 방식)
        final properties = await FlutterNativeImage.getImageProperties(thumbnailPath);
        if (properties.width == null || properties.height == null || 
            properties.width! <= 0 || properties.height! <= 0) {
          return thumbnailPath;
        }
        
        final width = properties.width!;
        final height = properties.height!;
        final cropSize = width;
        
        // Y 오프셋 계산 (alignment에 따라)
        int offsetY;
        if (alignment.y < 0) {
          // OverflowBox와 일치하게 Alignment(0, 0) 기준으로 정확히 중앙에서 크롭
          // 카메라 미리보기와 같이 중앙에서 정확히 cropSize x cropSize 영역 크롭
          offsetY = (height - cropSize) ~/ 2;
          
          // alignment.y 값 반영 (미세 조정)
          double shift = (height - cropSize) * (alignment.y * -0.5); // -0.5: 음수일 때 위로, 양수일 때 아래로
          offsetY += shift.round();
          
          print('썸네일 위쪽 정렬, alignment: ${alignment.y}, 중앙에서 ${shift.round()}px 이동, 최종 offset: $offsetY');
        } else if (alignment.y > 0) {
          // 중앙에서 아래쪽 배치
          offsetY = (height - cropSize) ~/ 2;
          
          // alignment.y 값 반영 (미세 조정)
          double shift = (height - cropSize) * (alignment.y * 0.5); // 양수일 때 아래로 이동
          offsetY += shift.round();
          
          print('썸네일 아래쪽 정렬, alignment: ${alignment.y}, 중앙에서 ${shift.round()}px 이동, 최종 offset: $offsetY');
        } else {
          // 정확히 가운데 정렬
          offsetY = (height - cropSize) ~/ 2;
          print('썸네일 가운데 정렬, offset: $offsetY (정중앙)');
        }
        
        // 경계 확인
        offsetY = max(0, min(height - cropSize, offsetY));
        
        // 이미지 크롭
        final croppedFile = await FlutterNativeImage.cropImage(
          thumbnailPath,
          0,
          offsetY,
          cropSize,
          cropSize,
        );
        
        // 결과 파일 확인
        if (File(croppedFile.path).existsSync() && File(croppedFile.path).lengthSync() > 0) {
          return croppedFile.path;
        }
        
        return thumbnailPath;
      } catch (e) {
        // 이미지 처리 중 오류 발생 시 원본 반환
        return thumbnailPath;
      }
    } catch (e) {
      // 전체 처리 중 오류 발생 시 원본 반환
      return thumbnailPath;
    }
  }
  
  // 출력 파일 경로 생성
  Future<String> _getOutputPath(String originalPath, String suffix) async {
    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final originalFileName = originalPath.split('/').last;
    final extension = originalFileName.contains('.') 
        ? '.${originalFileName.split('.').last}'
        : '';
    final baseName = originalFileName.contains('.')
        ? originalFileName.substring(0, originalFileName.lastIndexOf('.'))
        : originalFileName;
    
    return '${tempDir.path}/${baseName}${suffix}_$timestamp$extension';
  }
} 