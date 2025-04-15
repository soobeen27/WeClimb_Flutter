import 'package:flutter/material.dart';
import 'package:weclimb_revive/utils/format_utils.dart';

/// 녹화 타이머 표시 위젯
class RecordingTimer extends StatelessWidget {
  final double topBarHeight;
  final double screenHeight;
  final double screenWidth;
  final double timerFontSize;
  final int recordingSeconds;

  const RecordingTimer({
    Key? key,
    required this.topBarHeight, 
    required this.screenHeight,
    required this.screenWidth,
    required this.timerFontSize,
    required this.recordingSeconds,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: topBarHeight + (screenHeight * 0.02),
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          width: screenWidth * 0.15,
          height: screenHeight * 0.03,
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(screenWidth * 0.01),
          ),
          alignment: Alignment.center,
          child: Text(
            FormatUtils.formatDuration(recordingSeconds),
            style: TextStyle(
              color: Colors.white,
              fontSize: timerFontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
} 