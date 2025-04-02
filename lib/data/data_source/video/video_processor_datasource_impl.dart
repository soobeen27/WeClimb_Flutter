import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart' show Alignment;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_native_image/flutter_native_image.dart';
import 'package:ffmpeg_kit_flutter/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter/return_code.dart';
import 'package:ffmpeg_kit_flutter/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter/session.dart';
import 'package:path_provider/path_provider.dart';
import 'package:weclimb_revive/data/data_source/video/video_processor_datasource.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as path;

class VideoProcessorDataSourceImpl implements VideoProcessorDataSource {
  // 디버그 로그 출력 여부
  final bool _enableDebugLogs = true;

  // 디버그 로그 출력 함수
  void _log(String message) {
    if (_enableDebugLogs) {
      print('📹 VideoProcessor: $message');
    }
  }

  @override
  Future<String> cropVideoToAspectRatio(
    String videoPath,
    dynamic aspectRatio,
    Alignment alignment,
  ) async {
    _log('크롭 시작: videoPath=$videoPath, aspectRatio=$aspectRatio, alignment=$alignment, platform=${Platform.operatingSystem}');
    
    // iOS와 Android에 대해 다른 구현 사용
    if (Platform.isIOS) {
      return await _cropVideoToAspectRatioIOS(videoPath, aspectRatio, alignment);
    } else if (Platform.isAndroid) {
      return await _cropVideoToAspectRatioAndroid(videoPath, aspectRatio, alignment);
    } else {
      // 다른 플랫폼에서는 기본적으로 iOS 메서드 사용 (웹 등)
      return await _cropVideoToAspectRatioIOS(videoPath, aspectRatio, alignment);
    }
  }
  
