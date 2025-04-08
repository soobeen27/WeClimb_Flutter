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
  
  // 포커스 관련 변수
  Offset? _focusPoint;
  bool _showFocusCircle = false;

  // 포커스 표시 타이머
  Future<void> _showFocusCircleForDuration() async {
    setState(() {
      _showFocusCircle = true;
    });
    
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _showFocusCircle = false;
        });
      }
    });
  }
  
  // 탭 위치를 카메라 좌표계로 변환
  Offset _convertToPreviewOffset(Offset position, BoxConstraints constraints, Size previewSize) {
    final double previewRatio = previewSize.width / previewSize.height;
    final double screenRatio = constraints.maxWidth / constraints.maxHeight;
    
    final double scale = screenRatio > previewRatio 
        ? constraints.maxWidth / previewSize.width 
        : constraints.maxHeight / previewSize.height;
    
    final double offsetX = (constraints.maxWidth - previewSize.width * scale) / 2;
    final double offsetY = (constraints.maxHeight - previewSize.height * scale) / 2;
    
    // 스케일링 및 오프셋 적용
    final double x = (position.dx - offsetX) / scale;
    final double y = (position.dy - offsetY) / scale;
    
    // x, y를 0~1 사이 값으로 정규화
    return Offset(
      x.clamp(0.0, previewSize.width) / previewSize.width,
      y.clamp(0.0, previewSize.height) / previewSize.height,
    );
  }

  // 탭으로 포커스 설정
  void _handleTapToFocus(TapUpDetails details, BoxConstraints constraints) {
    if (widget.viewModel.isRecording) return; // 녹화 중에는 포커스 변경 불가
    
    final controller = widget.viewModel.controller;
    if (controller == null || !controller.value.isInitialized) return;
    
    // 터치 위치를 화면 내 상대 위치로 변환 (0.0 ~ 1.0)
    final Size previewSize = Size(
      controller.value.previewSize?.width ?? 1.0,
      controller.value.previewSize?.height ?? 1.0,
    );
    
    final Offset normalizedPosition = _convertToPreviewOffset(
      details.localPosition, 
      constraints,
      previewSize,
    );
    
    // 포커스 설정
    widget.viewModel.setFocusPoint(normalizedPosition);
    
    // 화면에 포커스 표시 위치 설정
    setState(() {
      _focusPoint = details.localPosition;
    });
    
    // 포커스 표시 애니메이션
    _showFocusCircleForDuration();
  }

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
    
    // 카메라 미리보기 위젯 + 제스처 처리
    Widget buildPreviewWithGestures(Widget previewWidget) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              // 제스처 감지 영역 (줌, 포커스)
              GestureDetector(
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
                onTapUp: (TapUpDetails details) {
                  _handleTapToFocus(details, constraints);
                },
                child: previewWidget,
              ),
              
              // 포커스 표시 원
              if (_showFocusCircle && _focusPoint != null)
                Positioned(
                  left: _focusPoint!.dx - 25,
                  top: _focusPoint!.dy - 25,
                  child: Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: AnimatedOpacity(
                      opacity: _showFocusCircle ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: Container(),
                    ),
                  ),
                ),
            ],
          );
        },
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
                child: buildPreviewWithGestures(CameraPreview(controller)),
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
                  child: buildPreviewWithGestures(CameraPreview(controller)),
                ),
              ),
            ),
          ),
        ),
      );
    }
  }
}
