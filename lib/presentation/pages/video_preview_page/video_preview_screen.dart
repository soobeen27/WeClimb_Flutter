import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io' show Platform, File;
import 'dart:async' show TimeoutException;
import 'package:weclimb_revive/main.dart';
import 'package:video_player/video_player.dart';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:weclimb_revive/presentation/providers/video_preview_provider.dart';

class VideoPreviewScreen extends ConsumerStatefulWidget {
  final String videoPath;
  final Attempt attempt;

  const VideoPreviewScreen({
    super.key, 
    required this.videoPath,
    required this.attempt,
  });

  @override
  ConsumerState<VideoPreviewScreen> createState() => _VideoPreviewScreenState();
}

class _VideoPreviewScreenState extends ConsumerState<VideoPreviewScreen> {
  bool _isInitializing = false;
  bool _isInitialized = false;
  VideoPlayerController? _controller;
  
  @override
  void initState() {
    super.initState();
    print('VideoPreviewScreen - initState 호출: ${widget.videoPath}');
    // Provider에 현재 보고 있는 비디오 정보 등록
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('VideoPreviewScreen - PostFrameCallback 호출');
      ref.read(videoPreviewProvider.notifier).startPreview(
        widget.videoPath,
        widget.attempt,
      );
      ref.read(videoPreviewProvider.notifier).logCurrentState();
      // 위젯 트리 빌드 후에 직접 초기화
      _initializeVideoPlayer();
    });
  }

  Future<void> _initializeVideoPlayer() async {
    if (_isInitializing || _isInitialized) return;
    
    setState(() {
      _isInitializing = true;
    });

    try {
      // 실제 사용할 비디오 경로 결정 (크롭된 파일이 있으면 우선 사용)
      final String videoPathToUse = (widget.attempt.isCropped && 
                                     widget.attempt.croppedVideoPath != null &&
                                     widget.attempt.croppedVideoPath!.isNotEmpty) 
                                     ? widget.attempt.croppedVideoPath! 
                                     : widget.videoPath;
      
      print('사용할 비디오 경로: $videoPathToUse (원본: ${widget.videoPath})');
      
      // 파일 존재 여부 확인
      final videoFile = File(videoPathToUse);
      if (!await videoFile.exists()) {
        print('비디오 파일이 존재하지 않음: $videoPathToUse');
        throw Exception('비디오 파일을 찾을 수 없습니다: $videoPathToUse');
      } else {
        print('비디오 파일 확인됨: $videoPathToUse (크기: ${await videoFile.length()} bytes)');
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
        print('비디오 플레이어 초기화 성공');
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
  void deactivate() {
    print('VideoPreviewScreen - deactivate 호출');
    super.deactivate();
  }
  
  @override
  void dispose() {
    print('VideoPreviewScreen - dispose 호출');
    // 비디오 컨트롤러 해제
    if (_controller != null) {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
      }
      _controller!.dispose();
      print('비디오 컨트롤러 해제 완료');
    }
    
    // Provider에 비디오 미리보기 종료 알림 (원본 파일 삭제 등의 정리 작업 실행)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('VideoPreviewScreen - dispose 후 PostFrameCallback 호출');
      if (mounted) {
        ref.read(videoPreviewProvider.notifier).endPreview();
        print('비디오 미리보기 종료 처리 완료');
      } else {
        print('위젯이 이미 dispose되어 미리보기 종료 처리 불가');
      }
    });
    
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
                        
                        // 스크린 너비 기준 비디오 컨테이너 크기 계산
                        final width = screenSize.width;
                        double height;
                        
                        // 비디오 컨테이너 크기 결정 로직
                        if (widget.attempt.originalAspectRatio == '1:1' && widget.attempt.isCropped) {
                          // 1:1로 촬영되고 크롭 완료된 영상은 정사각형으로 표시 (비율 1.0)
                          height = width;
                        } else if (widget.attempt.originalAspectRatio == '4:5' && widget.attempt.isCropped) {
                          // 4:5로 촬영되고 크롭 완료된 영상은 4:5 비율로 표시 (비율 1.25)
                          height = width * (5.0/4.0);
                        } else if ((widget.attempt.originalAspectRatio == '1:1' || 
                                    widget.attempt.originalAspectRatio == '4:5') && 
                                    !widget.attempt.isCropped) {
                          // 1:1 또는 4:5로 촬영됐지만 아직 크롭되지 않은 영상은 16:9 컨테이너에 표시 (비율 1.78)
                          height = width * (16.0/9.0);
                        } else {
                          // 16:9 영상은 원본 비율대로 표시 (비율 1.78)
                          height = width * (16.0/9.0);
                        }
                        
                        // 비디오 컨테이너 생성
                        return Container(
                          width: width,
                          height: height,
                          color: Colors.black,
                          child: Stack(
                            children: _buildVideoWithOverlay(
                              aspectRatio, 
                              width, 
                              videoWidth, 
                              videoHeight
                            ),
                          ),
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
  
  // 비디오와 오버레이를 구성하는 위젯 리스트 생성
  List<Widget> _buildVideoWithOverlay(
    double aspectRatio, 
    double containerWidth, 
    double videoWidth, 
    double videoHeight
  ) {
    final List<Widget> stackChildren = [];
    
    // 비디오 플레이어 추가 (모든 비율에 공통)
    stackChildren.add(
      Positioned.fill(
        child: Transform.scale(
          scale: widget.attempt.isCropped && widget.attempt.croppedVideoPath != null ? 1.014 : 1.0,
          child: VideoPlayer(_controller!),
        ),
      ),
    );

    // 오버레이 표시 여부 결정
    // 1. 16:9로 촬영된 영상 -> 오버레이 없음
    // 2. 1:1 또는 4:5로 촬영됐지만 크롭 완료된 영상 -> 오버레이 없음
    // 3. 1:1 또는 4:5로 촬영된 원본 영상(크롭 전) -> 오버레이 있음
    if (widget.attempt.originalAspectRatio == '16:9' || 
        ((widget.attempt.originalAspectRatio == '1:1' || widget.attempt.originalAspectRatio == '4:5') && 
         widget.attempt.isCropped)) {
      return stackChildren;
    }
    
    // 1:1 또는 4:5로 촬영됐지만 아직 크롭되지 않은 영상에 크롭 가이드라인 표시
    double targetHeight;
    if (widget.attempt.originalAspectRatio == '1:1') {
      // 1:1 비율일 경우 컨테이너 너비와 같은 정사각형
      targetHeight = containerWidth;
    } else { 
      // 4:5 비율일 경우 너비의 5/4 높이를 갖는 직사각형
      targetHeight = containerWidth * (5.0/4.0);
    }
    
    // 16:9 컨테이너 높이 계산
    final containerHeight = containerWidth * (16.0/9.0);
    
    // 상하 오버레이 높이 계산 (균등하게 분배)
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
    
    // 크롭 영역을 표시하는 테두리 (선택 사항)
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
}
