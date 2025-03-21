import 'dart:io';
import 'dart:async';
import 'package:camera/camera.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:video_thumbnail/video_thumbnail.dart' as vt;

class CameraService {
  CameraController? _controller;
  List<CameraDescription>? cameras;
  final ResolutionPreset _currentResolution =
      ResolutionPreset.veryHigh;

  // 비율 관련 설정 - 고정된 9:16 비율 사용
  final double _targetAspectRatio = 9 / 16; // 16:9 세로모드

  // 상태 추적 변수
  final bool _isChangingAspectRatio = false;

  Future<void> initialize() async {
    try {
      print('카메라 서비스 초기화 시작');

      // 이미 초기화된 컨트롤러가 있으면 해제
      if (_controller != null && _controller!.value.isInitialized) {
        await _controller!.dispose();
        print('기존 카메라 컨트롤러 해제됨');
      }

      // 더 안정적인 카메라 초기화 시도
      int retryCount = 0;
      const maxRetries = 3;
      
      while (retryCount < maxRetries) {
        try {
          cameras = await availableCameras();
          if (cameras == null || cameras!.isEmpty) {
            throw CameraException(
              '사용 가능한 카메라 없음',
              '사용 가능한 카메라를 찾을 수 없습니다.',
            );
          }

          print('사용 가능한 카메라: ${cameras!.length}개');

          // 아이폰 12에서 더 안정적인 결과를 얻기 위해 해상도 조정
          final resolution = Platform.isIOS ? ResolutionPreset.high : _currentResolution;

          _controller = CameraController(
            cameras![0],
            resolution,
            enableAudio: true,
            imageFormatGroup: ImageFormatGroup.jpeg,
          );

          print('카메라 컨트롤러 생성 완료, 초기화 시작');

          await _controller!.initialize().timeout(
            const Duration(seconds: 15), // 타임아웃 시간 증가
            onTimeout: () {
              print('카메라 초기화 시간 초과');
              throw TimeoutException('카메라 초기화 시간 초과');
            },
          );

          print('카메라 초기화 완료');
          return;
        } catch (e) {
          retryCount++;
          print('카메라 초기화 시도 $retryCount 실패: $e');
          
          // 마지막 시도에서도 실패한 경우 예외 발생
          if (retryCount >= maxRetries) {
            rethrow;
          }
          
          // 재시도 전 잠시 대기
          await Future.delayed(Duration(seconds: 1));
          
          // 기존 컨트롤러 정리
          if (_controller != null) {
            try {
              await _controller!.dispose();
            } catch (disposeError) {
              print('컨트롤러 정리 중 오류: $disposeError');
            }
            _controller = null;
          }
        }
      }
    } catch (e) {
      print('카메라 초기화 오류: $e');
      rethrow; // 오류를 상위로 전파
    }
  }

  CameraController get controller {
    if (_controller == null) {
      throw StateError('카메라 컨트롤러가 초기화되지 않았습니다.');
    }
    return _controller!;
  }

  // 비율 변경 중인지 확인하는 getter
  bool get isChangingAspectRatio => false; // 항상 false 반환

  void dispose() {
    try {
      if (_controller != null && _controller!.value.isInitialized) {
        _controller!.dispose();
        print('카메라 컨트롤러 해제됨');
      }
    } catch (e) {
      print('카메라 컨트롤러 해제 중 오류: $e');
    }
  }

  // 카메라 비율 설정 메소드 - 비활성화 (항상 9:16 비율 사용)
  Future<void> setAspectRatio(double aspectRatio) async {
    // 비율 변경 기능 비활성화 (항상 9:16 비율 사용)
    return;
  }

  // 카메라 미리보기 일시정지
  Future<void> pausePreview() async {
    if (_controller != null && _controller!.value.isInitialized) {
      await _controller!.pausePreview();
    }
  }

  // 카메라 미리보기 재개
  Future<void> resumePreview() async {
    if (_controller != null && _controller!.value.isInitialized) {
      await _controller!.resumePreview();
    }
  }

