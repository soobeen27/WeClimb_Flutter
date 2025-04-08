import 'dart:async';
import 'package:camera/camera.dart';
<<<<<<< HEAD
import 'package:flutter/material.dart';
=======
>>>>>>> dev
import 'package:weclimb_revive/data/data_source/camera/camera_datasource.dart';
import 'package:weclimb_revive/domain/repository/camera/camera_repository.dart';

class CameraRepositoryImpl implements CameraRepository {
  final CameraDataSource _cameraDataSource;

  CameraRepositoryImpl(this._cameraDataSource);

  @override
  Future<void> initialize() {
    return _cameraDataSource.initialize();
  }

  @override
  CameraController get controller => _cameraDataSource.controller;

  @override
  bool get isChangingAspectRatio => _cameraDataSource.isChangingAspectRatio;

  @override
  void dispose() {
    _cameraDataSource.dispose();
  }

  @override
  Future<void> setAspectRatio(double aspectRatio) {
    return _cameraDataSource.setAspectRatio(aspectRatio);
  }

  @override
  Future<void> pausePreview() {
    return _cameraDataSource.pausePreview();
  }

  @override
  Future<void> resumePreview() {
    return _cameraDataSource.resumePreview();
  }

  @override
  Future<String> getFilePath(String extension) {
    return _cameraDataSource.getFilePath(extension);
  }

  @override
  Future<String?> generateThumbnail(String videoPath) {
    return _cameraDataSource.generateThumbnail(videoPath);
  }

  @override
  Future<void> startRecording() {
    return _cameraDataSource.startRecording();
  }

  @override
  Future<RecordingResult> stopRecording() {
    return _cameraDataSource.stopRecording();
  }

  @override
  Future<List<CameraDescription>> getAvailableCameras() {
    return _cameraDataSource.getAvailableCameras();
  }

  @override
  Future<void> setFocusPoint(Offset point) {
    return _cameraDataSource.setFocusPoint(point);
  }

  @override
  Future<void> setFocusMode(FocusMode mode) {
    return _cameraDataSource.setFocusMode(mode);
  }
} 