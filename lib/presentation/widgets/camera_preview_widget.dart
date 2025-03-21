import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:weclimbRevive/presentation/viewmodels/camera_view_model.dart';
import 'package:weclimbRevive/main.dart'; // cameraViewModelProvider를 위해 추가

/// 카메라 미리보기 위젯
class CameraPreviewWidget extends ConsumerWidget {
  final double topPadding;
  final double bottomPadding;
  final double titleFontSize;
  final CameraViewModel? viewModel; // 하위 호환성을 위해 옵션으로 유지

  const CameraPreviewWidget({
    super.key,
    this.viewModel,
    required this.topPadding,
    required this.bottomPadding,
    required this.titleFontSize,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 전달된 viewModel이 없으면 Riverpod에서 가져옴
    final CameraViewModel model =
        viewModel ?? ref.watch(cameraViewModelProvider);

    // 카메라 컨트롤러가 초기화되지 않았으면 로딩 표시
    if (!model.cameraController.value.isInitialized) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: Colors.white),
            const SizedBox(height: 16),
            Text(
              '카메라 초기화 중...',
              style: TextStyle(
                color: Colors.white,
                fontSize: titleFontSize * 0.8,
              ),
            ),
          ],
        ),
      );
    }

    // 카메라 오류 발생 시 에러 위젯 표시
    if (model.cameraController.value.hasError) {
      return _buildErrorWidget(context, model);
    }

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
              aspectRatio: model.aspectRatioValue,
              child: CameraPreview(
                model.cameraController,
                // LayoutBuilder 제거하여 불필요한 리빌드 방지
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 카메라 오류 발생 시 표시할 위젯
  Widget _buildErrorWidget(
    BuildContext context,
    CameraViewModel model,
  ) {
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
                // 프로그레스 다이얼로그 표시
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder:
                      (context) => const AlertDialog(
                        backgroundColor: Colors.black87,
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              color: Colors.white,
                            ),
                            SizedBox(height: 16),
                            Text(
                              '카메라 초기화 중...',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                );

                // 초기화 시도 (타임아웃 설정)
                await model.initialize().timeout(
                  const Duration(seconds: 10),
                  onTimeout: () {
                    throw Exception('카메라 초기화 시간 초과');
                  },
                );

                // 다이얼로그 닫기
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              } catch (e) {
                // 다이얼로그 닫기
                if (context.mounted) {
                  Navigator.of(context).pop();
                }

                // 에러 메시지 표시
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('카메라 초기화 실패: $e'),
                      duration: const Duration(seconds: 5),
                    ),
                  );
                }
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
