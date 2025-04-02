import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io' show Platform, File;
import 'dart:async' show TimeoutException;
import 'package:weclimb_revive/main.dart';
import 'package:video_player/video_player.dart';

class VideoPreviewScreen extends StatefulWidget {
  final String videoPath;

  const VideoPreviewScreen({super.key, required this.videoPath});

  @override
  State<VideoPreviewScreen> createState() => _VideoPreviewScreenState();
}

class _VideoPreviewScreenState extends State<VideoPreviewScreen> {
  bool _isInitializing = false;
  bool _isInitialized = false;
  VideoPlayerController? _controller;
  
  @override
  void initState() {
    super.initState();
    // 위젯 트리 빌드 후에 직접 초기화
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeVideoPlayer();
    });
  }

  Future<void> _initializeVideoPlayer() async {
    if (_isInitializing || _isInitialized) return;
    
    setState(() {
      _isInitializing = true;
    });

    try {
      // 파일 존재 여부 확인
      final videoFile = File(widget.videoPath);
      if (!await videoFile.exists()) {
        throw Exception('비디오 파일을 찾을 수 없습니다: ${widget.videoPath}');
      }

      // 직접 컨트롤러 생성 (프로바이더 사용하지 않음)
      _controller = VideoPlayerController.file(videoFile);
      
      await _controller!.initialize().timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw TimeoutException('비디오 플레이어 초기화 시간 초과'),
      );
      await _controller!.play();
      
      if (mounted) {
        setState(() {
          _isInitialized = true;
          _isInitializing = false;
        });
      }
    } catch (e) {
      print('비디오 컨트롤러 초기화 실패: $e');
      if (mounted) {
        setState(() {
          _isInitialized = false;
          _isInitializing = false;
        });
      }
    }
  }
  
  @override
  void dispose() {
    if (_controller != null) {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
      }
      _controller!.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return WillPopScope(
      onWillPop: () async {
        return true;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Builder(
          builder: (context) {
            // 초기화 중인 경우 로딩 표시
            if (_isInitializing) {
              return const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                ),
              );
            }
            
            // 초기화 완료 후 비디오 표시
            if (_isInitialized && _controller != null) {
              return GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Builder(
                      builder: (context) {
                        // 비디오 비율 확인
                        final videoWidth = _controller!.value.size.width;
                        final videoHeight = _controller!.value.size.height;
                        final aspectRatio = videoWidth / videoHeight;
                        
                        // 비디오 비율에 따라 표시 방식 결정
                        final width = screenSize.width;
                        double height;
                        
                        // 비디오 플레이어 위젯 생성
                        Widget videoWidget;
                        
                        if (aspectRatio >= 0.95 && aspectRatio <= 1.05) {
                          // 1:1 비율 (정사각형)
                          height = width;
                          
                          if (Platform.isAndroid) {
                            // 안드로이드에서 1:1 비율일 때 약간 확대
                            videoWidget = Transform.scale(
                              scale: 1.014, // 양옆으로 1.5픽셀씩 더 크게 (1000픽셀 기준 약 3픽셀)
                              child: VideoPlayer(_controller!),
                            );
                          } else {
                            // iOS에서는 기본 크기 유지
                            videoWidget = VideoPlayer(_controller!);
                          }
                        } else {
                          // 16:9 세로 비율 (9:16)
                          height = width * (16 / 9);
                          videoWidget = VideoPlayer(_controller!);
                        }
                        
                        // 비디오 컨테이너 반환
                        return Container(
                          width: width,
                          height: height,
                          alignment: Alignment.center,
                          color: Colors.black,
                          child: videoWidget,
                        );
                      },
                    ),
                  ],
                ),
              );
            }
            
            // 초기화 실패 시 오류 표시
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    '비디오 로딩 실패',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '파일 경로: ${widget.videoPath}',
                    style: const TextStyle(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _initializeVideoPlayer,
                    child: const Text('다시 시도'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
