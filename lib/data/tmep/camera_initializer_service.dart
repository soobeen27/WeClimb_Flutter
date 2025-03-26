import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:camera/camera.dart';
import 'package:weclimbRevive/presentation/providers/providers.dart';

class CameraInitializerService {
  static Future<List<CameraDescription>?> initializeCameras() async {
    try {
      return await availableCameras();
    } catch (e) {
      return null;
    }
  }

  static Future<void> initializeCameraWithRetry(
    WidgetRef ref, {
    int maxRetries = 3,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    int retryCount = 0;
    String? error;

    while (retryCount < maxRetries) {
      try {
        if (retryCount > 0) {
          await Future.delayed(const Duration(seconds: 2));
        }

        final viewModel = ref.read(cameraViewModelProvider);
        await viewModel.initialize().timeout(timeout, onTimeout: () {
          throw TimeoutException('카메라 초기화 시간이 너무 오래 걸립니다.');
        });

        return;
      } catch (e) {
        retryCount++;
        error = e.toString();
      }
    }

    throw Exception(error ?? '카메라 초기화에 여러 번 실패했습니다.');
  }
} 