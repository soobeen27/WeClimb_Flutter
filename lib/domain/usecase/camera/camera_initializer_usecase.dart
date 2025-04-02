import 'dart:async';
import 'package:camera/camera.dart';
import 'package:weclimb_revive/domain/repository/camera/camera_initializer_repository.dart';

abstract class CameraInitializerUsecase {
  /// 사용 가능한 카메라 목록 가져오기
  Future<List<CameraDescription>?> initializeCameras();
}

class CameraInitializerUsecaseImpl implements CameraInitializerUsecase {
  final CameraInitializerRepository _cameraInitializerRepository;

  CameraInitializerUsecaseImpl(this._cameraInitializerRepository);

  @override
  Future<List<CameraDescription>?> initializeCameras() {
    return _cameraInitializerRepository.initializeCameras();
  }
} 