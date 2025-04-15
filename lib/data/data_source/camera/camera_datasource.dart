import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

abstract class CameraDataSource {
  /// 카메라 초기화
  Future<void> initialize();
  
  /// 현재 카메라 컨트롤러 반환
  CameraController get controller;
  
  /// 비율 변경 중인지 확인
  bool get isChangingAspectRatio;
  
  /// 자원 해제
  void dispose();
  
  /// 카메라 비율 설정
  Future<void> setAspectRatio(double aspectRatio);
  
  /// 카메라 미리보기 일시정지
  Future<void> pausePreview();
  
  /// 카메라 미리보기 재개
  Future<void> resumePreview();
  
  /// 임시 파일 경로 생성
  Future<String> getFilePath(String extension);
  
  /// 비디오 썸네일 생성
  Future<String?> generateThumbnail(String videoPath);
  
  /// 녹화 시작
  Future<void> startRecording();
  
  /// 녹화 중지
  Future<RecordingResult> stopRecording();
  
  /// 사용 가능한 카메라 목록 반환
  Future<List<CameraDescription>> getAvailableCameras();
  
  /// 포커스 지점 설정
  Future<void> setFocusPoint(Offset point);
  
  /// 오토포커스 모드 설정
  Future<void> setFocusMode(FocusMode mode);
}

/// 녹화 결과 데이터 클래스
class RecordingResult {
  final String videoPath;
  final String thumbnailPath;
  
  RecordingResult({
    required this.videoPath,
    required this.thumbnailPath,
  });
} 