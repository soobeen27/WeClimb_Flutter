import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_view_model.dart';
import 'package:weclimb_revive/presentation/providers/providers.dart';

/// 녹화 중 버튼들 (완등/재시도)
class RecordingButtons extends ConsumerWidget {
  final double captureButtonBottom;
  final double screenHeight;
  final double screenWidth;
  final double buttonSize;
  final VoidCallback onRecordingComplete;

  const RecordingButtons({
    Key? key,
    required this.captureButtonBottom,
    required this.screenHeight,
    required this.screenWidth,
    required this.buttonSize,
    required this.onRecordingComplete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(cameraViewModelProvider);
    
    return Positioned(
      bottom: captureButtonBottom,
      left: 0,
      right: 0,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 녹화종료 버튼 (중앙)
          Positioned(
            child: GestureDetector(
              onTap: () => viewModel.stopRecording(),
              child: Container(
                width: buttonSize,
                height: buttonSize,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.black,
                    width: screenWidth * 0.005,
                  ),
                ),
              ),
            ),
          ),

          // 완등 버튼 (오른쪽)
          Positioned(
            right: screenWidth * 0.1,
            child: GestureDetector(
              onTap: onRecordingComplete,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.06,
                  vertical: screenHeight * 0.01,
                ),
                decoration: BoxDecoration(
                  color: Color(0xFF4CD964), // 밝은 녹색
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Transform.translate(
                        offset: Offset(0, 1), // Y축으로 2px 아래
                        child: Text(
                          '완등',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white,
                        size: 16,
                      ),
                    ],
                  ),
                ),
            ),
          ),
        ],
      ),
    );
  }
} 