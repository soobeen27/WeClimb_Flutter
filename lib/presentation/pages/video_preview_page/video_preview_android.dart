import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_platform_interface.dart';
import 'dart:math' as Math;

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
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, VideoPlayerValue value, child) {
                final position = value.position;
                final duration = value.duration;
                
                return Column(
                  mainAxisSize: MainAxisSize.min,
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
    
    // 비디오 메타데이터 확인 (디버깅용)
    final videoData = controller.value;
    final actualVideoWidth = videoData.size.width;
    final actualVideoHeight = videoData.size.height;
    final hasRotation = videoData.rotationCorrection == 90 || videoData.rotationCorrection == 270;
    
    print('비디오 정보 - 크기: ${actualVideoWidth}x${actualVideoHeight}, 회전: ${videoData.rotationCorrection}');
    
    // 케이스 1: 크롭된 영상인지 확인
    final bool isCroppedVideo = attempt.originalAspectRatio != '16:9' && (
        attempt.isCropped || attempt.videoPath.contains('cropped')
    );
    
    // 케이스 2: 세로 영상인지 확인 (1080x1920)
    // - 회전 메타데이터가 90도/270도이거나 
    // - 높이가 너비보다 큰 경우
    final bool isPortraitVideo = hasRotation || actualVideoHeight > actualVideoWidth;
    
    print('영상 분류: 크롭됨=${isCroppedVideo}, 세로형=${isPortraitVideo}');
    
    // 모든 비디오 플레이어에 적용할 확대 비율
    const double videoScale = 1.014; // 5% 확대
    
    if (isCroppedVideo) {
      // 크롭된 영상은 정확한 비율로 처리
      double exactAspectRatio;
      
      if (attempt.originalAspectRatio == '4:5') {
        exactAspectRatio = 4.0 / 5.0;
      } else if (attempt.originalAspectRatio == '1:1') {
        exactAspectRatio = 1.0;
      } else {
        exactAspectRatio = 16.0 / 9.0;
      }
      
      // 하드웨어 코덱의 패딩 계산 (일반적으로 16의 배수로 맞춰짐)
      // 1080x1350 → 1088x1360 (패딩 영역)
      // 1080x1080 → 1088x1088 (패딩 영역)
      final double paddingRatioX = 1080.0 / actualVideoWidth;
      final double paddingRatioY;
      
      if (attempt.originalAspectRatio == '4:5') {
        paddingRatioY = 1350.0 / actualVideoHeight;
      } else if (attempt.originalAspectRatio == '1:1') {
        paddingRatioY = 1080.0 / actualVideoHeight;
      } else {
        paddingRatioY = 1.0;
      }
      
      stackChildren.add(
        Positioned.fill(
          child: Container(
            color: Colors.black,
            child: Center(
              child: AspectRatio(
                aspectRatio: exactAspectRatio,
                child: ClipRect(
                  child: Transform.scale(
                    scale: videoScale / Math.max(paddingRatioX, paddingRatioY),
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: actualVideoWidth,
                      height: actualVideoHeight,
                      child: Transform.scale(
                        scale: Math.max(paddingRatioX, paddingRatioY),
                        alignment: Alignment.center,
                        child: VideoPlayer(controller),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } else if (isPortraitVideo) {
      // 케이스 2: 세로 영상 (1080x1920)
      stackChildren.add(
        Positioned.fill(
          child: Container(
            color: Colors.black,
            child: Center(
              child: Transform.scale(
                scale: 1.8, // 영상을 크게 확대
                child: FittedBox(
                  fit: BoxFit.fill,
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: actualVideoWidth,
                    height: actualVideoHeight,
                    child: VideoPlayer(controller),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      // 케이스 3: 가로 영상 (1920x1080)
      stackChildren.add(
        Positioned.fill(
          child: Container(
            color: Colors.black,
            child: Center(
              child: AspectRatio(
                aspectRatio: 16.0 / 9.0, // 가로 영상 비율 (16:9)
                child: ClipRect(
                  child: Transform.scale(
                    scale: videoScale,
                    alignment: Alignment.center,
                    child: VideoPlayer(controller),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // 크롭된 영상 또는 이미 16:9인 영상은 오버레이 표시하지 않음
    if (isCroppedVideo || attempt.originalAspectRatio == '16:9') {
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
    
    // 기본 레이아웃 계산
    final baseOverlayHeight = overlayHeight;
    final extraOverlayHeight = overlayHeight * 0.5; // 추가 확장 영역 (50% 더 확장)
    
    // 중앙 표시 영역 위치
    final centerY = baseOverlayHeight; 
    
    // 상단 오버레이 - 위로만 확장 (더 위쪽으로 늘어남)
    stackChildren.add(
      Positioned(
        top: -extraOverlayHeight, // 위쪽으로 추가 확장
        left: 0,
        right: 0,
        height: baseOverlayHeight + extraOverlayHeight, // 기존 높이 + 추가 높이
        child: Container(
          color: Colors.black,
        ),
      ),
    );
    
    // 하단 오버레이 - 아래로만 확장 (더 아래쪽으로 늘어남)
    stackChildren.add(
      Positioned(
        bottom: -extraOverlayHeight, // 아래쪽으로 추가 확장
        left: 0,
        right: 0,
        height: baseOverlayHeight + extraOverlayHeight, // 기존 높이 + 추가 높이
        child: Container(
          color: Colors.black,
        ),
      ),
    );
    
    // 중앙 가이드 영역
    stackChildren.add(
      Positioned(
        top: centerY,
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