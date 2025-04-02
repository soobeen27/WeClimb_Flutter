import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_view_model.dart';
import 'package:weclimb_revive/presentation/providers/providers.dart';

class ZoomIndicator extends ConsumerStatefulWidget {
  final double captureButtonBottom;
  final double screenWidth;
  
  const ZoomIndicator({
    Key? key,
    required this.captureButtonBottom,
    required this.screenWidth,
  }) : super(key: key);

  @override
  ConsumerState<ZoomIndicator> createState() => _ZoomIndicatorState();
}

class _ZoomIndicatorState extends ConsumerState<ZoomIndicator> {
  Timer? _hideTimer;
  
  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }
  
  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {});
      }
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(cameraViewModelProvider);
    final currentZoom = viewModel.currentZoom;
    final minZoom = viewModel.minZoom;
    final maxZoom = viewModel.maxZoom;
    
    // 줌 인디케이터 위치 (촬영 버튼 위)
    final bottomPosition = widget.captureButtonBottom + 70;
    
    return Positioned(
      bottom: bottomPosition,
      left: 0,
      right: 0,
      child: Center(
        child: GestureDetector(
          onHorizontalDragUpdate: (details) {
            // 드래그 거리를 줌 레벨 변화로 변환
            final dragDistance = details.delta.dx;
            // 드래그 방향 반대로 변경 (부호 변경)
            final zoomChange = (-dragDistance / 100) * (maxZoom - minZoom);
            final newZoom = (currentZoom + zoomChange).clamp(minZoom, maxZoom);
            viewModel.setZoomLevel(newZoom);
          },
          onHorizontalDragEnd: (details) {
            _startHideTimer();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.zoom_in,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '${currentZoom.toStringAsFixed(1)}x',
                  style: TextStyle(
                    color: currentZoom > 1.0 ? Colors.yellow : Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
} 
 