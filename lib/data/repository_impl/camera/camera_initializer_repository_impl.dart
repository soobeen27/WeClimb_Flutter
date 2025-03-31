import 'dart:async';
import 'package:camera/camera.dart';
import 'package:weclimb_revive/data/data_source/camera/camera_initializer_datasource.dart';
import 'package:weclimb_revive/domain/repository/camera/camera_initializer_repository.dart';

class CameraInitializerRepositoryImpl implements CameraInitializerRepository {
  final CameraInitializerDataSource _cameraInitializerDataSource;

  CameraInitializerRepositoryImpl(this._cameraInitializerDataSource);

  @override
  Future<List<CameraDescription>?> initializeCameras() {
    return _cameraInitializerDataSource.initializeCameras();
  }
} 