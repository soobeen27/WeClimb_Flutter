import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:weclimb_revive/data/data_source/gallery/gallery_datasource.dart';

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
  Future<Map<String, String?>> saveVideoToGallery(String videoPath) async {
    try {
      final hasPermission = await requestGalleryPermission();
      if (!hasPermission) {
        print('갤러리 권한 없음');
        return {'path': null, 'assetId': null};
      }

      final success = await GallerySaver.saveVideo(videoPath);
      if (success != true) {
        print('GallerySaver 저장 실패');
        return {'path': null, 'assetId': null};
      }

      // 갤러리 업데이트 대기 및 검증
      await Future.delayed(Duration(milliseconds: 500)); // 1차 지연
      final originalFile = File(videoPath);
      // 파일이 존재하지 않으면 비교 불가, 즉시 실패 처리
      if (!await originalFile.exists()) {
          print('원본 비디오 파일($videoPath)이 존재하지 않아 비교 불가');
          return {'path': null, 'assetId': null};
      }
      final originalStat = await originalFile.stat();

      for (int attempt = 0; attempt < 3; attempt++) { // 최대 3번 시도
        final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
          type: RequestType.video, hasAll: true, onlyAll: true,
        );
        if (albums.isEmpty) {
          print('갤러리 앨범을 찾을 수 없음 (시도 ${attempt + 1})');
          // 마지막 시도에도 앨범 없으면 실패
          if (attempt == 2) return {'path': null, 'assetId': null}; 
          await Future.delayed(Duration(milliseconds: 500)); // 재시도 전 추가 대기
          continue; // 다음 시도
        }

        final recentAlbum = albums.first;
        final List<AssetEntity> videos = await recentAlbum.getAssetListRange(
          start: 0,
          end: 5, // 최근 5개 검색
        );

        for (final video in videos) {
          final file = await video.file;
          if (file != null) {
            // 파일 존재 여부 확인 후 stat 호출
            if (await file.exists()){
                final stat = await file.stat();
                // 파일 크기 비교
                if (stat.size == originalStat.size) {
                  print("저장된 비디오 찾음 (시도 ${attempt + 1}): ${file.path}");
                  return {'path': file.path, 'assetId': video.id};
                }
            } else {
                print("갤러리에서 찾은 파일(${file.path})이 존재하지 않음");
            }
          }
        }
        
        if (attempt < 2) { // 마지막 시도가 아니면 추가 대기
            print("저장된 비디오 재탐색 대기... (${attempt + 1})");
            await Future.delayed(Duration(milliseconds: 500)); 
        }
      }

      print("갤러리에서 저장된 비디오를 최종적으로 찾지 못함");
      return {'path': null, 'assetId': null};

    } catch (e) {
      print('갤러리에 비디오 저장 실패: $e');
      return {'path': null, 'assetId': null};
    }
  }

  @override
  Future<File?> getVideoFileById(String assetId) async {
    try {
      final asset = await AssetEntity.fromId(assetId);
      if (asset == null) {
        print('ID로 비디오를 찾을 수 없음: $assetId');
        return null;
      }
      
      return await asset.file;
    } catch (e) {
      print('ID로 비디오 가져오기 실패: $e');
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
    try {
      if (attemptsToDelete.isEmpty) {
        return true;
      }

      final List<String> videoIdsToDelete = [];
      final List<String> notFoundPaths = [];
      final Map<String, bool> processedVideos = {};

      // 먼저 assetId가 있는 경우 해당 ID로 직접 삭제
      for (final attempt in attemptsToDelete) {
        if (attempt.assetId != null && attempt.assetId!.isNotEmpty) {
          videoIdsToDelete.add(attempt.assetId!);
          processedVideos[attempt.videoPath] = true;
          print('갤러리 ID로 삭제 예정: ${attempt.assetId}');
        }
      }

      // assetId가 없는 경우 경로로 찾아서 삭제
      for (final attempt in attemptsToDelete) {
        if (processedVideos[attempt.videoPath] == true) {
          continue;
        }

        bool found = false;
        try {
          final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
            type: RequestType.video,
          );

          for (final album in albums) {
            final List<AssetEntity> assets = await album.getAssetListRange(
              start: 0,
              end: 50, // 최근 50개 비디오만 검색
            );

            for (final asset in assets) {
              final File? file = await asset.file;
              if (file == null) continue;

              if (file.path == attempt.videoPath) {
                videoIdsToDelete.add(asset.id);
                processedVideos[attempt.videoPath] = true;
                found = true;
                print('파일 경로로 갤러리 ID 찾음: ${asset.id}');
                break;
              }
            }
          }
        } catch (e) {
          continue;
        }

        if (!found) {
          notFoundPaths.add(attempt.videoPath);
        }
      }

      // 갤러리에서 비디오 삭제
      if (videoIdsToDelete.isNotEmpty) {
        print('갤러리에서 ${videoIdsToDelete.length}개의 비디오 삭제 시도');
        final result = await PhotoManager.editor.deleteWithIds(videoIdsToDelete);
        if (result == false) {
          print('갤러리에서 비디오 삭제 실패');
          return false;
        }
        print('갤러리에서 비디오 삭제 성공');
      }

      // 갤러리에서 찾지 못한 비디오는 파일 시스템에서 직접 삭제 시도
      if (notFoundPaths.isNotEmpty) {
        print('파일 시스템에서 ${notFoundPaths.length}개의 비디오 삭제 시도');
        for (final path in notFoundPaths) {
          try {
            final file = File(path);
            if (await file.exists()) {
              await file.delete();
              print('파일 시스템에서 비디오 삭제 성공: $path');
            } else {
              print('파일이 존재하지 않음: $path');
            }
          } catch (e) {
            print('파일 시스템에서 비디오 삭제 실패: $path, 오류: $e');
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
              print('썸네일 삭제 성공: ${attempt.thumbnailPath}');
            }
          } catch (e) {
            print('썸네일 삭제 실패: ${attempt.thumbnailPath}, 오류: $e');
          }
        }
      }

      return true;
    } catch (e) {
      print('비디오 삭제 중 오류 발생: $e');
      return false;
    }
  }
} 