// import 'dart:io';
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:video_player/video_player.dart';
// import 'package:weclimb_revive/core/constants/app_constants.dart';

// class VideoPlayerViewModel extends ChangeNotifier {
//   late VideoPlayerController _controller;
//   bool _isInitialized = false;

//   VideoPlayerViewModel(String videoPath) {
//     _controller = VideoPlayerController.file(File(videoPath));
//     _initializeController();
//   }

//   VideoPlayerController get controller => _controller;
//   bool get isInitialized => _isInitialized;

//   Future<void> _initializeController() async {
//     try {
//       print('비디오 플레이어 초기화 시작');
//       await _controller.initialize().timeout(
//         const Duration(seconds: 10),
//         onTimeout: () => throw TimeoutException('비디오 플레이어 초기화 시간 초과'),
//       );
//       _controller.play();
//       _isInitialized = true;
//       print('비디오 플레이어 초기화 완료');
//       notifyListeners();
//     } catch (e) {
//       print('비디오 컨트롤러 초기화 실패: $e');
//       _isInitialized = false;
//       notifyListeners();
//     }
//   }

//   void play() {
//     _controller.play();
//     notifyListeners();
//   }

//   void pause() {
//     _controller.pause();
//     notifyListeners();
//   }

//   void togglePlayback() {
//     if (_controller.value.isPlaying) {
//       _controller.pause();
//     } else {
//       _controller.play();
//     }
//     notifyListeners();
//   }

//   // 리소스 정리를 위한 메소드
//   void cleanup() {
//     if (_controller.value.isPlaying) {
//       _controller.pause();
//     }
//     _controller.dispose();
//     _isInitialized = false;
//     notifyListeners();
//   }

//   @override
//   void dispose() {
//     cleanup();
//     super.dispose();
//   }
// }
