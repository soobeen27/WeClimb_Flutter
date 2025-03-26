// import 'dart:io';
// import 'dart:async';
// import 'package:camera/camera.dart';
// import 'package:gallery_saver/gallery_saver.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:photo_manager/photo_manager.dart';
// import 'package:video_thumbnail/video_thumbnail.dart' as vt;
// import 'package:flutter/services.dart';

// class CameraService {
//   CameraController? _controller;
//   List<CameraDescription>? cameras;
//   final ResolutionPreset _currentResolution =
//       ResolutionPreset.veryHigh;

//   // 비율 관련 설정 - 고정된 9:16 비율 사용
//   final double _targetAspectRatio = 9 / 16; // 16:9 세로모드

//   // 상태 추적 변수
//   final bool _isChangingAspectRatio = false;

//   Future<void> initialize() async {
//     try {
//       print('카메라 서비스 초기화 시작');

//       // 이미 초기화된 컨트롤러가 있으면 해제
//       if (_controller != null) {
//         print('기존 컨트롤러 상태: initialized=${_controller!.value.isInitialized}');
//         if (_controller!.value.isInitialized) {
//           print('기존 카메라 컨트롤러 해제 시도...');
//           await _controller!.dispose();
//           print('기존 카메라 컨트롤러 해제 완료');
//         }
//       }

//       // 더 안정적인 카메라 초기화 시도
//       int retryCount = 0;
//       const maxRetries = 3;
      
//       while (retryCount < maxRetries) {
//         try {
//           print('사용 가능한 카메라 검색 중... (시도 ${retryCount + 1}/$maxRetries)');
//           cameras = await availableCameras().timeout(
//             const Duration(seconds: 5),
//             onTimeout: () {
//               throw TimeoutException('카메라 검색 시간 초과');
//             },
//           );

//           if (cameras == null || cameras!.isEmpty) {
//             throw CameraException(
//               '사용 가능한 카메라 없음',
//               '사용 가능한 카메라를 찾을 수 없습니다.',
//             );
//           }

//           print('사용 가능한 카메라: ${cameras!.length}개');
//           cameras!.forEach((camera) {
//             print('- ${camera.name} (${camera.lensDirection})');
//           });

//           // 아이폰 12에서 더 안정적인 결과를 얻기 위해 해상도 조정
//           final resolution = Platform.isIOS ? ResolutionPreset.high : _currentResolution;
//           print('선택된 해상도: $resolution');

//           print('카메라 컨트롤러 생성 중...');
//           _controller = CameraController(
//             cameras![0],
//             resolution,
//             enableAudio: true,
//             imageFormatGroup: Platform.isIOS
//                 ? ImageFormatGroup.bgra8888
//                 : ImageFormatGroup.yuv420,
//           );

//           print('카메라 컨트롤러 초기화 중...');
//           await _controller!.initialize().timeout(
//             const Duration(seconds: 5),
//             onTimeout: () {
//               throw TimeoutException('카메라 컨트롤러 초기화 시간 초과');
//             },
//           );

//           // 카메라 방향을 세로 모드로 고정
//           await _controller!.lockCaptureOrientation(DeviceOrientation.portraitUp);
          
//           print('카메라 초기화 성공');
//           break;
//         } catch (e) {
//           retryCount++;
//           print('카메라 초기화 실패 ($retryCount/$maxRetries): $e');
          
//           if (_controller != null) {
//             try {
//               await _controller!.dispose();
//               print('실패한 컨트롤러 해제됨');
//             } catch (disposeError) {
//               print('컨트롤러 해제 중 오류: $disposeError');
//             }
//           }

//           if (retryCount >= maxRetries) {
//             rethrow;
//           }
          
//           // 재시도 전 대기
//           print('재시도 전 1초 대기...');
//           await Future.delayed(const Duration(seconds: 1));
//         }
//       }
//     } catch (e) {
//       print('카메라 서비스 초기화 실패: $e');
//       rethrow;
//     }
//   }

//   CameraController get controller {
//     if (_controller == null) {
//       throw StateError('카메라 컨트롤러가 초기화되지 않았습니다.');
//     }
//     return _controller!;
//   }

