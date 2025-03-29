import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:weclimbRevive/domain/entity/attempt.dart';
import 'package:weclimbRevive/data/data_source/gallery/gallery_datasource.dart';

class GalleryDataSourceImpl implements GalleryDataSource {
  // 썸네일 캐시 - 메모리 최적화 (LRU 캐시 구현)
  final Map<String, Uint8List> _thumbnailCache = {};
  final int _maxCacheSize = 20; // 최대 20개 썸네일만 캐싱
  final List<String> _cacheOrder = []; // LRU 구현을 위한 접근 순서 추적

  @override
  Future<bool> requestGalleryPermission() async {
    final PermissionState ps = await PhotoManager.requestPermissionExtend();
    return ps.isAuth;
  }

  @override
  Future<String?> saveVideoToGallery(String videoPath) async {
    try {
      final hasPermission = await requestGalleryPermission();
      if (!hasPermission) {
        return null;
      }

      final success = await GallerySaver.saveVideo(videoPath);
      if (success != true) {
        return null;
      }

      // 갤러리에 저장된 비디오의 실제 경로 가져오기
      final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
        type: RequestType.video,
        hasAll: true,
        onlyAll: true,
      );

      if (albums.isEmpty) {
        return null;
      }

      final recentAlbum = albums.first;
      final List<AssetEntity> videos = await recentAlbum.getAssetListRange(
        start: 0,
        end: 1,  // 가장 최근 비디오만 가져오기
      );

      if (videos.isEmpty) {
        return null;
      }

      final File? file = await videos.first.originFile;
      return file?.path;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<String?> generateThumbnail(String videoPath) async {
    if (videoPath.isEmpty) {
      return null;
    }

    try {
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final thumbnailDir = Directory('${tempDir.path}/thumbnails_$timestamp');
      
      // 썸네일 디렉토리가 없으면 생성
      if (!await thumbnailDir.exists()) {
        await thumbnailDir.create(recursive: true);
      }
      
      final thumbnailPath = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: thumbnailDir.path,
        imageFormat: ImageFormat.JPEG,
        quality: 75,
      );

      if (thumbnailPath == null || thumbnailPath.isEmpty) {
        return null;
      }

      // 생성된 파일 존재 확인
      if (!File(thumbnailPath).existsSync()) {
        return null;
      }

      return thumbnailPath;
    } catch (e) {
      return null;
    }
  }

