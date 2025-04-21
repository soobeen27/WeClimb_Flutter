import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_view_model.dart';
import 'package:weclimb_revive/presentation/providers/providers.dart';

/// 과거 기록 버튼 위젯
class HistoryButton extends ConsumerWidget {
  final double captureButtonBottom;
  final double screenHeight;
  final double screenWidth;
  final double buttonSize;
  final VoidCallback onHistoryPressed;

  const HistoryButton({
    Key? key,
    required this.captureButtonBottom,
    required this.screenHeight,
    required this.screenWidth,
    required this.buttonSize,
    required this.onHistoryPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(cameraViewModelProvider);
    
    return Positioned(
      bottom: captureButtonBottom + (screenHeight * 0.01),
      right: screenWidth * 0.05, // 오른쪽에 위치
      child: GestureDetector(
        onTap: onHistoryPressed,
        child: Container(
          width: buttonSize,
          height: buttonSize,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(screenWidth * 0.02),
          ),
          child: Center(
            child: SvgPicture.asset(
              'assets/icons/Archive.svg',
              width: buttonSize * 0.6,
              height: buttonSize * 0.6,
              colorFilter: ColorFilter.mode(
                Colors.black,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }
} 