import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_view_model.dart';
import 'package:weclimb_revive/presentation/providers/providers.dart';

/// 카메라 페이지 상단 네비게이션 바
class CameraTopBar extends ConsumerWidget {
  final double topBarHeight;
  final double screenHeight;
  final VoidCallback onExitPressed;
  final VoidCallback onNewProblemPressed;
  final VoidCallback onAspectRatioPressed;

  const CameraTopBar({
    Key? key,
    required this.topBarHeight,
    required this.screenHeight,
    required this.onExitPressed,
    required this.onNewProblemPressed,
    required this.onAspectRatioPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(cameraViewModelProvider);
    final bool hasAttempts = !viewModel.shouldCreateNewProblem && 
        viewModel.currentProblem != null && 
        viewModel.currentProblem!.attempts.isNotEmpty;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: topBarHeight + MediaQuery.of(context).padding.top,
      child: Container(
        color: Colors.transparent,
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top,
        ),
        alignment: Alignment.center,
        child: Stack(
          children: [
            // X 버튼 또는 뒤로가기 버튼 (좌측 상단)
            if (!viewModel.isRecording)  // 녹화 중이 아닐 때만 표시
              Positioned(
                left: 16,
                top: screenHeight * 0.025,
                child: IconButton(
                  icon: !hasAttempts 
                    ? const Icon(Icons.close, color: Colors.white)
                    : const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    if (hasAttempts) {
                      onNewProblemPressed();
                    } else {
                      onExitPressed();
                    }
                  },
                ),
              ),

            // 카메라 비율 변경 버튼 (상단 중앙)
            if (!viewModel.isRecording) // 녹화 중이 아닐 때만 표시
              Positioned(
                top: screenHeight * 0.025,
                left: 0,
                right: 0,
                child: Center(
                  child: InkWell(
                    onTap: onAspectRatioPressed,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.aspect_ratio,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            viewModel.currentAspectRatio,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
} 