  // 임시 파일 경로 생성
  Future<String> getFilePath(String extension) async {
    final directory = await getTemporaryDirectory();
    return '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.$extension';
  }

  // 갤러리에서 썸네일 생성 (메모리 최적화)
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
      print('썸네일 생성 실패: $e');
      return null;
    }
  }

  // 녹화 시작
  Future<void> startRecording() async {
    try {
      if (_controller == null || !_controller!.value.isInitialized) {
        throw StateError('카메라가 초기화되지 않아 녹화를 시작할 수 없습니다.');
      }
      await _controller!.startVideoRecording();
    } catch (e) {
      print('녹화 시작 실패: $e');
      rethrow;
    }
  }

  // 녹화 중지 - 개선된 메모리 관리 버전
  Future<RecordingResult> stopRecording() async {
    try {
      if (_controller == null || !_controller!.value.isInitialized) {
        throw StateError('카메라가 초기화되지 않아 녹화를 중지할 수 없습니다.');
      }

      // 1. 임시 비디오 파일 생성
      final XFile videoFile = await _controller!.stopVideoRecording();
      final String tempVideoPath = videoFile.path;

      // 2. 갤러리에 저장
      final bool? saveResult = await GallerySaver.saveVideo(
        tempVideoPath,
      );
      if (saveResult != true) {
        throw Exception('갤러리 저장 실패');
      }

      // 3. 갤러리 URI 가져오기
      final String? galleryUri = await _getRecentlySavedVideoUri(
        tempVideoPath,
      );

      // 4. 썸네일 생성 (저해상도로)
      final String? thumbnailPath = await generateThumbnail(
        tempVideoPath,
      );

      // 5. 임시 비디오 파일 삭제 (메모리 최적화)
      await _deleteTemporaryFile(tempVideoPath);

      // 6. 결과 반환 (갤러리 URI 사용)
      return RecordingResult(
        videoPath:
            galleryUri ?? tempVideoPath, // 갤러리 URI를 우선 사용, 실패 시 임시 경로
        thumbnailPath: thumbnailPath,
        isGalleryUri: galleryUri != null, // 갤러리 URI 여부 표시
      );
    } catch (e) {
      print('녹화 중지 및 처리 실패: $e');
      rethrow;
    }
  }

  // 갤러리에서 최근 저장된 비디오 URI 가져오기
  Future<String?> _getRecentlySavedVideoUri(
    String originalPath,
  ) async {
    try {
      // 1. 갤러리 권한 요청
      final permission = await PhotoManager.requestPermissionExtend();
      if (!permission.isAuth) {
        return null;
      }

      // 2. 모든 비디오 앨범 가져오기
      final List<AssetPathEntity> albums =
          await PhotoManager.getAssetPathList(
            type: RequestType.video,
            hasAll: true,
          );

      if (albums.isEmpty) {
        return null;
      }

      // 3. 최신 비디오 찾기
      final recentAlbum = albums.first;
      final List<AssetEntity> videos = await recentAlbum
          .getAssetListRange(start: 0, end: 5);

      if (videos.isEmpty) {
        return null;
      }

      // 최근 저장된 비디오 가져오기
      final mostRecentVideo = videos.first;
      final File? videoFile = await mostRecentVideo.originFile;

      return videoFile?.path;
    } catch (e) {
      print('갤러리 URI 가져오기 실패: $e');
      return null;
    }
  }

  // 임시 파일 삭제
  Future<void> _deleteTemporaryFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
        print('임시 파일 삭제 완료: $path');
      }
    } catch (e) {
      print('임시 파일 삭제 실패: $e');
    }
  }
}

class RecordingResult {
  final String videoPath;
  final String? thumbnailPath;
  final bool isGalleryUri;

  RecordingResult({
    required this.videoPath,
    this.thumbnailPath,
    this.isGalleryUri = false,
  });
}
