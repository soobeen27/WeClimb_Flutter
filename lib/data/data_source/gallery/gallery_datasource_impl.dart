import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:weclimb_revive/data/data_source/gallery/gallery_datasource.dart';
import 'package:weclimb_revive/presentation/providers/video_preview_provider.dart';

class GalleryDataSourceImpl implements GalleryDataSource {
  // 썸네일 캐시 - 메모리 최적화 (LRU 캐시 구현)
  final Map<String, Uint8List> _thumbnailCache = {};
  final int _maxCacheSize = 50; // 최대 50개 썸네일로 제한 (10→50)
  final List<String> _cacheOrder = []; // LRU 구현을 위한 접근 순서 추적
  // 메모리 제한 (20MB로 제한)
  final int _maxMemoryCacheSize = 20 * 1024 * 1024; // 20MB
  
  // 운동 세션 시작 시간 트래킹
  DateTime? _workoutSessionStartTime;
  
  // 운동 시작 시간 설정 (외부에서 호출)
  void setWorkoutSessionStartTime(DateTime startTime) {
    _workoutSessionStartTime = startTime;
    print('운동 세션 시작 시간 설정: $_workoutSessionStartTime');
  }
  
  // 현재 운동 세션에 속한 비디오인지 확인
  bool _isFromCurrentWorkoutSession(String videoPath) {
    if (_workoutSessionStartTime == null) return false;
    
    try {
      // 비디오 경로에서 타임스탬프 추출
      final fileName = path.basename(videoPath);
      final parts = fileName.split('_');
      if (parts.length > 1) {
        final timestampStr = parts[1]; // 예: video_1626789012345.mp4에서 1626789012345 추출
        final timestamp = int.tryParse(timestampStr);
        if (timestamp != null) {
          final videoTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
          return videoTime.isAfter(_workoutSessionStartTime!);
        }
      }
    } catch (e) {
      print('비디오 타임스탬프 추출 실패: $e');
    }
    
    return false;
  }
  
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
    // 이미 캐시에 있는 경우 제거 후 추가 (업데이트)
    if (_thumbnailCache.containsKey(key)) {
      _cacheOrder.remove(key);
      _thumbnailCache.remove(key);
    }
    
    // 새 항목 추가 전 캐시 크기 확인
    final currentSize = _estimateCacheSize();
    if (currentSize + value.length > _maxMemoryCacheSize) {
      // 메모리 한도 초과 시 캐시 축소
      _shrinkCache((_maxMemoryCacheSize * 0.7).toInt());
    }
    
    // 캐시 크기 제한 확인
    if (_thumbnailCache.length >= _maxCacheSize) {
      // 가장 오래된 항목 제거 (현재 운동 세션 항목 보호)
      _removeOldestNonProtectedItem();
    }
    
