import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:camera_practice/viewmodels/camera_view_model.dart';

/// 카메라 미리보기 위젯
class CameraPreviewWidget extends StatelessWidget {
  final CameraViewModel viewModel;
  final double topPadding;
  final double bottomPadding;
  final double titleFontSize;

  const CameraPreviewWidget({
    super.key,
    required this.viewModel,
    required this.topPadding,
    required this.bottomPadding,
    required this.titleFontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      top: topPadding,
      bottom: bottomPadding,
      child: Center(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AspectRatio(
              aspectRatio: viewModel.aspectRatioValue,
              child: CameraPreview(
                viewModel.cameraController,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // 에러 발생 시 재설정 버튼
                    if (viewModel.cameraController.value.hasError) {
                      return _buildErrorWidget(context);
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 카메라 오류 발생 시 표시할 위젯
  Widget _buildErrorWidget(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.white, size: 48),
          const SizedBox(height: 16),
          Text(
            '카메라 오류가 발생했습니다.',
            style: TextStyle(
              color: Colors.white,
              fontSize: titleFontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              try {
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
