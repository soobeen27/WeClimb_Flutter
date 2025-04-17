import 'dart:io';
import 'dart:typed_data';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:weclimb_revive/domain/repository/gallery/gallery_repository.dart';

abstract class GalleryUsecase {
  /// 갤러리 권한 요청
  Future<bool> requestGalleryPermission();
  
  /// 비디오를 갤러리에 저장
  Future<Map<String, String?>> saveVideoToGallery(String videoPath);
  
  /// 비디오에서 썸네일 생성
  Future<String?> generateThumbnail(String videoPath);
  
  /// 비디오 썸네일 데이터 가져오기 (캐싱 포함)
  Future<Uint8List?> getVideoThumbnail(String videoPath, {int quality});
  
  /// ID로 비디오 파일 가져오기
  Future<File?> getVideoFileById(String assetId);
  
  /// 캐시 정리
  void clearCache();
  
  /// 임시 파일 정리
  Future<void> cleanupTemporaryFiles();
  
  /// 갤러리에서 비디오 삭제
  Future<bool> deleteVideosFromGallery(List<Attempt> attemptsToDelete);
  
  /// 갤러리에서 최신 비디오 파일 가져오기
  Future<Map<String, String?>?> getLatestVideoFromGallery();
  
  /// 운동 세션 시작 시간 설정
  void setWorkoutSessionStartTime(DateTime startTime);
}

class GalleryUsecaseImpl implements GalleryUsecase {
  final GalleryRepository _galleryRepository;

  GalleryUsecaseImpl(this._galleryRepository);

  @override
  Future<bool> requestGalleryPermission() {
    return _galleryRepository.requestGalleryPermission();
  }

  @override
  Future<Map<String, String?>> saveVideoToGallery(String videoPath) {
    return _galleryRepository.saveVideoToGallery(videoPath);
  }

  @override
  Future<String?> generateThumbnail(String videoPath) {
    return _galleryRepository.generateThumbnail(videoPath);
  }

  @override
  Future<Uint8List?> getVideoThumbnail(
    String videoPath, {
    int quality = 50,
  }) {
    return _galleryRepository.getVideoThumbnail(videoPath, quality: quality);
  }
  
  @override
  Future<File?> getVideoFileById(String assetId) {
    return _galleryRepository.getVideoFileById(assetId);
  }

  @override
  void clearCache() {
    _galleryRepository.clearCache();
  }

  @override
  Future<void> cleanupTemporaryFiles() {
    return _galleryRepository.cleanupTemporaryFiles();
  }

  @override
  Future<bool> deleteVideosFromGallery(List<Attempt> attemptsToDelete) {
    return _galleryRepository.deleteVideosFromGallery(attemptsToDelete);
  }
  
  @override
  Future<Map<String, String?>?> getLatestVideoFromGallery() {
    return _galleryRepository.getLatestVideoFromGallery();
  }
  
  @override
  void setWorkoutSessionStartTime(DateTime startTime) {
    try {
      _galleryRepository.setWorkoutSessionStartTime(startTime);
    } catch (e) {
      print('운동 세션 시작 시간 설정 실패 (Repository): $e');
    }
  }
} 