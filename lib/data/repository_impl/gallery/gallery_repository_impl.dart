import 'dart:typed_data';
import 'dart:io';
import 'package:weclimb_revive/data/data_source/gallery/gallery_datasource.dart';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:weclimb_revive/domain/repository/gallery/gallery_repository.dart';

class GalleryRepositoryImpl implements GalleryRepository {
  final GalleryDataSource _galleryDataSource;

  GalleryRepositoryImpl(this._galleryDataSource);

  @override
  Future<bool> requestGalleryPermission() {
    return _galleryDataSource.requestGalleryPermission();
  }

  @override
  Future<Map<String, String?>> saveVideoToGallery(String videoPath) {
    return _galleryDataSource.saveVideoToGallery(videoPath);
  }

  @override
  Future<String?> generateThumbnail(String videoPath) {
    return _galleryDataSource.generateThumbnail(videoPath);
  }

  @override
  Future<Uint8List?> getVideoThumbnail(
    String videoPath, {
    int quality = 50,
  }) {
    return _galleryDataSource.getVideoThumbnail(videoPath, quality: quality);
  }

  @override
  Future<File?> getVideoFileById(String assetId) {
    return _galleryDataSource.getVideoFileById(assetId);
  }

  @override
  void clearCache() {
    _galleryDataSource.clearCache();
  }

  @override
  Future<void> cleanupTemporaryFiles() {
    return _galleryDataSource.cleanupTemporaryFiles();
  }

  @override
  Future<bool> deleteVideosFromGallery(List<Attempt> attemptsToDelete) {
    return _galleryDataSource.deleteVideosFromGallery(attemptsToDelete);
  }

  @override
  Future<Map<String, String?>?> getLatestVideoFromGallery() {
    return _galleryDataSource.getLatestVideoFromGallery();
  }

  @override
  void setWorkoutSessionStartTime(DateTime startTime) {
    // GalleryDataSourceImpl 타입인 경우에만 호출 시도
    try {
      // dynamic으로 캐스팅하여 런타임에 메서드 호출
      (_galleryDataSource as dynamic).setWorkoutSessionStartTime(startTime);
    } catch (e) {
      print('운동 세션 시작 시간 설정 실패 (DataSource): $e');
    }
  }
} 