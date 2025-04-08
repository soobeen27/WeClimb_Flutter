import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_view_model.dart';
import 'package:weclimb_revive/presentation/providers/providers.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/widgets/filter_buttons.dart';
import 'package:weclimb_revive/core/constants/app_constants.dart';
import 'package:weclimb_revive/core/constants/color_constants.dart';

/// 필터 버튼들 위젯
class FilterButtonStack extends ConsumerWidget {
  final double captureButtonBottom;
  final double screenWidth;
  final double filterButtonWidth;
  final double smallFontSize;
  final VoidCallback onDifficultyPressed;
  final VoidCallback onHoldColorPressed;
  final VoidCallback onNewProblemPressed;

  const FilterButtonStack({
    Key? key,
    required this.captureButtonBottom,
    required this.screenWidth,
    required this.filterButtonWidth,
    required this.smallFontSize,
    required this.onDifficultyPressed,
    required this.onHoldColorPressed,
    required this.onNewProblemPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(cameraViewModelProvider);
    
    // 현재 문제의 시도가 있는지 확인
    final bool hasAttempts = !viewModel.shouldCreateNewProblem && 
        viewModel.currentProblem != null && 
        viewModel.currentProblem!.attempts.isNotEmpty;

    final screenHeight = MediaQuery.of(context).size.height;

    return Stack(
      children: [
        if (!hasAttempts)
          Positioned(
            bottom: captureButtonBottom + (screenHeight * 0.2),
            right: screenWidth * 0.04,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // 난이도 버튼
                FilterButton(
                  text: viewModel.currentDifficulty == AppConstants.defaultDifficulty ? '난이도' : '',
                  onTap: onDifficultyPressed,
                  width: filterButtonWidth,
                  fontSize: smallFontSize,
                  colorChipAsset: viewModel.currentDifficulty == AppConstants.defaultDifficulty 
                    ? null 
                    : ColorConstants.getDifficultyChipAsset(viewModel.currentDifficulty),
                ),

                // 홀드 버튼
                FilterButton(
                  text: viewModel.currentHoldColor == AppConstants.defaultHoldColor ? '홀드' : '',
                  onTap: onHoldColorPressed,
                  width: filterButtonWidth,
                  fontSize: smallFontSize,
                  colorChipAsset: viewModel.currentHoldColor == AppConstants.defaultHoldColor 
                    ? null 
                    : ColorConstants.getHoldChipAsset(viewModel.currentHoldColor),
                ),
              ],
            ),
          ),
        if (!viewModel.shouldCreateNewProblem && hasAttempts)
          Positioned(
            bottom: captureButtonBottom + (screenHeight * 0.01),
            right: screenWidth * 0.04,
            child: GestureDetector(
              onTap: onNewProblemPressed,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Color(0xFF8726E3),
                    width: 1,
                  ),
                ),
                child: Text(
                  '다른문제풀기',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
} 