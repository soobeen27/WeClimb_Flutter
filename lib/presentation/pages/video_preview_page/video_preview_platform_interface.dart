import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:weclimb_revive/domain/entity/attempt.dart';

abstract class VideoPreviewPlatformInterface {
  // 비디오 플레이어 컨트롤러 생성
  Future<VideoPlayerController> createVideoPlayerController(String videoPath);
  
  // 비디오 컨트롤러 초기화
  Future<void> initializeVideoPlayer(VideoPlayerController controller);
  
  // 비디오 컨트롤러 해제
  Future<void> disposeVideoPlayer(VideoPlayerController controller);
  
  // 비디오 재생/일시정지
  Future<void> togglePlayPause(VideoPlayerController controller);
  
  // 비디오 위치 이동
  Future<void> seekTo(VideoPlayerController controller, Duration position);
  
  // 비디오 컨트롤 위젯 빌드
  Widget buildVideoControls(
    VideoPlayerController controller,
    void Function() onPlayPause,
    void Function(Duration) onSeek,
  );
  
  // 비디오 오버레이 위젯 빌드
  List<Widget> buildVideoOverlay(
    VideoPlayerController controller,
    double aspectRatio,
    double containerWidth,
    double videoWidth,
    double videoHeight,
    Attempt attempt,
  );
} 