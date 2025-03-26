// import 'dart:io';
// import 'dart:typed_data';
// import 'package:path_provider/path_provider.dart';
// import 'package:photo_manager/photo_manager.dart';
// import 'package:gallery_saver/gallery_saver.dart';
// import 'package:video_thumbnail/video_thumbnail.dart';
// import 'package:weclimbRevive/domain/entities/attempt.dart';

// class GalleryService {
//   // 썸네일 캐시 - 메모리 최적화 (LRU 캐시 구현)
//   final Map<String, Uint8List> _thumbnailCache = {};
//   final int _maxCacheSize = 20; // 최대 20개 썸네일만 캐싱
//   final List<String> _cacheOrder = []; // LRU 구현을 위한 접근 순서 추적

//   Future<bool> _requestGalleryPermission() async {
//     final PermissionState ps = await PhotoManager.requestPermissionExtend();
//     return ps.isAuth;
//   }

//   Future<String?> saveVideoToGallery(String videoPath) async {
//     try {
//       final hasPermission = await _requestGalleryPermission();
//       if (!hasPermission) {
//         print('갤러리 권한이 없습니다.');
//         return null;
//       }

//       final success = await GallerySaver.saveVideo(videoPath);
//       if (success != true) {
//         print('갤러리 저장 실패');
//         return null;
//       }
//       print('갤러리 저장 성공: $videoPath');
//       return videoPath;
//     } catch (e) {
//       print('갤러리 저장 중 에러 발생: $e');
//       return null;
//     }
//   }

//   Future<String?> generateThumbnail(String videoPath) async {
//     if (videoPath.isEmpty) {
//       print('썸네일 생성 실패: 비디오 경로가 비어있음');
//       return null;
//     }

//     try {
//       final tempDir = await getTemporaryDirectory();
//       final timestamp = DateTime.now().millisecondsSinceEpoch;
//       final thumbnailDir = Directory('${tempDir.path}/thumbnails_$timestamp');
      
//       // 썸네일 디렉토리가 없으면 생성
//       if (!await thumbnailDir.exists()) {
//         await thumbnailDir.create(recursive: true);
//       }
      
//       final thumbnailPath = await VideoThumbnail.thumbnailFile(
//         video: videoPath,
//         thumbnailPath: thumbnailDir.path,
//         imageFormat: ImageFormat.JPEG,
//         quality: 75,
//       );

//       if (thumbnailPath == null || thumbnailPath.isEmpty) {
//         print('썸네일 생성 실패: 생성된 경로가 비어있음');
//         return null;
//       }

//       // 생성된 파일 존재 확인
//       if (!File(thumbnailPath).existsSync()) {
//         print('썸네일 생성 실패: 파일이 생성되지 않음');
//         return null;
//       }

//       print('썸네일 생성 성공: $thumbnailPath');
//       return thumbnailPath;
//     } catch (e) {
//       print('썸네일 생성 중 에러 발생: $e');
//       return null;
//     }
//   }

//   /// 비디오 썸네일 캐싱 로드
//   Future<Uint8List?> getVideoThumbnail(
//     String videoPath, {
//     int quality = 50,
//   }) async {
//     // 1. 캐시에서 먼저 확인
//     if (_thumbnailCache.containsKey(videoPath)) {
//       // LRU 캐시 업데이트
//       _cacheOrder.remove(videoPath);
//       _cacheOrder.add(videoPath);
//       return _thumbnailCache[videoPath];
//     }

//     try {
//       // 2. 캐시에 없으면 생성
//       final thumbnailBytes = await VideoThumbnail.thumbnailData(
//         video: videoPath,
//         imageFormat: ImageFormat.JPEG,
//         quality: quality,
//         maxHeight: 200,
//         maxWidth: 200,
//       );

//       if (thumbnailBytes != null) {
//         // 3. 캐시에 저장
//         _addToCache(videoPath, thumbnailBytes);
//         return thumbnailBytes;
//       }
//       return null;
//     } catch (e) {
//       print('썸네일 로드 실패: $e');
//       return null;
//     }
//   }

//   // LRU 캐시에 추가
//   void _addToCache(String key, Uint8List value) {
//     // 캐시 크기 초과시 가장 오래된 항목 제거
//     if (_thumbnailCache.length >= _maxCacheSize) {
//       final oldestKey = _cacheOrder.removeAt(0);
//       _thumbnailCache.remove(oldestKey);
//     }

