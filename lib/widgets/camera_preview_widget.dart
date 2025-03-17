import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera_practice/main.dart';

/// 카메라 미리보기 위젯
class CameraPreviewWidget extends ConsumerWidget {
  final CameraController controller;
  final Future<void>? initializeControllerFuture;

  const CameraPreviewWidget({
    super.key,
    required this.controller,
    required this.initializeControllerFuture,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<void>(
      future: initializeControllerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black,
            child: Center(
              child: AspectRatio(
                aspectRatio: 9 / 16, // 16:9 비율 고정
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CameraPreview(
                    controller,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // 에러 발생 시 재설정 버튼
                        if (controller.value.hasError) {
                          return _buildErrorWidget(context, ref);
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }

  /// 카메라 오류 발생 시 표시할 위젯
  Widget _buildErrorWidget(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            color: Colors.white,
            size: 48,
          ),
          const SizedBox(height: 16),
          const Text(
            '카메라 오류가 발생했습니다.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              try {
                final viewModel = ref.read(
                  cameraViewModelProvider.notifier,
                );
                await viewModel.initialize();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('카메라를 초기화할 수 없습니다. 앱을 재시작해보세요.'),
                    duration: Duration(seconds: 5),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
            ),
            child: const Text('카메라 재설정'),
          ),
        ],
      ),
    );
  }
}
