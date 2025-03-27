import 'dart:async';
import 'package:camera/camera.dart';

abstract class CameraInitializerDataSource {
  /// 사용 가능한 카메라 목록 가져오기
  Future<List<CameraDescription>?> initializeCameras();
} 