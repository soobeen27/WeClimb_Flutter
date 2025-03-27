import 'dart:io';
import 'dart:async';
import 'package:camera/camera.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:video_thumbnail/video_thumbnail.dart' as vt;
import 'package:flutter/services.dart';
import 'package:weclimbRevive/data/data_source/camera/camera_datasource.dart';

class CameraDataSourceImpl implements CameraDataSource {
  CameraController? _controller;
  List<CameraDescription>? cameras;
  final ResolutionPreset _currentResolution = ResolutionPreset.veryHigh;

  // 비율 관련 설정 - 고정된 9:16 비율 사용
  final double _targetAspectRatio = 9 / 16; // 16:9 세로모드

  // 상태 추적 변수
  final bool _isChangingAspectRatio = false;

  @override
  Future<void> initialize() async {
    try {
      // 이미 초기화된 컨트롤러가 있으면 해제
      if (_controller != null) {
        if (_controller!.value.isInitialized) {
          await _controller!.dispose();
        }
      }

      // 더 안정적인 카메라 초기화 시도
      int retryCount = 0;
      const maxRetries = 3;
      
      while (retryCount < maxRetries) {
        try {
          cameras = await availableCameras().timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw TimeoutException('카메라 검색 시간 초과');
            },
          );

          if (cameras == null || cameras!.isEmpty) {
            throw CameraException(
              '사용 가능한 카메라 없음',
              '사용 가능한 카메라를 찾을 수 없습니다.',
            );
          }

          // 아이폰 12에서 더 안정적인 결과를 얻기 위해 해상도 조정
          final resolution = Platform.isIOS ? ResolutionPreset.high : _currentResolution;

          _controller = CameraController(
            cameras![0],
            resolution,
            enableAudio: true,
            imageFormatGroup: Platform.isIOS
                ? ImageFormatGroup.bgra8888
                : ImageFormatGroup.yuv420,
          );

          await _controller!.initialize().timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw TimeoutException('카메라 컨트롤러 초기화 시간 초과');
            },
          );

          // 카메라 방향을 세로 모드로 고정
          await _controller!.lockCaptureOrientation(DeviceOrientation.portraitUp);
          break;
        } catch (e) {
          retryCount++;
          
          if (_controller != null) {
            try {
              await _controller!.dispose();
            } catch (disposeError) {
              // 컨트롤러 해제 중 오류 무시
            }
          }

          if (retryCount >= maxRetries) {
            rethrow;
          }
          
          // 재시도 전 대기
          await Future.delayed(const Duration(seconds: 1));
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  CameraController get controller {
    if (_controller == null) {
      throw StateError('카메라 컨트롤러가 초기화되지 않았습니다.');
    }
    return _controller!;
  }

  @override
  bool get isChangingAspectRatio => _isChangingAspectRatio;

  @override
  void dispose() {
    try {
      if (_controller != null && _controller!.value.isInitialized) {
        _controller!.dispose();
      }
    } catch (e) {
      // 오류 무시
    }
  }

  @override
  Future<void> setAspectRatio(double aspectRatio) async {
    // 비율 변경 기능 비활성화 (항상 9:16 비율 사용)
    return;
  }

  @override
  Future<void> pausePreview() async {
    try {
      await _controller?.pausePreview();
    } catch (e) {
      // 오류 무시
    }
  }

  @override
  Future<void> resumePreview() async {
    try {
      await _controller?.resumePreview();
    } catch (e) {
      // 오류 무시
    }
  }

  @override
  Future<String> getFilePath(String extension) async {
    try {
      // 앱의 영구 저장소 디렉토리 가져오기
      final appDir = await getApplicationDocumentsDirectory();
      final videoDir = Directory('${appDir.path}/videos');
      
      // 비디오 디렉토리가 없으면 생성
      if (!await videoDir.exists()) {
        await videoDir.create(recursive: true);
      }
      
      // 파일명 생성 (타임스탬프 + 랜덤 문자열)
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final random = (timestamp % 1000000).toString();
      final fileName = 'REC$timestamp$random$extension';
      
      return '${videoDir.path}/$fileName';
    } catch (e) {
      // 에러 발생 시 임시 디렉토리 사용
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final random = (timestamp % 1000000).toString();
      final fileName = 'REC$timestamp$random$extension';
      return '${tempDir.path}/$fileName';
    }
  }

  @override
  Future<String?> generateThumbnail(String videoPath) async {
    try {
      final thumbnailDir = await getTemporaryDirectory();
      final thumbnailPath =
          '${thumbnailDir.path}/${DateTime.now().millisecondsSinceEpoch}_thumb.jpg';

      final thumbnail = await vt.VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: thumbnailPath,
        imageFormat: vt.ImageFormat.JPEG,
        quality: 65, // 품질 낮춤 (메모리 최적화)
        maxHeight: 128, // 썸네일 크기 제한 (메모리 최적화)
        maxWidth: 128,
      );
      return thumbnail;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> startRecording() async {
    final controller = _controller;
    if (controller == null) {
      throw StateError('카메라가 초기화되지 않았습니다.');
    }

    if (!controller.value.isInitialized) {
      throw StateError('카메라가 아직 초기화되지 않았습니다.');
    }

    if (controller.value.isRecordingVideo) {
      return;
    }

    try {
      await controller.startVideoRecording();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<RecordingResult> stopRecording() async {
    final controller = _controller;
    if (controller == null) {
      throw StateError('카메라가 초기화되지 않았습니다.');
    }

    if (!controller.value.isRecordingVideo) {
      throw StateError('녹화 중이 아닙니다.');
    }

    try {
      final xFile = await controller.stopVideoRecording();
      
      // 비디오 파일을 영구 저장소로 복사
      final appDir = await getApplicationDocumentsDirectory();
      final videoDir = Directory('${appDir.path}/videos');
      if (!await videoDir.exists()) {
        await videoDir.create(recursive: true);
      }
      
      final fileName = xFile.path.split('/').last;
      final newPath = '${videoDir.path}/$fileName';
      await File(xFile.path).copy(newPath);
      
      // 썸네일 생성
      final thumbnailPath = await generateThumbnail(newPath) ?? '';
      
      return RecordingResult(
        videoPath: newPath,
        thumbnailPath: thumbnailPath,
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<CameraDescription>> getAvailableCameras() async {
    try {
      return await availableCameras();
    } catch (e) {
      return [];
    }
  }
} 