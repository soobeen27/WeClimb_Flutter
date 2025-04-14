import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_platform_interface.dart';

class VideoPreviewIOS implements VideoPreviewPlatformInterface {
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
    
    // 비디오 컨트롤러에서 실제 비디오 해상도 가져오기
    double videoAspectRatio = controller.value.aspectRatio;
    double actualVideoWidth = controller.value.size.width;
    double actualVideoHeight = controller.value.size.height;
    
    print('iOS - 비디오 실제 해상도: ${actualVideoWidth}x${actualVideoHeight}, 비율: $videoAspectRatio');
    
    // 비디오 비율 계산 및 분류
    String calculatedAspectRatio = '16:9'; // 기본값
    bool isGalleryVideo = false;
    bool isPortraitVideo = actualVideoHeight > actualVideoWidth;
    
    // 경로 확인하여 갤러리에서 가져온 비디오인지 확인
    if (attempt.videoPath != null) {
      isGalleryVideo = attempt.videoPath!.contains('/tmp/.video/') || 
                     attempt.videoPath!.contains('IMG_') ||
                     attempt.videoPath!.contains('PHAsset');
      print('iOS - 비디오 경로: ${attempt.videoPath}, 갤러리 비디오: $isGalleryVideo');
    }
    
    if (actualVideoWidth > 0 && actualVideoHeight > 0) {
      double ratio;
      if (isPortraitVideo) {
        ratio = actualVideoHeight / actualVideoWidth;
        
        if (ratio >= 1.7 && ratio <= 1.8) {
          calculatedAspectRatio = '9:16';
        } else if (ratio >= 0.95 && ratio <= 1.05) {
          calculatedAspectRatio = '1:1';
        } else if (ratio >= 1.2 && ratio <= 1.3) {
          calculatedAspectRatio = '4:5';
        }
        
        print('iOS - 세로 비디오 감지됨: 계산된 비율: $calculatedAspectRatio, 실제 비율: $ratio (높이/너비)');
      } else {
        ratio = actualVideoWidth / actualVideoHeight;
        
        if (ratio >= 0.95 && ratio <= 1.05) {
          calculatedAspectRatio = '1:1';
        } else if (ratio >= 0.78 && ratio <= 0.82) {
          calculatedAspectRatio = '4:5';
        } else if (ratio >= 1.7 && ratio <= 1.8) {
          calculatedAspectRatio = '16:9';
        }
        
        print('iOS - 가로 비디오 감지됨: 계산된 비율: $calculatedAspectRatio, 실제 비율: $ratio (너비/높이)');
      }
    }
    
    // 갤러리에서 가져온 비디오나 이미 크롭된 비디오는 오버레이 표시하지 않음
    bool isAlreadyCropped = false;
    
    // 16:9 영상이거나, 크롭 플래그가 true인 경우에만 크롭된 것으로 처리
    if (attempt.originalAspectRatio == '16:9' || 
        ((attempt.originalAspectRatio == '1:1' || attempt.originalAspectRatio == '4:5') && attempt.isCropped)) {
      isAlreadyCropped = true;
      print('iOS - 이미 16:9 비율이거나 크롭 완료된 비디오입니다');
    } 
    // 갤러리 비디오이면서 크롭 플래그가 true인 경우만 크롭된 것으로 처리
    else if (isGalleryVideo && attempt.isCropped) {
      isAlreadyCropped = true;
      print('iOS - 갤러리 비디오이며 크롭 완료되었습니다');
    }
    
    // 갤러리 비디오 또는 특수 비율 비디오 처리 (FittedBox 사용)
    if (isGalleryVideo || calculatedAspectRatio == '4:5' || calculatedAspectRatio == '1:1' || calculatedAspectRatio == '9:16') {
      print('iOS - 갤러리 또는 특수 비율 비디오를 FittedBox로 표시합니다');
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
      // 일반 비디오
      print('iOS - 일반 비디오는 AspectRatio로 표시합니다');
      stackChildren.add(
        Positioned.fill(
          child: Container(
            color: Colors.black,
            child: Center(
              child: AspectRatio(
                aspectRatio: 16/9,
                child: VideoPlayer(controller),
              ),
            ),
          ),
        ),
      );
    }
    
    // 이미 크롭된 비디오는 오버레이 표시하지 않음
    if (isAlreadyCropped) {
      print('iOS - 크롭된 것으로 간주하여 오버레이를 표시하지 않습니다');
      return stackChildren;
    }
    
    // 앱에서 녹화한 비디오나 크롭 되지 않은 비디오에 오버레이 표시
    print('iOS - 크롭되지 않은 비디오에 오버레이를 표시합니다');
    
    double targetHeight;
    if (calculatedAspectRatio == '1:1' || attempt.originalAspectRatio == '1:1') {
      targetHeight = containerWidth;
    } else { 
      targetHeight = containerWidth * (5.0/4.0);
    }
    
    final containerHeight = containerWidth * (16.0/9.0);
    final overlayHeight = (containerHeight - targetHeight) / 2.0;
    
    // 상단 검은색 오버레이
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
    
    // 하단 검은색 오버레이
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
    
    // 크롭 영역 테두리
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