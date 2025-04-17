import 'dart:typed_data';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

abstract class GalleryRepository {
  /// 갤러리 권한 요청
  Future<bool> requestGalleryPermission();
  
  /// 비디오를 갤러리에 저장
  Future<Map<String, String?>> saveVideoToGallery(String videoPath);
  
  /// 비디오에서 썸네일 생성
  Future<String?> generateThumbnail(String videoPath);
  
  /// 비디오 썸네일 데이터 가져오기 (캐싱 포함)
  Future<Uint8List?> getVideoThumbnail(String videoPath, {int quality = 50});
  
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
  
  /// 운동 세션 시작 시간 설정 메서드 추가
  void setWorkoutSessionStartTime(DateTime startTime);
} 