//   // 비율 변경 중인지 확인하는 getter
//   bool get isChangingAspectRatio => false; // 항상 false 반환

//   void dispose() {
//     try {
//       if (_controller != null && _controller!.value.isInitialized) {
//         _controller!.dispose();
//         print('카메라 컨트롤러 해제됨');
//       }
//     } catch (e) {
//       print('카메라 컨트롤러 해제 중 오류: $e');
//     }
//   }

//   // 카메라 비율 설정 메소드 - 비활성화 (항상 9:16 비율 사용)
//   Future<void> setAspectRatio(double aspectRatio) async {
//     // 비율 변경 기능 비활성화 (항상 9:16 비율 사용)
//     return;
//   }

//   // 카메라 미리보기 일시정지
//   Future<void> pausePreview() async {
//     try {
//       await _controller?.pausePreview();
//     } catch (e) {
//       print('미리보기 일시정지 실패: $e');
//     }
//   }

//   // 카메라 미리보기 재개
//   Future<void> resumePreview() async {
//     try {
//       await _controller?.resumePreview();
//     } catch (e) {
//       print('미리보기 재개 실패: $e');
//     }
//   }

//   // 임시 파일 경로 생성
//   Future<String> getFilePath(String extension) async {
//     final directory = await getTemporaryDirectory();
//     return '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.$extension';
//   }

//   // 갤러리에서 썸네일 생성 (메모리 최적화)
//   Future<String?> generateThumbnail(String videoPath) async {
//     try {
//       final thumbnailDir = await getTemporaryDirectory();
//       final thumbnailPath =
//           '${thumbnailDir.path}/${DateTime.now().millisecondsSinceEpoch}_thumb.jpg';

//       final thumbnail = await vt.VideoThumbnail.thumbnailFile(
//         video: videoPath,
//         thumbnailPath: thumbnailPath,
//         imageFormat: vt.ImageFormat.JPEG,
//         quality: 65, // 품질 낮춤 (메모리 최적화)
//         maxHeight: 128, // 썸네일 크기 제한 (메모리 최적화)
//         maxWidth: 128,
//       );
//       return thumbnail;
//     } catch (e) {
//       print('썸네일 생성 실패: $e');
//       return null;
//     }
//   }

//   // 녹화 시작
//   Future<void> startRecording() async {
//     final controller = _controller;
//     if (controller == null) {
//       throw StateError('카메라가 초기화되지 않았습니다.');
//     }

//     if (!controller.value.isInitialized) {
//       throw StateError('카메라가 아직 초기화되지 않았습니다.');
//     }

//     if (controller.value.isRecordingVideo) {
//       print('이미 녹화 중입니다.');
//       return;
//     }

//     try {
//       await controller.startVideoRecording();
//     } catch (e) {
//       print('녹화 시작 실패: $e');
//       rethrow;
//     }
//   }

//   // 녹화 중지 - 개선된 메모리 관리 버전
//   Future<RecordingResult> stopRecording() async {
//     final controller = _controller;
//     if (controller == null) {
//       throw StateError('카메라가 초기화되지 않았습니다.');
//     }

//     if (!controller.value.isRecordingVideo) {
//       throw StateError('녹화 중이 아닙니다.');
//     }

//     try {
//       final xFile = await controller.stopVideoRecording();
//       // TODO: 썸네일 생성 로직 추가
//       return RecordingResult(
//         videoPath: xFile.path,
//         thumbnailPath: '', // 임시로 빈 문자열
//       );
//     } catch (e) {
//       print('녹화 중지 실패: $e');
//       rethrow;
//     }
//   }

//   Future<List<CameraDescription>> getAvailableCameras() async {
//     try {
//       return await availableCameras();
//     } catch (e) {
//       print('카메라 목록 가져오기 실패: $e');
//       return [];
//     }
//   }
// }

// class RecordingResult {
//   final String videoPath;
//   final String thumbnailPath;

//   RecordingResult({
//     required this.videoPath,
//     required this.thumbnailPath,
//   });
// }
