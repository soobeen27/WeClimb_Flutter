import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_view_model.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

/// 카메라 미리보기 위젯
class CameraPreviewWidget extends StatefulWidget {
  final CameraViewModel viewModel;
  final double topPadding;
  final double bottomPadding;
  final double titleFontSize;

  const CameraPreviewWidget({
    super.key,
    required this.viewModel,
    required this.topPadding,
    required this.bottomPadding,
    required this.titleFontSize,
  });

  @override
  State<CameraPreviewWidget> createState() => _CameraPreviewWidgetState();
}

class _CameraPreviewWidgetState extends State<CameraPreviewWidget> {
  // 줌 관련 변수
  double _baseScale = 1.0;

  @override
  Widget build(BuildContext context) {
    // 화면 크기 정보
    final size = MediaQuery.of(context).size;
    final screenHeight = size.height;
    final screenWidth = size.width;

    final controller = widget.viewModel.controller;
    
    // 카메라가 초기화되지 않은 경우
    if (controller == null || !controller.value.isInitialized) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
      );
    }

    // 카메라 에러 발생 시
    if (controller.value.hasError) {
      return Center(
        child: Text(
          '카메라 오류가 발생했습니다.\n${controller.value.errorDescription}',
          style: const TextStyle(color: Colors.white),
          textAlign: TextAlign.center,
        ),
      );
    }

    // 목표 비율 설정 (viewModel에서 선택된 비율 가져오기)
    final targetRatio = widget.viewModel.aspectRatioValue;
    
    // 줌 기능을 적용한 카메라 미리보기 위젯 빌드
    Widget cameraPreviewWithZoom(Widget previewWidget) {
      return GestureDetector(
        onScaleStart: (ScaleStartDetails details) {
          _baseScale = widget.viewModel.currentZoom;
        },
        onScaleUpdate: (ScaleUpdateDetails details) {
          // 스케일 조정 (기본 스케일에 현재 스케일 변화량을 곱함)
          final double scale = (_baseScale * details.scale).clamp(
            widget.viewModel.minZoom,
            widget.viewModel.maxZoom,
          );
          
          widget.viewModel.setZoomLevel(scale);
        },
        child: previewWidget,
      );
    }
    
    // 9:16 비율인 경우 기존 방식 사용
    if (widget.viewModel.currentAspectRatio == '16:9') {
      double scale = 1.0;
      
      if (Platform.isAndroid) {
        // 안드로이드에서는 화면 너비에 맞추고 높이를 조정
        final targetHeight = screenWidth / targetRatio;
        scale = (screenHeight - widget.topPadding - widget.bottomPadding) / targetHeight;
      } else {
        // iOS에서는 기존 방식 유지
        final scaledWidth = (screenHeight - widget.topPadding - widget.bottomPadding) * targetRatio;
        scale = screenWidth / scaledWidth;
      }

      return Container(
        padding: EdgeInsets.only(
          top: widget.topPadding,
          bottom: widget.bottomPadding,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(0),
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.center,
            child: Center(
              child: AspectRatio(
                aspectRatio: targetRatio,
                child: cameraPreviewWithZoom(CameraPreview(controller)),
              ),
            ),
          ),
        ),
      );
    } 
    // 1:1 또는 4:5 비율인 경우 OverflowBox 방식 사용
    else {
      // 1:1 또는 4:5 비율에 맞는 컨테이너 구조 사용
      return Container(
        padding: EdgeInsets.only(
          top: widget.topPadding,
          bottom: widget.bottomPadding,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(0),
          child: Center(
            child: AspectRatio(
              aspectRatio: targetRatio, // 1:1 또는 4:5 비율
              child: ClipRect(
                child: OverflowBox(
                  alignment: const Alignment(0, 0),
                  minWidth: screenWidth,
                  maxWidth: screenWidth,
                  minHeight: screenWidth * controller.value.aspectRatio,
                  maxHeight: screenWidth * controller.value.aspectRatio,
                  child: cameraPreviewWithZoom(CameraPreview(controller)),
                ),
              ),
            ),
          ),
        ),
      );
    }
  }
}