  // iOS용 비디오 크롭 구현 (기존 코드 재사용)
  Future<String> _cropVideoToAspectRatioIOS(
    String videoPath,
    dynamic aspectRatio,
    Alignment alignment,
  ) async {
    _log('iOS용 크롭 메서드 실행');
    try {
      // 입력 비디오 파일이 존재하는지 확인
      final inputFile = File(videoPath);
      if (!inputFile.existsSync()) {
        _log('❌ 입력 비디오 파일이 존재하지 않습니다: $videoPath');
        throw Exception('입력 비디오 파일이 존재하지 않습니다: $videoPath');
      }
      _log('✅ 입력 비디오 파일 크기: ${inputFile.lengthSync()} bytes');

      final tempDir = await getTemporaryDirectory();
      final outputPath = path.join(tempDir.path, 'cropped_${DateTime.now().millisecondsSinceEpoch}.mp4');
      _log('출력 경로: $outputPath');
      
      // aspectRatio 처리 (String이나 double 모두 처리)
      double? targetRatio;
      String ratioString = '16:9'; // 기본값
      if (aspectRatio is double) {
        if (aspectRatio == 1.0) {
          targetRatio = 1.0;
          ratioString = '1:1';
        } else if (aspectRatio == (4.0/5.0)) {
          targetRatio = 4.0/5.0;
          ratioString = '4:5';
        } else {
          targetRatio = 9.0 / 16.0; // 기본 16:9 (세로)
        }
      } else if (aspectRatio is String) {
        ratioString = aspectRatio;
        if (aspectRatio == '1:1') {
          targetRatio = 1.0;
        } else if (aspectRatio == '4:5') {
          targetRatio = 4.0 / 5.0;
        } else {
          targetRatio = 9.0 / 16.0; // 기본 16:9 (세로)
        }
      } else {
        targetRatio = 9.0 / 16.0; // 기본 16:9 (세로)
      }
      _log('처리할 비율: $targetRatio ($ratioString)');
      
      // 크롭 처리 여부 결정 (1:1 또는 4:5인 경우)
      if (targetRatio == 1.0 || targetRatio == 4.0 / 5.0) {
        _log('$ratioString 비율 크롭 처리 시작');
        try {
          // FFprobe로 비디오 메타데이터 가져오기
          _log('FFprobe로 메타데이터 가져오기 시작');
          final probeSession = await FFprobeKit.execute('-v quiet -print_format json -show_format -show_streams "$videoPath"');
          final information = await probeSession.getOutput();
          
          _log('FFprobe 실행 결과: ${information != null ? "데이터 있음" : "데이터 없음"}');
          
          if (information != null && information.isNotEmpty) {
            // JSON 파싱
            _log('메타데이터 JSON 파싱');
            final jsonData = json.decode(information);
            _log('메타데이터: $jsonData');
            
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
              _log('비디오 스트림 정보: $videoStream');
              
              // 실제 비디오 크기 가져오기
              final width = videoStream['width'] as int;
              final height = videoStream['height'] as int;
              _log('비디오 크기: ${width}x${height}');
              
              // 회전 정보 확인
              final rotation = videoStream['tags']?['rotate'] ?? 0;
              _log('비디오 회전 정보: $rotation');
              
              int actualWidth = width;
              int actualHeight = height;
              
              // 회전에 따라 width와 height 교환
              if (rotation == 90 || rotation == 270) {
                _log('회전된 비디오: 가로/세로 치수 교환');
                actualWidth = height;
                actualHeight = width;
              }
              
              // 크롭 계산
              int cropWidth, cropHeight;
              int xOffset = 0, yOffset = 0;

              if (targetRatio == 1.0) {
                // 1:1 비율
                cropWidth = min(actualWidth, actualHeight);
                cropHeight = cropWidth;
                if (actualWidth > actualHeight) {
                  xOffset = (actualWidth - cropWidth) ~/ 2;
                } else {
                  final centerOffsetY = (actualHeight - cropHeight) ~/ 2;
                  yOffset = centerOffsetY + (alignment.y * centerOffsetY * 2).round();
                  yOffset = max(0, min(actualHeight - cropHeight, yOffset));
                }
                _log('1:1 동적 크롭 오프셋: ($xOffset, $yOffset)');
              } else { // 4:5 비율
                // 세로 영상 기준으로 4:5 크롭
                cropWidth = actualWidth; // 너비는 원본 그대로 유지
                cropHeight = (actualWidth * (5.0 / 4.0)).round(); // 너비 기준 4:5 높이 계산
                
                if (cropHeight > actualHeight) {
                  // 계산된 높이가 실제 높이보다 크면, 실제 높이를 기준으로 너비 재계산
                  cropHeight = actualHeight;
                  cropWidth = (actualHeight * (4.0 / 5.0)).round();
                  final centerOffsetX = (actualWidth - cropWidth) ~/ 2;
                  xOffset = centerOffsetX; // 가운데 정렬
                  _log('4:5 동적 크롭 (높이 제한): 크롭 사이즈 ${cropWidth}x${cropHeight}, 오프셋 ($xOffset, $yOffset)');
                } else {
                  // 계산된 높이가 실제 높이보다 작거나 같으면, y 오프셋 조정
                  final centerOffsetY = (actualHeight - cropHeight) ~/ 2;
                  yOffset = centerOffsetY + (alignment.y * centerOffsetY * 2).round();
                  yOffset = max(0, min(actualHeight - cropHeight, yOffset));
                   _log('4:5 동적 크롭: 크롭 사이즈 ${cropWidth}x${cropHeight}, 오프셋 ($xOffset, $yOffset)');
                }
              }
              
              // 회전 정보를 포함한 크롭 필터
              String cropFilter;
              if (rotation != 0) {
                _log('회전된 비디오용 크롭 필터 설정');
                cropFilter = "transpose=$rotation,crop=$cropWidth:$cropHeight:$xOffset:$yOffset";
              } else {
                cropFilter = "crop=$cropWidth:$cropHeight:$xOffset:$yOffset";
              }
              
              // 크롭 명령어 생성 (기존 비트레이트 설정 유지)
              final String codecName = videoStream['codec_name'] as String? ?? 'hevc';
              _log('원본 코덱: $codecName');
              final videoBitrate = videoStream['bit_rate'] != null ? 
                  int.tryParse(videoStream['bit_rate'].toString()) : null;
              final targetBitrate = videoBitrate != null ? 
                  max(4000000, videoBitrate) : 6000000; 
              _log('목표 비트레이트: ${targetBitrate ~/ 1000}kbps');
              
              final cropCommand = '-i "$videoPath" -vf "$cropFilter" -c:v h264_videotoolbox '
                  '-b:v ${targetBitrate ~/ 1000}k -maxrate ${(targetBitrate * 1.5) ~/ 1000}k '
                  '-bufsize ${(targetBitrate * 2) ~/ 1000}k '
                  '-pix_fmt yuv420p -c:a copy "$outputPath"';
              _log('FFmpeg 크롭 명령: $cropCommand');
              
              // FFmpeg 실행
              final cropSession = await FFmpegKit.execute(cropCommand);
              final cropReturnCode = await cropSession.getReturnCode();
              final logs = await cropSession.getAllLogsAsString();
              _log('👨‍💻 FFmpeg 실행 로그: ${logs?.substring(0, min(logs?.length ?? 0, 500)) ?? "로그 없음"}');
              
              // 실행 결과 확인
              if (ReturnCode.isSuccess(cropReturnCode)) {
                _log('FFmpeg 실행 성공: ${cropReturnCode?.getValue()}');
                // 출력 파일이 생성되었는지 확인
                final outputFile = File(outputPath);
                if (outputFile.existsSync() && outputFile.lengthSync() > 0) {
                  _log('✅ 출력 파일 생성됨: ${outputFile.lengthSync()} bytes');
                  if (outputPath != videoPath) {
                    _scheduleFileDeletion(videoPath);
                  }
                  return outputPath;
                } else {
                  _log('❌ 출력 파일이 없거나 크기가 0입니다');
                }
              } else {
                _log('❌ FFmpeg 실행 실패: ${cropReturnCode?.getValue()}');
              }
            } else {
              _log('❌ 비디오 스트림을 찾을 수 없습니다');
            }
          } else {
            _log('❌ FFprobe 메타데이터를 가져올 수 없습니다');
          }
        } catch (e) {
          _log('❌ 메타데이터 처리 중 오류 발생: $e');
        }
        
        // 동적 방식 실패시 기본 정적 방식 시도
        _log('기본 정적 방식으로 크롭 시도');
        try {
          // 1080x1920 비디오 형식을 가정하고 크롭
          String basicCommand;
          int cropWidth, cropHeight;
          int offsetX = 0, offsetY = 0;

          if (targetRatio == 1.0) {
            cropWidth = 1080;
            cropHeight = 1080;
            final baseCenterOffset = (1920 - cropHeight) ~/ 2; // 420
            offsetY = baseCenterOffset + (alignment.y * baseCenterOffset * 2).round();
            offsetY = max(0, min(1920 - cropHeight, offsetY));
             _log('1:1 정적 크롭 오프셋: ($offsetX, $offsetY)');
          } else { // 4:5 비율
            cropWidth = 1080;
            cropHeight = (1080 * (5.0 / 4.0)).round(); // 1350
            final baseCenterOffset = (1920 - cropHeight) ~/ 2; // 285
            offsetY = baseCenterOffset + (alignment.y * baseCenterOffset * 2).round();
            offsetY = max(0, min(1920 - cropHeight, offsetY));
             _log('4:5 정적 크롭 오프셋: ($offsetX, $offsetY)');
          }

          // iOS에서 하드웨어 가속 인코더 + 고화질 설정
          basicCommand = '-i "$videoPath" -vf "crop=$cropWidth:$cropHeight:$offsetX:$offsetY" -c:v h264_videotoolbox '
              '-b:v 8000k -maxrate 10000k -bufsize 15000k '
              '-pix_fmt yuv420p -c:a copy "$outputPath"';
          _log('정적 방식 FFmpeg 명령: $basicCommand');
          
          // FFmpeg 실행
          final session = await FFmpegKit.execute(basicCommand);
          final returnCode = await session.getReturnCode();
          final logs = await session.getAllLogsAsString();
          _log('👨‍💻 FFmpeg 실행 로그: ${logs?.substring(0, min(logs?.length ?? 0, 500)) ?? "로그 없음"}');
          
          // 실행 결과 확인
          if (ReturnCode.isSuccess(returnCode)) {
            _log('정적 방식 FFmpeg 실행 성공: ${returnCode?.getValue()}');
            final outputFile = File(outputPath);
            if (outputFile.existsSync() && outputFile.lengthSync() > 0) {
              _log('✅ 정적 방식 출력 파일 생성됨: ${outputFile.lengthSync()} bytes');
              if (outputPath != videoPath) {
                _scheduleFileDeletion(videoPath);
              }
              return outputPath;
            } else {
              _log('❌ 정적 방식 출력 파일이 없거나 크기가 0입니다');
            }
          } else {
            _log('❌ 정적 방식 FFmpeg 실행 실패: ${returnCode?.getValue()}');
          }
        } catch (e) {
          _log('❌ 정적 방식 처리 중 오류 발생: $e');
          return videoPath;
        }
      } else {
        _log('${ratioString} 비율: 원본 복사');
        // 크롭 대상 비율이 아니면 원본 복사
        try {
          String copyCommand = '-i "$videoPath" -c copy "$outputPath"';
          _log('복사 명령: $copyCommand');
          
          // FFmpeg 실행
          final copySession = await FFmpegKit.execute(copyCommand);
          final copyReturnCode = await copySession.getReturnCode();
          final logs = await copySession.getAllLogsAsString();
          _log('복사 FFmpeg 로그: $logs');
          
          // 실행 결과 확인
          if (ReturnCode.isSuccess(copyReturnCode)) {
            _log('복사 성공: ${copyReturnCode?.getValue()}');
            final outputFile = File(outputPath);
            if (outputFile.existsSync() && outputFile.lengthSync() > 0) {
              _log('✅ 복사 파일 생성됨: ${outputFile.lengthSync()} bytes');
              if (outputPath != videoPath) {
                _scheduleFileDeletion(videoPath);
              }
              return outputPath;
            } else {
              _log('❌ 복사 파일이 없거나 크기가 0입니다');
            }
          } else {
            _log('❌ 복사 FFmpeg 실행 실패: ${copyReturnCode?.getValue()}');
          }
        } catch (e) {
          _log('❌ 복사 중 오류 발생: $e');
          return videoPath;
        }
      }
      
      // 모든 처리 시도가 실패한 경우 원본 반환
      _log('⚠️ 모든 처리 방법이 실패했습니다. 원본 반환');
      return videoPath;
    } catch (e) {
      // 전체 처리 중 오류 발생 시 원본 반환
      _log('❌ 전체 처리 중 오류 발생: $e');
      return videoPath;
    }
  }
  
  // Android용 비디오 크롭 구현 (정제된 최종 버전)
  Future<String> _cropVideoToAspectRatioAndroid(
    String videoPath,
    dynamic aspectRatio,
    Alignment alignment,
  ) async {
    _log('Android 크롭 메서드 실행');
    try {
      // 입력 비디오 파일이 존재하는지 확인
      final inputFile = File(videoPath);
      if (!inputFile.existsSync()) {
        _log('❌ 입력 비디오 파일이 존재하지 않습니다: $videoPath');
        return videoPath;
      }
      _log('✅ 입력 비디오 파일 크기: ${inputFile.lengthSync()} bytes');

      // 출력 파일명 생성
      final tempDir = await getTemporaryDirectory();
      final outputPath = path.join(tempDir.path, 'cropped_${DateTime.now().millisecondsSinceEpoch}.mp4');
      _log('출력 경로: $outputPath');
      
      // aspectRatio 확인 및 크롭 대상 비율 결정
      double? targetRatio;
      if (aspectRatio == 1.0 || aspectRatio == '1:1') {
        targetRatio = 1.0;
        _log('1:1 비율 크롭 처리 시작');
      } else if (aspectRatio == (4.0 / 5.0) || aspectRatio == '4:5') {
        targetRatio = 4.0 / 5.0;
        _log('4:5 비율 크롭 처리 시작');
      } else {
        _log('${aspectRatio} 비율: 원본 복사만 진행');
        try {
          await inputFile.copy(outputPath);
          _log('✅ 비율이 다른 영상 복사 완료');
          return outputPath;
        } catch (e) {
          _log('❌ 파일 복사 실패: $e');
          return videoPath;
        }
      }
      
      // 카메라 미리보기와 일치하는 크롭 위치 계산
      // 표준 세로 비디오 해상도 가정 (1080x1920)
      final screenWidth = 1080;
      final screenHeight = 1920;
      int cropWidth, cropHeight;
      int offsetX = 0, offsetY = 0;

      if (targetRatio == 1.0) {
        cropWidth = screenWidth; // 1080
        cropHeight = screenWidth; // 1080
        final centerOffsetY = (screenHeight - cropHeight) ~/ 2; // (1920 - 1080) / 2 = 420
        offsetY = centerOffsetY + (alignment.y * centerOffsetY * 2).round();
        offsetY = max(0, min(screenHeight - cropHeight, offsetY));
        _log('1:1 크롭 오프셋: ($offsetX, $offsetY)');
      } else { // targetRatio == 4.0 / 5.0
        cropWidth = screenWidth; // 1080
        cropHeight = (screenWidth * (5.0 / 4.0)).round(); // 1350
        final centerOffsetY = (screenHeight - cropHeight) ~/ 2; // (1920 - 1350) / 2 = 285
        offsetY = centerOffsetY + (alignment.y * centerOffsetY * 2).round();
        offsetY = max(0, min(screenHeight - cropHeight, offsetY));
        _log('4:5 크롭 오프셋: ($offsetX, $offsetY)');
      }
      
      try {
        // mpeg4 코덱 사용 및 처리 속도 최적화
        final command = '-y -i "$videoPath" -vf "crop=$cropWidth:$cropHeight:$offsetX:$offsetY" '
            '-c:v mpeg4 -b:v 8000k -maxrate 10000k -bufsize 15000k '  // 비트레이트 상향 조정
            '-c:a copy '
            '-threads 0 -thread_type slice '
            '-movflags +faststart '
            '-max_muxing_queue_size 1024 '
            '-fflags +genpts '
            '-flags +global_header '
            '"$outputPath"';
        _log('안드로이드 크롭 명령: $command');
        
        // FFmpeg 실행
        final session = await FFmpegKit.execute(command);
        final returnCode = await session.getReturnCode();
        
        if (ReturnCode.isSuccess(returnCode)) {
          _log('✅ 크롭 성공');
          final outputFile = File(outputPath);
          if (outputFile.existsSync() && outputFile.lengthSync() > 0) {
            _log('최종 출력 파일 크기: ${outputFile.lengthSync()} bytes');
            return outputPath;
          }
        }
        
        // 실패 시 원본 반환
        _log('❌ 크롭 실패, 원본 반환');
        return videoPath;
      } catch (e) {
        _log('❌ 크롭 처리 중 오류: $e');
        return videoPath;
      }
    } catch (e) {
      _log('❌ 전체 처리 중 오류: $e');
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
      
      // aspectRatio 처리 및 크롭 대상 비율 결정
      double? targetRatio;
      String ratioString = '16:9'; // 기본값
      if (aspectRatio is double) {
        if (aspectRatio == 1.0) {
          targetRatio = 1.0;
          ratioString = '1:1';
        } else if (aspectRatio == (4.0/5.0)) {
          targetRatio = 4.0/5.0;
          ratioString = '4:5';
        } else {
          targetRatio = 9.0 / 16.0;
        }
      } else if (aspectRatio is String) {
        ratioString = aspectRatio;
        if (aspectRatio == '1:1') {
          targetRatio = 1.0;
        } else if (aspectRatio == '4:5') {
          targetRatio = 4.0 / 5.0;
        } else {
          targetRatio = 9.0 / 16.0;
        }
      } else {
        targetRatio = 9.0 / 16.0;
      }
      
      // 크롭 대상 비율이 아니면 원본 반환
      if (targetRatio != 1.0 && targetRatio != 4.0 / 5.0) {
        _log('썸네일: $ratioString 비율 - 크롭하지 않음');
        return thumbnailPath;
      }
      _log('썸네일: $ratioString 비율 크롭 시작');

      // 경로에 확장자가 있는지 확인
      if (!thumbnailPath.toLowerCase().endsWith('.jpg') && 
          !thumbnailPath.toLowerCase().endsWith('.jpeg') && 
          !thumbnailPath.toLowerCase().endsWith('.png')) {
        _log('썸네일: 지원하지 않는 확장자');
        return thumbnailPath;
      }

      try {
        // 썸네일 파일 처리
        final tempDir = await getTemporaryDirectory();
        final outputPath = path.join(
          tempDir.path, 
          'cropped_thumb_${ratioString.replaceAll(':', '-')}_${DateTime.now().millisecondsSinceEpoch}.jpg'
        );
        
        // 이미지 속성 가져오기
        final properties = await FlutterNativeImage.getImageProperties(thumbnailPath);
        if (properties.width == null || properties.height == null || 
            properties.width! <= 0 || properties.height! <= 0) {
          _log('썸네일: 유효하지 않은 이미지 속성');
          return thumbnailPath;
        }
        
        final width = properties.width!;
        final height = properties.height!;
        int cropWidth, cropHeight;
        int offsetX = 0, offsetY = 0;

        if (targetRatio == 1.0) {
          cropWidth = min(width, height);
          cropHeight = cropWidth;
          if (width > height) {
            offsetX = (width - cropWidth) ~/ 2;
          } else {
            final centerOffsetY = (height - cropHeight) ~/ 2;
            offsetY = centerOffsetY + (alignment.y * centerOffsetY * 2).round();
            offsetY = max(0, min(height - cropHeight, offsetY));
          }
        } else { // 4:5 비율
          cropWidth = width; // 너비는 원본 유지
          cropHeight = (width * (5.0 / 4.0)).round(); // 너비 기준 4:5 높이 계산
          
          if (cropHeight > height) {
            // 계산된 높이가 실제 높이보다 크면 높이 기준 재계산
            cropHeight = height;
            cropWidth = (height * (4.0 / 5.0)).round();
            offsetX = (width - cropWidth) ~/ 2;
          } else {
            // 계산된 높이가 실제 높이보다 작거나 같으면 y 오프셋 조정
            final centerOffsetY = (height - cropHeight) ~/ 2;
            offsetY = centerOffsetY + (alignment.y * centerOffsetY * 2).round();
            offsetY = max(0, min(height - cropHeight, offsetY));
          }
        }
        
        // 이미지 크롭
        final croppedFile = await FlutterNativeImage.cropImage(
          thumbnailPath,
          offsetX,
          offsetY,
          cropWidth,
          cropHeight,
        );
        
        // 결과 파일 확인
        if (File(croppedFile.path).existsSync() && File(croppedFile.path).lengthSync() > 0) {
          _log('썸네일: 크롭 성공 - ${croppedFile.path}');
          // 원본 썸네일과 경로가 다른 경우 임시 파일 정리
          if (croppedFile.path != thumbnailPath) {
            _scheduleFileDeletion(thumbnailPath);
          }
          return croppedFile.path;
        }
        _log('썸네일: 크롭 결과 파일 확인 실패');
        return thumbnailPath;
      } catch (e) {
        // 이미지 처리 중 오류 발생 시 원본 반환
        _log('썸네일: 크롭 처리 중 오류 - $e');
        return thumbnailPath;
      }
    } catch (e) {
      // 전체 처리 중 오류 발생 시 원본 반환
      _log('썸네일: 전체 처리 중 오류 - $e');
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

  // 일정 시간 후 파일 삭제 (비동기 처리로 UI 블로킹 방지)
  void _scheduleFileDeletion(String filePath) {
    // 이 파일을 바로 삭제하면 다른 프로세스가 참조하고 있을 경우 문제 발생 가능
    // 따라서 약간의 지연 후 삭제 시도
    Future.delayed(const Duration(seconds: 5), () async {
      try {
        final file = File(filePath);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (e) {
        // 삭제 실패해도 앱 동작에 영향 없음
      }
    });
  }
} 