//     // 새 항목 추가
//     _thumbnailCache[key] = value;
//     _cacheOrder.add(key);
//   }

//   // 메모리 최적화를 위한 캐시 정리
//   void clearCache() {
//     _thumbnailCache.clear();
//     _cacheOrder.clear();
//   }

//   Future<void> cleanupTemporaryFiles() async {
//     try {
//       final tempDir = await getTemporaryDirectory();
      
//       // 썸네일 디렉토리 정리
//       final thumbnailDir = Directory('${tempDir.path}/thumbnails');
//       if (await thumbnailDir.exists()) {
//         await thumbnailDir.delete(recursive: true);
//         print('썸네일 디렉토리 정리 완료');
//       }
      
//       // 임시 비디오 파일 정리
//       final tempFiles = await tempDir.list().where((entity) {
//         return entity.path.endsWith('.mp4') || 
//                entity.path.endsWith('.jpg') || 
//                entity.path.endsWith('.jpeg');
//       }).toList();
      
//       for (final file in tempFiles) {
//         if (await file.exists()) {
//           await file.delete();
//           print('임시 파일 삭제: ${file.path}');
//         }
//       }
      
//       print('임시 파일 정리 완료');
//     } catch (e) {
//       print('임시 파일 정리 중 에러 발생: $e');
//     }
//   }

//   /// 갤러리에서 비디오 파일 삭제
//   Future<bool> deleteVideosFromGallery(List<Attempt> attemptsToDelete) async {
//     if (attemptsToDelete.isEmpty) return true;

//     try {
//       final hasPermission = await _requestGalleryPermission();
//       if (!hasPermission) {
//         print('갤러리 권한이 없습니다.');
//         return false;
//       }

//       // 모든 앨범에서 비디오 검색
//       final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
//         type: RequestType.video,
//         hasAll: true,
//         onlyAll: true,  // 모든 미디어를 포함하는 앨범만 가져오기
//       );

//       if (albums.isEmpty) {
//         print('갤러리에서 앨범을 찾을 수 없습니다.');
//         return false;
//       }

//       final recentAlbum = albums.first;
//       print('검색할 앨범: ${recentAlbum.name}');

//       // 최근 500개 비디오 검색 (충분한 범위 확보)
//       final List<AssetEntity> videos = await recentAlbum.getAssetListRange(
//         start: 0,
//         end: 500,
//       );

//       print('검색된 비디오 수: ${videos.length}개');

//       if (videos.isEmpty) {
//         print('갤러리에서 비디오를 찾을 수 없습니다.');
//         return false;
//       }

//       final List<String> videoIdsToDelete = [];
//       final List<String> notFoundPaths = [];
//       final Map<String, bool> processedVideos = {};

//       // 각 시도 영상에 대해 처리
//       for (final attempt in attemptsToDelete) {
//         if (processedVideos[attempt.videoPath] == true) {
//           continue;
//         }

//         bool found = false;
//         final filename = attempt.videoPath.split('/').last;
//         print('검색할 비디오 파일명: $filename');
        
//         // 갤러리의 각 비디오와 매칭 시도
//         for (final video in videos) {
//           try {
//             final File? file = await video.originFile;
//             if (file != null) {
//               final videoFilename = file.path.split('/').last;
//               print('비교 중인 갤러리 비디오: $videoFilename');
              
//               if (videoFilename == filename || 
//                   file.path == attempt.videoPath || 
//                   attempt.videoPath.contains(videoFilename) ||
//                   videoFilename.contains(filename)) {  // 부분 일치도 확인
//                 videoIdsToDelete.add(video.id);
//                 _thumbnailCache.remove(attempt.videoPath);
//                 _cacheOrder.remove(attempt.videoPath);
//                 processedVideos[attempt.videoPath] = true;
//                 found = true;
//                 print('삭제할 비디오 찾음: $filename (갤러리 ID: ${video.id})');
//                 break;
//               }
//             }
//           } catch (e) {
//             print('비디오 파일 정보 읽기 실패: $e');
//             continue;
//           }
//         }

//         if (!found) {
//           notFoundPaths.add(attempt.videoPath);
//           print('갤러리에서 찾지 못한 비디오: $filename');
//         }
//       }

//       // 갤러리에서 비디오 삭제
//       if (videoIdsToDelete.isNotEmpty) {
//         print('삭제 시도할 비디오 ID 목록: $videoIdsToDelete');
//         final result = await PhotoManager.editor.deleteWithIds(videoIdsToDelete);
//         print('갤러리에서 ${videoIdsToDelete.length}개의 비디오 삭제 결과: $result');
        
