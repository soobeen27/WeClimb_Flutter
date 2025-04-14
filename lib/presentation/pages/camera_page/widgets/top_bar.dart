import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_view_model.dart';
import 'package:weclimb_revive/presentation/providers/providers.dart';
import 'package:weclimb_revive/core/constants/app_constants.dart';

/// 카메라 페이지 상단 네비게이션 바
class CameraTopBar extends ConsumerStatefulWidget {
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
  ConsumerState<CameraTopBar> createState() => _CameraTopBarState();
}

class _CameraTopBarState extends ConsumerState<CameraTopBar> {
  // 비율 선택 메뉴 표시 여부
  bool _showRatioOptions = false;

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(cameraViewModelProvider);
    final bool hasAttempts = !viewModel.shouldCreateNewProblem && 
        viewModel.currentProblem != null && 
        viewModel.currentProblem!.attempts.isNotEmpty;

    // 비율 옵션이 표시될 때 더 많은 공간 확보
    final double barHeight = widget.topBarHeight;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: barHeight + MediaQuery.of(context).padding.top,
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
                top: widget.screenHeight * 0.025,
                child: IconButton(
                  icon: !hasAttempts 
                    ? const Icon(Icons.close, color: Colors.white)
                    : const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    if (hasAttempts) {
                      widget.onNewProblemPressed();
                    } else {
                      widget.onExitPressed();
                    }
                  },
                ),
              ),

            // 카메라 비율 변경 버튼 (상단 중앙)
            if (!viewModel.isRecording) // 녹화 중이 아닐 때만 표시
              Positioned(
                top: widget.screenHeight * 0.025,
                left: 0,
                right: 0,
                child: Center(
                  child: !_showRatioOptions 
                  // 일반 상태 - 비율 선택 버튼 표시
                  ? InkWell(
                      onTap: () {
                        setState(() {
                          _showRatioOptions = true;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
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
                    )
                  // 비율 선택 모드 - 옵션 표시
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: AppConstants.aspectRatios.map((ratio) {
                        final isSelected = viewModel.currentAspectRatio == ratio;
                        return InkWell(
                          onTap: () async {
                            try {
                              await viewModel.setAspectRatio(ratio);
                              setState(() {
                                _showRatioOptions = false; // 선택 후 메뉴 닫기
                              });
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('비율 변경 중 오류가 발생했습니다: $e'),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              ratio,
                              style: TextStyle(
                                color: isSelected ? Colors.yellow : Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                ),
              ),
          ],
        ),
      ),
    );
  }
} 