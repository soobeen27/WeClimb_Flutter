import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:video_thumbnail/video_thumbnail.dart' as vt;
import 'package:weclimbRevive/domain/entities/attempt.dart';

class GalleryService {
  // 썸네일 캐시 - 메모리 최적화 (LRU 캐시 구현)
  final Map<String, Uint8List> _thumbnailCache = {};
  final int _maxCacheSize = 20; // 최대 20개 썸네일만 캐싱
  final List<String> _cacheOrder = []; // LRU 구현을 위한 접근 순서 추적

  /// 비디오 썸네일 캐싱 로드
  Future<Uint8List?> getVideoThumbnail(
    String videoPath, {
    int quality = 50,
  }) async {
    // 1. 캐시에서 먼저 확인
    if (_thumbnailCache.containsKey(videoPath)) {
      // LRU 캐시 업데이트
      _cacheOrder.remove(videoPath);
      _cacheOrder.add(videoPath);
      return _thumbnailCache[videoPath];
    }

    try {
      // 2. 캐시에 없으면 생성
      final thumbnailBytes = await vt.VideoThumbnail.thumbnailData(
        video: videoPath,
        imageFormat: vt.ImageFormat.JPEG,
        quality: quality, // 낮은 품질로 메모리 절약
        maxHeight: 200,
        maxWidth: 200,
      );

      if (thumbnailBytes != null) {
        // 3. 캐시에 저장
        _addToCache(videoPath, thumbnailBytes);
        return thumbnailBytes;
      }
      return null;
    } catch (e) {
      print('썸네일 로드 실패: $e');
      return null;
    }
  }

  // LRU 캐시에 추가
  void _addToCache(String key, Uint8List value) {
    // 캐시 크기 초과시 가장 오래된 항목 제거
    if (_thumbnailCache.length >= _maxCacheSize) {
      final oldestKey = _cacheOrder.removeAt(0);
      _thumbnailCache.remove(oldestKey);
    }

    // 새 항목 추가
    _thumbnailCache[key] = value;
    _cacheOrder.add(key);
  }

  // 메모리 최적화를 위한 캐시 정리
  void clearCache() {
    _thumbnailCache.clear();
    _cacheOrder.clear();
  }

  /// 갤러리에서 비디오 파일 삭제
  Future<bool> deleteVideosFromGallery(
    List<Attempt> attemptsToDelete,
  ) async {
    if (attemptsToDelete.isEmpty) return true;

    try {
      // 갤러리에서 모든 비디오 파일 한 번에 찾기
      final List<AssetPathEntity> albums =
          await PhotoManager.getAssetPathList(
            type: RequestType.video,
            hasAll: true,
          );

      if (albums.isEmpty) {
        return false;
      }

      final recentAlbum = albums.first;
      // 최대 300개까지 조회 (메모리 효율성)
      final List<AssetEntity> videos = await recentAlbum
          .getAssetListRange(start: 0, end: 300);

      // 삭제할 비디오 ID 목록 수집
      final List<String> videoIdsToDelete = [];
      List<String> notFoundPaths = [];

      for (final attempt in attemptsToDelete) {
        bool found = false;
        final filename = attempt.videoPath.split('/').last;
        for (final video in videos) {
          final File? file = await video.originFile;
          if (file != null &&
              (file.path.contains(filename) ||
                  file.path == attempt.videoPath ||
                  attempt.videoPath.contains(
                    file.path.split('/').last,
                  ))) {
            videoIdsToDelete.add(video.id);

            // 삭제할 비디오 관련 썸네일도 캐시에서 제거
            if (_thumbnailCache.containsKey(attempt.videoPath)) {
              _thumbnailCache.remove(attempt.videoPath);
              _cacheOrder.remove(attempt.videoPath);
            }

            found = true;
            break;
          }
        }

        if (!found) {
          notFoundPaths.add(attempt.videoPath);
        }
      }

      // 모든 비디오 한 번에 삭제
      if (videoIdsToDelete.isNotEmpty) {
        await PhotoManager.editor.deleteWithIds(videoIdsToDelete);
        print('갤러리에서 ${videoIdsToDelete.length}개의 비디오가 삭제되었습니다.');

        if (notFoundPaths.isNotEmpty) {
          print('찾지 못한 비디오: ${notFoundPaths.length}개');
          // 경로 기반 삭제 시도
          for (final path in notFoundPaths) {
            try {
              final file = File(path);
              if (await file.exists()) {
                await file.delete();
                print('파일 경로로 직접 삭제: $path');
              }
            } catch (e) {
              print('파일 직접 삭제 실패: $path, 오류: $e');
            }
          }
        }

        return true;
      }
      return false;
    } catch (e) {
      print('갤러리 비디오 삭제 실패: $e');
      return false;
    }
  }