//         if (result == false) {
//           print('갤러리 삭제 실패: deleteWithIds 반환값이 false');
//           return false;
//         }
//       }

//       // 갤러리에서 찾지 못한 비디오는 파일 시스템에서 직접 삭제 시도
//       if (notFoundPaths.isNotEmpty) {
//         print('파일 시스템에서 직접 삭제 시도: ${notFoundPaths.length}개');
//         for (final path in notFoundPaths) {
//           try {
//             final file = File(path);
//             if (await file.exists()) {
//               await file.delete();
//               print('파일 시스템에서 직접 삭제 성공: $path');
//             } else {
//               print('파일이 존재하지 않음: $path');
//             }
//           } catch (e) {
//             print('파일 직접 삭제 실패: $path, 오류: $e');
//           }
//         }
//       }

//       return true;
//     } catch (e) {
//       print('갤러리 비디오 삭제 중 에러 발생: $e');
//       return false;
//     }
//   }

//   /// 단일 비디오 파일 삭제
//   Future<bool> deleteVideo(String videoPath) async {
//     try {
//       // 갤러리에서 비디오 찾기
//       final List<AssetPathEntity> albums =
//           await PhotoManager.getAssetPathList(
//             type: RequestType.video,
//             hasAll: true,
//           );

//       if (albums.isEmpty) {
//         return false;
//       }

//       final recentAlbum = albums.first;
//       final List<AssetEntity> videos = await recentAlbum
//           .getAssetListRange(start: 0, end: 100);

//       // 비디오 찾기
//       String? videoIdToDelete;
//       final filename = videoPath.split('/').last;

//       for (final video in videos) {
//         final File? file = await video.originFile;
//         if (file != null &&
//             (file.path.contains(filename) ||
//                 file.path == videoPath ||
//                 videoPath.contains(file.path.split('/').last))) {
//           videoIdToDelete = video.id;

//           // 썸네일 캐시에서 제거
//           if (_thumbnailCache.containsKey(videoPath)) {
//             _thumbnailCache.remove(videoPath);
//             _cacheOrder.remove(videoPath);
//           }

//           break;
//         }
//       }

//       // 비디오 삭제
//       if (videoIdToDelete != null) {
//         await PhotoManager.editor.deleteWithIds([videoIdToDelete]);
//         return true;
//       }

//       // 갤러리에서 찾지 못한 경우 파일 시스템에서 직접 삭제 시도
//       try {
//         final file = File(videoPath);
//         if (await file.exists()) {
//           await file.delete();
//           return true;
//         }
//       } catch (e) {
//         print('파일 직접 삭제 실패: $videoPath, 오류: $e');
//       }

//       return false;
//     } catch (e) {
//       print('비디오 삭제 실패: $e');
//       return false;
//     }
//   }

//   /// 로컬 파일 삭제 (메모리 최적화)
//   Future<void> deleteLocalFiles(
//     List<Attempt> attemptsToDelete,
//   ) async {
//     if (attemptsToDelete.isEmpty) return;

//     try {
//       for (final attempt in attemptsToDelete) {
//         // 로컬 비디오 파일 삭제
//         final videoFile = File(attempt.videoPath);
//         if (await videoFile.exists()) {
//           await videoFile.delete();
//           print('로컬 비디오 파일 삭제됨: ${attempt.videoPath}');
//         }

//         // 썸네일 파일 삭제
//         if (attempt.thumbnailPath != null) {
//           final thumbnailFile = File(attempt.thumbnailPath!);
//           if (await thumbnailFile.exists()) {
//             await thumbnailFile.delete();
//             print('썸네일 파일 삭제됨: ${attempt.thumbnailPath}');
//           }
//         }

//         // 캐시에서도 제거
//         if (_thumbnailCache.containsKey(attempt.videoPath)) {
//           _thumbnailCache.remove(attempt.videoPath);
//           _cacheOrder.remove(attempt.videoPath);
//         }
//       }
//     } catch (e) {
//       print('로컬 파일 삭제 실패: $e');
//     }
//   }

//   /// 앱 종료시 호출 - 모든 리소스 정리
//   Future<void> dispose() async {
//     clearCache();
//     await cleanupTemporaryFiles();
//   }
// }
