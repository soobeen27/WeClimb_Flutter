import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_view_model.dart';
import 'package:weclimb_revive/presentation/providers/providers.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

/// 갤러리 버튼 위젯
class GalleryButton extends ConsumerWidget {
  final double captureButtonBottom;
  final double screenHeight;
  final double screenWidth;
  final double galleryButtonSize;
  final VoidCallback onGalleryPressed;
  final Function(BoulderProblem) onProblemSelected;

  const GalleryButton({
    Key? key,
    required this.captureButtonBottom,
    required this.screenHeight,
    required this.screenWidth,
    required this.galleryButtonSize,
    required this.onGalleryPressed,
    required this.onProblemSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(cameraViewModelProvider);
    
    // 현재 진행 중인 문제에 시도가 있는지 확인 (원래 로직 복원)
    final bool hasAttempts = !viewModel.shouldCreateNewProblem && 
        viewModel.currentProblem != null && 
        viewModel.currentProblem!.attempts.isNotEmpty;

    return Positioned(
      bottom: captureButtonBottom + (screenHeight * 0.01),
      left: screenWidth * 0.05,
      child: GestureDetector(
        onTap: () {
          // 탭 동작은 현재 진행 중인 문제가 있는지 여부로 결정
          if (hasAttempts) {
            onProblemSelected(viewModel.currentProblem!);
          } else {
            onGalleryPressed();
          }
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // 기본 갤러리 버튼 (원래 썸네일 표시 로직 복원)
            Container(
              width: galleryButtonSize,
              height: galleryButtonSize,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
                // viewModel 상태를 직접 확인하여 이미지 로드
                image: hasAttempts && viewModel.currentProblem != null ? DecorationImage(
                  // 가장 최신 시도(first)의 썸네일 사용으로 수정
                  image: viewModel.currentProblem!.attempts.first.thumbnailPath != null
                    ? FileImage(File(viewModel.currentProblem!.attempts.first.thumbnailPath!))
                    : FileImage(File(viewModel.currentProblem!.attempts.first.videoPath)), // 썸네일 없으면 비디오 경로?
                  fit: BoxFit.cover,
                ) : null,
              ),
              // 썸네일이 없을 때 (hasAttempts가 false일 때) 갤러리 아이콘 표시
              child: hasAttempts ? null : Icon(
                Icons.photo_library,
                size: galleryButtonSize * 0.6,
              ),
            ),
            // 시도 횟수를 문제 시도 중일 때만 표시
            if (hasAttempts)
              Positioned(
                top: -10,
                right: -8,
                child: Container(
                  width: galleryButtonSize * 0.55,
                  height: galleryButtonSize * 0.55,
                  decoration: BoxDecoration(
                    color: Color(0xFF8726E3),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 3.0,
                        spreadRadius: 1.0,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${viewModel.currentProblem!.attempts.length}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: galleryButtonSize * 0.28,
                        fontWeight: FontWeight.bold,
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