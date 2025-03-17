import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerViewModel extends ChangeNotifier {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  VideoPlayerViewModel(String videoPath) {
    _controller = VideoPlayerController.file(File(videoPath));
    _initializeController();
  }

  VideoPlayerController get controller => _controller;
  bool get isInitialized => _isInitialized;

  Future<void> _initializeController() async {
    try {
      await _controller.initialize();
      _controller.play();
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      print('비디오 컨트롤러 초기화 실패: $e');
    }
  }

  void play() {
    _controller.play();
    notifyListeners();
  }

  void pause() {
    _controller.pause();
    notifyListeners();
  }

  void togglePlayback() {
    if (_controller.value.isPlaying) {
      _controller.pause();
    } else {
      _controller.play();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