    // 새 항목 추가
    _thumbnailCache[key] = value;
    _cacheOrder.add(key);
  }
  
  // 가장 오래된 보호되지 않은 항목 제거
  void _removeOldestNonProtectedItem() {
    int index = 0;
    while (index < _cacheOrder.length) {
      final candidateKey = _cacheOrder[index];
      
      // 현재 운동 세션의 비디오라면 보호
      if (!_isFromCurrentWorkoutSession(candidateKey)) {
        _cacheOrder.removeAt(index);
        _thumbnailCache.remove(candidateKey);
        return;
      }
      
      // 현재 세션 비디오라면 다음 항목으로
      index++;
    }
    
    // 모든 항목이 보호된 경우 가장 오래된 항목 제거
    if (_cacheOrder.isNotEmpty) {
      final oldestKey = _cacheOrder.removeAt(0);
      _thumbnailCache.remove(oldestKey);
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
      // 보호되지 않은 가장 오래된 항목부터 제거
      bool removed = false;
      for (int i = 0; i < _cacheOrder.length; i++) {
        final key = _cacheOrder[i];
        if (!_isFromCurrentWorkoutSession(key)) {
          _cacheOrder.removeAt(i);
          _thumbnailCache.remove(key);
          removed = true;
          break;
        }
      }
      
      // 모든 항목이 보호되는 경우 가장 오래된 항목 제거
      if (!removed && _cacheOrder.isNotEmpty) {
        final oldestKey = _cacheOrder.removeAt(0);
        _thumbnailCache.remove(oldestKey);
      }
      
      // 더 이상 제거할 항목이 없으면 종료
      if (_cacheOrder.isEmpty) break;
    }
    
    // 축소 후 캐시 상태 로깅
    final remainingItems = _cacheOrder.length;
    final remainingSize = _estimateCacheSize();
    print('썸네일 캐시 축소 후: $remainingItems개 항목, ${remainingSize ~/ 1024}KB');
    
    // 보호된 항목 수 로깅
    int protectedItems = 0;
    for (final key in _cacheOrder) {
      if (_isFromCurrentWorkoutSession(key)) {
        protectedItems++;
      }
    }
    print('보호된 썸네일 항목 수: $protectedItems');
  }

  @override
  void clearCache() {
    final cacheSize = _estimateCacheSize();
    final itemCount = _thumbnailCache.length;
    _thumbnailCache.clear();
    _cacheOrder.clear();
    print('썸네일 캐시 정리 완료: $itemCount개 항목, ${cacheSize ~/ 1024}KB');
  }

  @override
  Future<void> cleanupTemporaryFiles() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final files = await tempDir.list(recursive: true).toList();
      
      // 5분 이상 지난 임시 파일만 정리 (15분 → 5분으로 단축)
      final now = DateTime.now();
      final cutoffTime = now.subtract(const Duration(minutes: 5));
      
      int deletedCount = 0;
      int skippedCount = 0;
      int totalSize = 0;
      
      // 일반 패턴 목록 - 확장자 기반
      final List<String> extensionPatterns = [
        '.mp4', '.mov', '.avi', '.3gp', // 비디오 확장자
        '.jpg', '.jpeg', '.png', '.gif', '.webp', // 이미지 확장자
        '.tmp', '.temp', // 임시 파일 확장자
      ];
      
      // 특수 패턴 목록 - 파일명 기반
      final List<String> namePatterns = [
        'thumb', 'thumbnail', 'thumbnails_', 
        'crop', 'cropped', 'trim', 
        'temp', 'temporary', 'temp_', 
        'video_', 'cam_', 'camera_',
        'record', 'recording_'
      ];

      for (final entity in files) {
        if (entity is File) {
          try {
            final stat = await entity.stat();
            final fileModTime = stat.modified;
            final fileSize = await entity.length();
            final path = entity.path.toLowerCase(); // 소문자 변환하여 비교
            
            // 확장자 또는 이름 패턴 확인
            bool matchesPattern = extensionPatterns.any((ext) => path.endsWith(ext));
            if (!matchesPattern) {
              matchesPattern = namePatterns.any((pattern) => path.contains(pattern));
            }
            
            // 패턴 일치 및 수정 시간이 cutoff 이전인 경우 삭제
            if (matchesPattern && fileModTime.isBefore(cutoffTime)) {
              // 미리보기 중인 파일인지 확인
              final isProtected = VideoPreviewNotifier.isFileProtected(entity.path);
              
              if (isProtected) {
                print('파일이 미리보기 중이므로 삭제하지 않음: ${entity.path}');
                skippedCount++;
                continue;
              }
              
              try {
                await entity.delete();
                deletedCount++;
                totalSize += fileSize;
              } catch (e) {
                print('파일 삭제 실패: ${entity.path}, $e');
              }
            }
          } catch (e) {
            // 개별 파일 처리 오류는 무시하고 계속 진행
            print('파일 정리 중 오류 (무시됨): ${entity.path}, $e');
          }
        } else if (entity is Directory) {
          // 빈 디렉토리 확인 (특히 썸네일 등을 저장하는 임시 디렉토리)
          if (path.basename(entity.path).contains('thumbnails_') || 
              path.basename(entity.path).contains('temp_')) {
            try {
              final dirContents = await entity.list().toList();
              if (dirContents.isEmpty) {
                await entity.delete();
                print('빈 임시 디렉토리 삭제: ${entity.path}');
              }
            } catch (e) {
              print('디렉토리 정리 중 오류: ${entity.path}, $e');
            }
          }
        }
      }
      
      // 정리 결과 로깅
      print('임시 파일 정리 완료: $deletedCount개 파일 (${totalSize ~/ 1024}KB) 삭제됨, $skippedCount개 파일 보호됨');
      
      // 메모리 캐시 정리
      _clearLRUCacheIfNeeded(true);
      
    } catch (e) {
      print('임시 파일 정리 실패: $e');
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

  @override
  Future<Map<String, String?>?> getLatestVideoFromGallery() async {
    try {
      final hasPermission = await requestGalleryPermission();
      if (!hasPermission) {
        print('갤러리 권한 없음');
        return null;
      }
      
      // 갤러리 앨범 가져오기
      final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
        type: RequestType.video,
        hasAll: true,
        onlyAll: true,
      );
      
      if (albums.isEmpty) {
        print('갤러리 앨범을 찾을 수 없음');
        return null;
      }
      
      // 첫 번째 앨범에서 최근 비디오 가져오기 (가장 최근 순)
      final recentAlbum = albums.first;
      final List<AssetEntity> videos = await recentAlbum.getAssetListRange(
        start: 0,
        end: 5, // 최근 5개 비디오를 검색하여 유효성 확인 (iOS에서는 첫 번째가 바로 안 보일 수 있음)
      );
      
      if (videos.isEmpty) {
        print('최근 비디오를 찾을 수 없음');
        return null;
      }
      
      // 최대 5개까지 검색한 비디오 중 가장 첫번째로 유효한 비디오 사용
      for (final video in videos) {
        try {
          final file = await video.file;
          if (file != null && await file.exists()) {
            final fileSize = await file.length();
            
            // 파일 크기가 너무 작으면 스킵 (손상된 파일일 수 있음)
            if (fileSize < 1024) { // 1KB 미만은 스킵
              print('파일 크기가 너무 작음 (${fileSize}B), 스킵: ${file.path}');
              continue;
            }
            
            print('갤러리에서 최신 비디오 가져옴: ${file.path}, 아이디: ${video.id}, 크기: ${fileSize ~/ 1024}KB');
            return {
              'path': file.path,
              'assetId': video.id,
            };
          }
        } catch (e) {
          print('비디오 파일 확인 중 오류, 다음 파일 시도: $e');
          continue;
        }
      }
      
      print('유효한 최신 비디오를 찾을 수 없음');
      return null;
      
    } catch (e) {
      print('갤러리에서 최신 비디오 가져오기 실패: $e');
      return null;
    }
  }
} 