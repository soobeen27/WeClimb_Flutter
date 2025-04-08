import 'dart:io';
import 'dart:async';
import 'package:camera/camera.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:video_thumbnail/video_thumbnail.dart' as vt;
import 'package:flutter/services.dart';
<<<<<<< HEAD
import 'package:flutter/material.dart';
=======
>>>>>>> dev
import 'package:weclimb_revive/data/data_source/camera/camera_datasource.dart';

class CameraDataSourceImpl implements CameraDataSource {
  CameraController? _controller;
  List<CameraDescription>? cameras;
  final ResolutionPreset _currentResolution = ResolutionPreset.veryHigh;

  // 비율 관련 설정 - UI 표시 목적으로만 사용
  double _targetAspectRatio = 9 / 16; // 기본값 9:16
  bool _isChangingAspectRatio = false;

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

          // 모든 기기에서 1080p 해상도 사용
          final resolution = ResolutionPreset.veryHigh;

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
          
          // 초기 포커스 모드를 자동으로 설정
          await setFocusMode(FocusMode.auto);
          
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
  CameraController get controller => _controller!;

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
    // UI 레벨에서만 비율을 변경하므로 컨트롤러를 재초기화할 필요 없음
    if (_targetAspectRatio == aspectRatio) {
      return;
    }
    
    _targetAspectRatio = aspectRatio;
    // 실제 카메라 재초기화 없이 비율 변경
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
      // 임시 디렉토리 사용
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final random = (timestamp % 1000000).toString();
      final fileName = 'REC$timestamp$random$extension';
      return '${tempDir.path}/$fileName';
    } catch (e) {
      throw Exception('임시 파일 경로 생성 실패: $e');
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
      
      // 임시 저장소에 파일 이동
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final random = (timestamp % 1000000).toString();
      final fileName = 'REC$timestamp$random.mp4';
      final tempPath = '${tempDir.path}/$fileName';
      
      // 파일 이동
      await File(xFile.path).copy(tempPath);
      
      // 원본 파일 삭제
      await File(xFile.path).delete();
      
      // 썸네일 생성
      final thumbnailPath = await generateThumbnail(tempPath) ?? '';
      
      return RecordingResult(
        videoPath: tempPath,  // 임시 저장소의 파일 경로 반환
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
  
  @override
  Future<void> setFocusPoint(Offset point) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }
    
    try {
      // 포커스 및 노출 지점 설정
      await controller.setFocusPoint(point);
      await controller.setExposurePoint(point);
      
      // 현재 포커스 모드를 가져와서 lock 모드가 아니면 자동으로 설정
      if (controller.value.focusMode != FocusMode.locked) {
        await setFocusMode(FocusMode.auto);
      }
    } catch (e) {
      print('포커스 지점 설정 오류: $e');
    }
  }
  
  @override
  Future<void> setFocusMode(FocusMode mode) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }
    
    try {
      // supportedFocusModes 체크 없이 직접 설정 시도
      await controller.setFocusMode(mode);
    } catch (e) {
      print('포커스 모드 설정 오류: $e');
    }
  }
} 