import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io' show Platform, File;
import 'dart:async' show TimeoutException;
import 'package:weclimb_revive/main.dart';
import 'package:video_player/video_player.dart';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:weclimb_revive/presentation/providers/video_preview_provider.dart';
import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_factory.dart';
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_platform_interface.dart';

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
  late VideoPreviewPlatformInterface _platformImplementation;
  
  @override
  void initState() {
    super.initState();
    _platformImplementation = VideoPreviewFactory.create();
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
      String videoPathToUse = (widget.attempt.isCropped && 
                               widget.attempt.croppedVideoPath != null &&
                               widget.attempt.croppedVideoPath!.isNotEmpty) 
                               ? widget.attempt.croppedVideoPath! 
                               : widget.videoPath;
      
      print('사용할 비디오 경로: $videoPathToUse (원본: ${widget.videoPath})');
      
      // 파일 존재 여부 확인
      File videoFile = File(videoPathToUse);
      if (!await videoFile.exists()) {
        print('비디오 파일이 존재하지 않음: $videoPathToUse');
        
        // 대체 파일 확인 (크롭된 파일이나 원본 중 존재하는 것 사용)
        if (widget.attempt.croppedVideoPath != null && 
            widget.attempt.croppedVideoPath != videoPathToUse &&
            await File(widget.attempt.croppedVideoPath!).exists()) {
          
          videoPathToUse = widget.attempt.croppedVideoPath!;
          print('대체 파일(크롭된 파일) 사용: $videoPathToUse');
          videoFile = File(videoPathToUse);
          
        } else if (videoPathToUse != widget.videoPath && 
                  await File(widget.videoPath).exists()) {
          
          videoPathToUse = widget.videoPath;
          print('대체 파일(원본 파일) 사용: $videoPathToUse');
          videoFile = File(videoPathToUse);
          
        } else if (widget.attempt.assetId != null) {
          // 갤러리 Asset ID가 있다면 갤러리에서 파일 가져오기 시도
          print('갤러리에서 파일 가져오기 시도 (assetId: ${widget.attempt.assetId})');
          
          // 여기에 갤러리에서 Asset ID로 파일 가져오는 코드 추가 (필요시)
          throw Exception('비디오 파일을 찾을 수 없습니다: $videoPathToUse');
        } else {
          throw Exception('비디오 파일을 찾을 수 없습니다: $videoPathToUse');
        }
      }

      print('비디오 파일 확인됨: $videoPathToUse (크기: ${await videoFile.length()} bytes)');

      // 플랫폼별 구현체를 사용하여 컨트롤러 생성
      _controller = await _platformImplementation.createVideoPlayerController(videoPathToUse);
      
      // 플랫폼별 구현체를 사용하여 비디오 플레이어 초기화
      await _platformImplementation.initializeVideoPlayer(_controller!);
      
      if (mounted) {
        setState(() {
          _isInitialized = true;
          _isInitializing = false;
        });
        print('비디오 플레이어 초기화 성공');
      }
    } catch (e) {
      print('비디오 컨트롤러 초기화 실패: $e');
      
      // 비디오 로딩 실패 시 자동으로 갤러리에서 최신 비디오를 가져오기 시도
      print('갤러리에서 최신 비디오를 자동으로 가져오기 시도');
      if (mounted) {
        _retryWithLatestVideo(); // 자동으로 다시 시도
      } else {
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
    
    // 플랫폼별 구현체를 사용하여 비디오 컨트롤러 해제
    if (_controller != null) {
      _platformImplementation.disposeVideoPlayer(_controller!);
      print('비디오 컨트롤러 해제 완료');
    }
    
    // 참고: 이제 비디오 미리보기 종료 처리는 WillPopScope 또는 뒤로가기 버튼에서 처리함
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return WillPopScope(
      onWillPop: () async {
        try {
          // context.mounted 확인 - 이미 unmounted 상태면 추가 작업 없이 종료
          if (!context.mounted) {
            return false; // 시스템 기본 동작 방지
          }
          
          // 비디오 미리보기 종료 처리 후 네비게이션
          final videoPreviewState = ref.read(videoPreviewProvider.notifier);
          await videoPreviewState.endPreview();
          
          if (context.mounted) {
            Navigator.of(context).pop();
          }
          return false; // 이미 pop() 했으므로 시스템 기본 동작 방지
        } catch (e) {
          print('뒤로가기 처리 중 오류: $e');
          if (context.mounted) {
            Navigator.of(context).pop();
          }
          return false;
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 20,
              ),
            ),
            onPressed: () async {
              try {
                // context.mounted 확인 - 이미 unmounted 상태면 추가 작업 없이 종료
                if (!context.mounted) {
                  return;
                }
                
                // 비디오 미리보기 종료 처리 후 네비게이션
                final videoPreviewState = ref.read(videoPreviewProvider.notifier);
                await videoPreviewState.endPreview();
                
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              } catch (e) {
                print('뒤로가기 버튼 처리 중 오류: $e');
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              }
            },
          ),
        ),
        body: Stack(
          children: [
            // 비디오 콘텐츠 (메인 영역)
            Builder(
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
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: screenSize.width,
                        height: null, // 높이 자동 계산
                        color: Colors.black,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            // 비디오 및 재생/일시정지 버튼
                            GestureDetector(
                              onTap: () {
                                // 화면 터치 시 영상 재생/일시정지 제어
                                if (_controller!.value.isPlaying) {
                                  _controller!.pause();
                                } else {
                                  _controller!.play();
                                }
                                setState(() {}); // 재생 상태 변경 반영을 위한 UI 갱신
                              },
                              child: Builder(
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
                                      children: [
                                        ..._buildVideoWithOverlay(
                                          aspectRatio, 
                                          width, 
                                          videoWidth, 
                                          videoHeight
                                        ),
                                        // 재생/일시정지 오버레이 버튼 (중앙)
                                        if (!_controller!.value.isPlaying)
                                          Center(
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.black.withOpacity(0.5),
                                                shape: BoxShape.circle,
                                              ),
                                              padding: const EdgeInsets.all(12),
                                              child: const Icon(
                                                Icons.play_arrow,
                                                color: Colors.white,
                                                size: 40,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
                        onPressed: _retryWithLatestVideo,
                        child: const Text('다시 시도 (최신 영상)'),
                      ),
                    ],
                  ),
                );
              },
            ),
            
            // 비디오 컨트롤 (항상 맨 위에 오버레이)
            if (_controller != null && _isInitialized)
              Positioned(
                left: 0,
                right: 0,
                bottom: 25, // 하단으로부터 25픽셀 떨어지게 위치 조정
                child: _buildVideoControlsOverlay(),
              ),
          ],
        ),
      ),
    );
  }
  
  // 비디오 컨트롤 위젯 (오버레이로 표시)
  Widget _buildVideoControlsOverlay() {
    if (_controller == null) return const SizedBox.shrink();
    
    return _platformImplementation.buildVideoControls(
      _controller!,
      () {
        if (_controller!.value.isPlaying) {
          _controller!.pause();
        } else {
          _controller!.play();
        }
        setState(() {}); // 재생 상태 변경 반영을 위한 UI 갱신
      },
      (duration) {
        _controller!.seekTo(duration);
      },
    );
  }
  
  // 시간 포맷 유틸리티 함수
  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
  
  // 비디오와 오버레이를 구성하는 위젯 리스트 생성
  List<Widget> _buildVideoWithOverlay(
    double aspectRatio, 
    double containerWidth, 
    double videoWidth, 
    double videoHeight
  ) {
    if (_controller == null) return [];
    
    // 플랫폼별 구현체를 사용하여 비디오 오버레이 생성
    return _platformImplementation.buildVideoOverlay(
      _controller!, 
      aspectRatio, 
      containerWidth, 
      videoWidth, 
      videoHeight, 
      widget.attempt
    );
  }

  // 갤러리에서 최신 비디오를 가져와 재시도하는 메서드
  Future<void> _retryWithLatestVideo() async {
    try {
      setState(() {
        _isInitializing = true; // 초기화 중으로 상태 변경
      });
      
      // 갤러리 UseCase 가져오기
      final galleryUsecase = ref.read(galleryUsecaseProvider);
      
      // 갤러리에서 최신 비디오 파일 가져오기
      final latestVideoResult = await galleryUsecase.getLatestVideoFromGallery();
      
      if (latestVideoResult == null || latestVideoResult['path'] == null) {
        print('최신 비디오를 찾을 수 없음');
        setState(() {
          _isInitializing = false;
        });
        return;
      }
      
      final newVideoPath = latestVideoResult['path']!;
      final newAssetId = latestVideoResult['assetId'];
      
      print('갤러리에서 최신 비디오 가져옴: $newVideoPath');
      
      // 새 비디오로 Attempt 정보 업데이트
      final updatedAttempt = widget.attempt.copyWith(
        videoPath: newVideoPath,
        assetId: newAssetId,
      );
      
      // Provider에 현재 보고 있는 비디오 정보 업데이트
      ref.read(videoPreviewProvider.notifier).startPreview(
        newVideoPath,
        updatedAttempt,
      );
      
      // 기존 컨트롤러 해제
      if (_controller != null) {
        await _platformImplementation.disposeVideoPlayer(_controller!);
        _controller = null;
      }
      
      // 새 비디오 파일로 컨트롤러 초기화
      final videoFile = File(newVideoPath);
      if (!await videoFile.exists()) {
        print('새 비디오 파일이 존재하지 않음: $newVideoPath');
        setState(() {
          _isInitializing = false;
        });
        return;
      }
      
      // 플랫폼별 구현체를 사용하여 새 컨트롤러 생성 및 초기화
      _controller = await _platformImplementation.createVideoPlayerController(newVideoPath);
      await _platformImplementation.initializeVideoPlayer(_controller!);
      
      if (mounted) {
        setState(() {
          _isInitialized = true;
          _isInitializing = false;
        });
        print('새 비디오로 플레이어 초기화 성공');
      }
    } catch (e) {
      print('최신 비디오로 재시도 중 오류: $e');
      if (mounted) {
        setState(() {
          _isInitialized = false;
          _isInitializing = false;
        });
      }
    }
  }
}
