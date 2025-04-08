import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_platform_interface.dart';

class VideoPreviewAndroid implements VideoPreviewPlatformInterface {
  @override
  Future<VideoPlayerController> createVideoPlayerController(String videoPath) async {
    return VideoPlayerController.file(File(videoPath));
  }

  @override
  Future<void> initializeVideoPlayer(VideoPlayerController controller) async {
    await controller.initialize().timeout(
      const Duration(seconds: 10),
      onTimeout: () => throw TimeoutException('비디오 플레이어 초기화 시간 초과'),
    );
    await controller.play();
  }

  @override
  Future<void> disposeVideoPlayer(VideoPlayerController controller) async {
    if (controller.value.isPlaying) {
      await controller.pause();
    }
    await controller.dispose();
  }

  @override
  Future<void> togglePlayPause(VideoPlayerController controller) async {
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
  }

  @override
  Future<void> seekTo(VideoPlayerController controller, Duration position) async {
    await controller.seekTo(position);
  }

  @override
  Widget buildVideoControls(
    VideoPlayerController controller,
    void Function() onPlayPause,
    void Function(Duration) onSeek,
  ) {
    return Container(
      height: 81,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withOpacity(0.3),
            Colors.black.withOpacity(0.5),
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, VideoPlayerValue value, child) {
              final position = value.position;
              final duration = value.duration;
              
              return Column(
                children: [
                  SliderTheme(
                    data: SliderThemeData(
                      thumbColor: Colors.white,
                      activeTrackColor: Colors.white,
                      inactiveTrackColor: Colors.white.withOpacity(0.3),
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      trackHeight: 3,
                    ),
                    child: Slider(
                      value: position.inMilliseconds.toDouble().clamp(0, duration.inMilliseconds.toDouble()),
                      min: 0,
                      max: duration.inMilliseconds.toDouble(),
                      onChanged: (value) {
                        onSeek(Duration(milliseconds: value.toInt()));
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDuration(position),
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        Text(
                          _formatDuration(duration),
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  List<Widget> buildVideoOverlay(
    VideoPlayerController controller,
    double aspectRatio,
    double containerWidth,
    double videoWidth,
    double videoHeight,
    Attempt attempt,
  ) {
    final List<Widget> stackChildren = [];
    
    // 비디오 경로 확인하여 갤러리에서 가져온 비디오인지 확인
    bool isGalleryVideo = false;
    if (attempt.videoPath.isNotEmpty) {
      isGalleryVideo = attempt.videoPath.contains('/tmp/.video/') || 
                       attempt.videoPath.contains('IMG_') ||
                       attempt.videoPath.contains('PHAsset');
      print('Android - 비디오 경로: ${attempt.videoPath}, 갤러리 비디오: $isGalleryVideo');
    }
    
    // 갤러리 비디오의 경우 FittedBox 사용 (iOS와 유사한 방식)
    if (isGalleryVideo) {
      print('Android - 갤러리 비디오를 FittedBox로 표시합니다');
      final actualVideoWidth = controller.value.size.width;
      final actualVideoHeight = controller.value.size.height;
      
      stackChildren.add(
        Positioned.fill(
          child: Container(
            color: Colors.black,
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: actualVideoWidth,
                height: actualVideoHeight,
                child: VideoPlayer(controller),
              ),
            ),
          ),
        ),
      );
    } else {
      // 앱에서 녹화한 비디오는 기존 방식 사용
      stackChildren.add(
        Positioned.fill(
          child: Transform.scale(
            scale: attempt.isCropped && attempt.croppedVideoPath != null ? 1.014 : 1.0,
            child: VideoPlayer(controller),
          ),
        ),
      );
    }

    // 16:9 비디오이거나 이미 크롭된 비디오는 오버레이 표시하지 않음
    if (attempt.originalAspectRatio == '16:9' || 
        ((attempt.originalAspectRatio == '1:1' || attempt.originalAspectRatio == '4:5') && 
         attempt.isCropped) ||
         isGalleryVideo) {  // 갤러리 비디오도 오버레이 표시하지 않음
      return stackChildren;
    }
    
    // 이하 코드는 기존과 동일 (오버레이 처리)
    double targetHeight;
    if (attempt.originalAspectRatio == '1:1') {
      targetHeight = containerWidth;
    } else { 
      targetHeight = containerWidth * (5.0/4.0);
    }
    
    final containerHeight = containerWidth * (16.0/9.0);
    final overlayHeight = (containerHeight - targetHeight) / 2.0;
    
    stackChildren.add(
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        height: overlayHeight,
        child: Container(
          color: Colors.black,
        ),
      ),
    );
    
    stackChildren.add(
      Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        height: overlayHeight,
        child: Container(
          color: Colors.black,
        ),
      ),
    );
    
    stackChildren.add(
      Positioned(
        top: overlayHeight,
        left: 0,
        right: 0,
        height: targetHeight,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white.withOpacity(0.2), width: 0.5),
          ),
        ),
      ),
    );

    return stackChildren;
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
} 