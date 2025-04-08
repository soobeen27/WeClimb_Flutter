import 'dart:async';
import 'package:camera/camera.dart';
<<<<<<< HEAD
import 'package:flutter/material.dart';
=======
>>>>>>> dev
import 'package:weclimb_revive/data/data_source/camera/camera_datasource.dart';
import 'package:weclimb_revive/domain/repository/camera/camera_repository.dart';

abstract class CameraUsecase {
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

class CameraUsecaseImpl implements CameraUsecase {
  final CameraRepository _cameraRepository;

  CameraUsecaseImpl(this._cameraRepository);

  @override
  Future<void> initialize() {
    return _cameraRepository.initialize();
  }

  @override
  CameraController get controller => _cameraRepository.controller;

  @override
  bool get isChangingAspectRatio => _cameraRepository.isChangingAspectRatio;

  @override
  void dispose() {
    _cameraRepository.dispose();
  }

  @override
  Future<void> setAspectRatio(double aspectRatio) {
    return _cameraRepository.setAspectRatio(aspectRatio);
  }

  @override
  Future<void> pausePreview() {
    return _cameraRepository.pausePreview();
  }

  @override
  Future<void> resumePreview() {
    return _cameraRepository.resumePreview();
  }

  @override
  Future<String> getFilePath(String extension) {
    return _cameraRepository.getFilePath(extension);
  }

  @override
  Future<String?> generateThumbnail(String videoPath) {
    return _cameraRepository.generateThumbnail(videoPath);
  }

  @override
  Future<void> startRecording() {
    return _cameraRepository.startRecording();
  }

  @override
  Future<RecordingResult> stopRecording() {
    return _cameraRepository.stopRecording();
  }

  @override
  Future<List<CameraDescription>> getAvailableCameras() {
    return _cameraRepository.getAvailableCameras();
  }
  
  @override
  Future<void> setFocusPoint(Offset point) {
    return _cameraRepository.setFocusPoint(point);
  }

  @override
  Future<void> setFocusMode(FocusMode mode) {
    return _cameraRepository.setFocusMode(mode);
  }
} 