  @override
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
      final thumbnailBytes = await VideoThumbnail.thumbnailData(
        video: videoPath,
        imageFormat: ImageFormat.JPEG,
        quality: quality,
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
      return null;
    }
  }

  // LRU 캐시에 추가
  void _addToCache(String key, Uint8List value) {
    // 캐시 크기 제한 확인
    if (_thumbnailCache.length >= _maxCacheSize) {
      // 가장 오래된 항목 제거
      final oldestKey = _cacheOrder.removeAt(0);
      _thumbnailCache.remove(oldestKey);
    }
    
    // 새 항목 추가
    _thumbnailCache[key] = value;
    _cacheOrder.add(key);
    
    // 큰 이미지를 캐싱하는 경우 메모리 부족 상황 방지
    final totalCacheSize = _estimateCacheSize();
    if (totalCacheSize > 100 * 1024 * 1024) { // 100MB 초과 시
      _shrinkCache(50 * 1024 * 1024); // 50MB 목표로 축소
    }
  }
  
  // 캐시 크기 추정
  int _estimateCacheSize() {
    int totalSize = 0;
    _thumbnailCache.forEach((_, data) {
      totalSize += data.length;
    });
    return totalSize;
  }
  
  // 캐시 축소
  void _shrinkCache(int targetSizeBytes) {
    // 현재 캐시 크기가 목표보다 크면 계속 축소
    while (_estimateCacheSize() > targetSizeBytes && _cacheOrder.isNotEmpty) {
      final oldestKey = _cacheOrder.removeAt(0);
      _thumbnailCache.remove(oldestKey);
    }
  }

  @override
  void clearCache() {
    _thumbnailCache.clear();
    _cacheOrder.clear();
  }

  @override
  Future<void> cleanupTemporaryFiles() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final files = await tempDir.list().toList();
      
      // 현재 시간 기준 1시간 이상 지난 임시 파일만 정리
      final now = DateTime.now();
      final oneHourAgo = now.subtract(const Duration(hours: 1));
      
      int deletedCount = 0;
      int totalSize = 0;
      
      for (final entity in files) {
        if (entity is File) {
          try {
            final stat = await entity.stat();
            final fileModTime = stat.modified;
            final fileSize = await entity.length();
            
            // 비디오/이미지 관련 파일만 정리 (임시 파일 패턴)
            if ((entity.path.contains('.mp4') || 
                 entity.path.contains('.jpg') || 
                 entity.path.contains('_thumb_') ||
                 entity.path.contains('cropped_')) && 
                fileModTime.isBefore(oneHourAgo)) {
              
              await entity.delete();
              deletedCount++;
              totalSize += fileSize;
            }
          } catch (e) {
            // 개별 파일 처리 오류는 무시
          }
        }
      }
      
      // 캐시 정리
      _clearLRUCacheIfNeeded(true);
      
    } catch (e) {
      // 임시 파일 정리 실패 - 무시하고 계속 진행
    }
  }
  
  // LRU 캐시 정리 - 필요시 강제 정리
  void _clearLRUCacheIfNeeded(bool force) {
    try {
      // 캐시 크기가 제한을 초과하거나 강제 정리 요청이 있을 경우
      if (force || _cacheOrder.length > _maxCacheSize) {
        // 캐시 크기가 최대 크기의 70%가 될 때까지 정리
        final targetSize = (_maxCacheSize * 0.7).toInt();
        while (_cacheOrder.length > targetSize && _cacheOrder.isNotEmpty) {
          final oldestKey = _cacheOrder.removeAt(0);
          _thumbnailCache.remove(oldestKey);
        }
      }
    } catch (e) {
      // 캐시 정리 중 오류 - 무시
    }
  }

  @override
  Future<bool> deleteVideosFromGallery(List<Attempt> attemptsToDelete) async {
    if (attemptsToDelete.isEmpty) return true;

    try {
      final hasPermission = await requestGalleryPermission();
      if (!hasPermission) {
        return false;
      }

      // 모든 앨범에서 비디오 검색
      final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
        type: RequestType.video,
        hasAll: true,
        onlyAll: true,  // 모든 미디어를 포함하는 앨범만 가져오기
      );

      if (albums.isEmpty) {
        return false;
      }

      final recentAlbum = albums.first;

      // 최근 500개 비디오 검색 (충분한 범위 확보)
      final List<AssetEntity> videos = await recentAlbum.getAssetListRange(
        start: 0,
        end: 500,
      );

      if (videos.isEmpty) {
        return false;
      }

      final List<String> videoIdsToDelete = [];
      final List<String> notFoundPaths = [];
      final Map<String, bool> processedVideos = {};

      // 각 시도 영상에 대해 처리
      for (final attempt in attemptsToDelete) {
        if (processedVideos[attempt.videoPath] == true) {
          continue;
        }

        bool found = false;
        final filename = attempt.videoPath.split('/').last;
        
        // 갤러리의 각 비디오와 매칭 시도
        for (final video in videos) {
          try {
            final File? file = await video.originFile;
            if (file != null) {
              final videoFilename = file.path.split('/').last;
              
              // 파일명이 정확히 일치하거나, 경로가 일치하거나, 부분 일치하는 경우
              if (videoFilename == filename || 
                  file.path == attempt.videoPath || 
                  attempt.videoPath.contains(videoFilename) ||
                  videoFilename.contains(filename)) {
                videoIdsToDelete.add(video.id);
                processedVideos[attempt.videoPath] = true;
                found = true;
                break;
              }
            }
          } catch (e) {
            continue;
          }
        }

        if (!found) {
          notFoundPaths.add(attempt.videoPath);
        }
      }

      // 갤러리에서 비디오 삭제
      if (videoIdsToDelete.isNotEmpty) {
        final result = await PhotoManager.editor.deleteWithIds(videoIdsToDelete);
        if (result == false) {
          return false;
        }
      }

      // 갤러리에서 찾지 못한 비디오는 파일 시스템에서 직접 삭제 시도
      if (notFoundPaths.isNotEmpty) {
        for (final path in notFoundPaths) {
          try {
            final file = File(path);
            if (await file.exists()) {
              await file.delete();
            }
          } catch (e) {
            // 파일 삭제 실패는 무시하고 계속 진행
          }
        }
      }

      // 썸네일 삭제
      for (final attempt in attemptsToDelete) {
        if (attempt.thumbnailPath != null && attempt.thumbnailPath!.isNotEmpty) {
          try {
            final thumbnailFile = File(attempt.thumbnailPath!);
            if (await thumbnailFile.exists()) {
              await thumbnailFile.delete();
            }
          } catch (e) {
            // 썸네일 삭제 실패는 무시하고 계속 진행
          }
        }
      }

      return true;
    } catch (e) {
      return false;
    }
  }
} 