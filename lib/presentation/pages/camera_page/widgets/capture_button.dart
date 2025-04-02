import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_view_model.dart';
import 'package:weclimb_revive/presentation/providers/providers.dart';

/// 촬영 버튼 위젯
class CaptureButton extends ConsumerWidget {
  final double captureButtonBottom;
  final double captureButtonSize;
  final double screenWidth;
  final VoidCallback onSettingsRequired;

  const CaptureButton({
    Key? key,
    required this.captureButtonBottom,
    required this.captureButtonSize,
    required this.screenWidth,
    required this.onSettingsRequired,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(cameraViewModelProvider);
    
    return Positioned(
      bottom: captureButtonBottom,
      left: (screenWidth - captureButtonSize) / 2,
      child: GestureDetector(
        onTap: () {
          if (viewModel.isRecording) {
            viewModel.stopRecording();
          } else {
            // 기본값 체크
            if (viewModel.isUsingDefaultSettings) {
              onSettingsRequired();
            } else {
              viewModel.startRecording();
            }
          }
        },
        child: Container(
          width: captureButtonSize,
          height: captureButtonSize,
          decoration: BoxDecoration(
            color: viewModel.isRecording ? Colors.red : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.black,
              width: screenWidth * 0.01,
            ),
          ),
        ),
      ),
    );
  }
} 