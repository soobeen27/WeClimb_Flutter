import 'dart:async';
import 'package:camera/camera.dart';
import 'package:weclimb_revive/data/data_source/camera/camera_initializer_datasource.dart';

class CameraInitializerDataSourceImpl implements CameraInitializerDataSource {
  @override
  Future<List<CameraDescription>?> initializeCameras() async {
    try {
      return await availableCameras();
    } catch (e) {
      return null;
    }
  }
} 