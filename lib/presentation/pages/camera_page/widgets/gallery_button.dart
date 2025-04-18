import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_view_model.dart';
import 'package:weclimb_revive/presentation/providers/providers.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
    
    final bool hasAttempts = !viewModel.shouldCreateNewProblem && 
        viewModel.currentProblem != null && 
        viewModel.currentProblem!.attempts.isNotEmpty;
        
    // 최신 시도 가져오기 (존재하는 경우)
    final latestAttempt = hasAttempts ? viewModel.currentProblem!.attempts.first : null;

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
            // 기본 갤러리 버튼
            Container(
              width: galleryButtonSize,
              height: galleryButtonSize,
              decoration: BoxDecoration(
                color: Colors.grey[300], // 기본 배경색
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
                // 썸네일이 있을 때만 이미지 표시
                image: latestAttempt?.thumbnailPath != null
                    ? DecorationImage(
                        image: FileImage(File(latestAttempt!.thumbnailPath!)),
                        fit: BoxFit.cover,
                      )
                    : null, // 썸네일 없으면 이미지 없음
              ),
              // 썸네일이 없을 때 (갤러리 아이콘 또는 로딩 표시)
              child: latestAttempt?.thumbnailPath == null
                  ? Center(
                      child: hasAttempts
                        ? Icon(
                            Icons.hourglass_empty,
                            size: galleryButtonSize * 0.6,
                            color: Colors.grey[600],
                          )
                        : SvgPicture.asset(
                            'assets/icons/Group.svg',
                            width: galleryButtonSize * 0.6,
                            height: galleryButtonSize * 0.6,
                            colorFilter: ColorFilter.mode(
                              Colors.black!,
                              BlendMode.srcIn,
                            ),
                          ),
                    )
                  : null,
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