  /// 단일 비디오 파일 삭제
  Future<bool> deleteVideo(String videoPath) async {
    try {
      // 갤러리에서 비디오 찾기
      final List<AssetPathEntity> albums =
          await PhotoManager.getAssetPathList(
            type: RequestType.video,
            hasAll: true,
          );

      if (albums.isEmpty) {
        return false;
      }

      final recentAlbum = albums.first;
      final List<AssetEntity> videos = await recentAlbum
          .getAssetListRange(start: 0, end: 100);

      // 비디오 찾기
      String? videoIdToDelete;
      final filename = videoPath.split('/').last;

      for (final video in videos) {
        final File? file = await video.originFile;
        if (file != null &&
            (file.path.contains(filename) ||
                file.path == videoPath ||
                videoPath.contains(file.path.split('/').last))) {
          videoIdToDelete = video.id;

          // 썸네일 캐시에서 제거
          if (_thumbnailCache.containsKey(videoPath)) {
            _thumbnailCache.remove(videoPath);
            _cacheOrder.remove(videoPath);
          }

          break;
        }
      }

      // 비디오 삭제
      if (videoIdToDelete != null) {
        await PhotoManager.editor.deleteWithIds([videoIdToDelete]);
        return true;
      }

      // 갤러리에서 찾지 못한 경우 파일 시스템에서 직접 삭제 시도
      try {
        final file = File(videoPath);
        if (await file.exists()) {
          await file.delete();
          return true;
        }
      } catch (e) {
        print('파일 직접 삭제 실패: $videoPath, 오류: $e');
      }

      return false;
    } catch (e) {
      print('비디오 삭제 실패: $e');
      return false;
    }
  }

  /// 로컬 파일 삭제 (메모리 최적화)
  Future<void> deleteLocalFiles(
    List<Attempt> attemptsToDelete,
  ) async {
    if (attemptsToDelete.isEmpty) return;

    try {
      for (final attempt in attemptsToDelete) {
        // 로컬 비디오 파일 삭제
        final videoFile = File(attempt.videoPath);
        if (await videoFile.exists()) {
          await videoFile.delete();
          print('로컬 비디오 파일 삭제됨: ${attempt.videoPath}');
        }

        // 썸네일 파일 삭제
        if (attempt.thumbnailPath != null) {
          final thumbnailFile = File(attempt.thumbnailPath!);
          if (await thumbnailFile.exists()) {
            await thumbnailFile.delete();
            print('썸네일 파일 삭제됨: ${attempt.thumbnailPath}');
          }
        }

        // 캐시에서도 제거
        if (_thumbnailCache.containsKey(attempt.videoPath)) {
          _thumbnailCache.remove(attempt.videoPath);
          _cacheOrder.remove(attempt.videoPath);
        }
      }
    } catch (e) {
      print('로컬 파일 삭제 실패: $e');
    }
  }

  /// 임시 파일 정리 - 앱 메모리 최적화
  Future<int> cleanupTemporaryFiles() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final entities = await tempDir.list().toList();
      int deletedCount = 0;

      for (final entity in entities) {
        if (entity is File) {
          final filename = entity.path.toLowerCase();
          // 비디오 파일과 썸네일만 삭제
          if (filename.endsWith('.mp4') ||
              filename.endsWith('.jpg') ||
              filename.endsWith('.jpeg') ||
              filename.endsWith('.png')) {
            try {
              await entity.delete();
              deletedCount++;
            } catch (e) {
              print('임시 파일 삭제 실패: ${entity.path}');
            }
          }
        }
      }

      print('$deletedCount개의 임시 파일이 정리되었습니다.');
      return deletedCount;
    } catch (e) {
      print('임시 파일 정리 실패: $e');
      return 0;
    }
  }

  /// 앱 종료시 호출 - 모든 리소스 정리
  Future<void> dispose() async {
    clearCache();
    await cleanupTemporaryFiles();
  }
}
