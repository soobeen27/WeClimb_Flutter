import 'dart:async';
import 'package:camera/camera.dart';
import 'package:weclimbRevive/data/data_source/camera/camera_initializer_datasource.dart';
import 'package:weclimbRevive/domain/repository/camera/camera_initializer_repository.dart';

class CameraInitializerRepositoryImpl implements CameraInitializerRepository {
  final CameraInitializerDataSource _cameraInitializerDataSource;

  CameraInitializerRepositoryImpl(this._cameraInitializerDataSource);

  @override
  Future<List<CameraDescription>?> initializeCameras() {
    return _cameraInitializerDataSource.initializeCameras();
  }
} 