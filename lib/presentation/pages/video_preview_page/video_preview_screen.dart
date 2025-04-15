import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:weclimb_revive/presentation/providers/video_preview_provider.dart';
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_view_model.dart';

class VideoPreviewScreen extends ConsumerWidget {
  final Attempt attempt;

  const VideoPreviewScreen({
    super.key, 
    required this.attempt,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ViewModel 상태 구독
    final viewModelState = ref.watch(videoPreviewViewModelProvider(attempt));
    // ViewModel 인스턴스 (메서드 호출용)
    final viewModel = ref.read(videoPreviewViewModelProvider(attempt).notifier);
    
    final screenSize = MediaQuery.of(context).size;

    // 전역 Provider 업데이트 로직 (기존과 동일)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return; // PostFrameCallback 내에서 context 사용 시 mounted 확인
      try {
        final currentPath = viewModelState.attempt.croppedVideoPath ?? viewModelState.attempt.videoPath;
        if (currentPath.isNotEmpty) { // 유효한 경로가 있을 때만 업데이트
          ref.read(videoPreviewProvider.notifier).startPreview(
            currentPath,
            viewModelState.attempt,
          );
          ref.read(videoPreviewProvider.notifier).logCurrentState();
        }
      } catch (e) {
        print('PostFrameCallback 에러: $e');
      }
    });

    return WillPopScope(
      onWillPop: () async {
        try {
          if (!context.mounted) return false;
          
          // 전역 프로바이더의 endPreview 호출 (기존 로직)
          final videoPreviewNotifier = ref.read(videoPreviewProvider.notifier);
          await videoPreviewNotifier.endPreview();
          
          if (context.mounted) Navigator.of(context).pop();
          return false;
        } catch (e) {
          print('뒤로가기 처리 중 오류: $e');
          if (context.mounted) Navigator.of(context).pop();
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
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
            ),
            onPressed: () async {
              try {
                if (!context.mounted) return;
                
                // 전역 프로바이더의 endPreview 호출 (기존 로직)
                final videoPreviewNotifier = ref.read(videoPreviewProvider.notifier);
                await videoPreviewNotifier.endPreview();
                
                if (context.mounted) Navigator.of(context).pop();
              } catch (e) {
                print('뒤로가기 버튼 처리 중 오류: $e');
                if (context.mounted) Navigator.of(context).pop();
              }
            },
          ),
        ),
        body: Stack(
          children: [
            // 비디오 콘텐츠 영역
            Builder(
              builder: (context) {
                // ViewModel 상태에 따라 UI 분기
                if (viewModelState.isLoading) {
                  return const Center(child: CircularProgressIndicator(color: Colors.white));
                }
                
                if (viewModelState.isInitialized && viewModelState.controller != null) {
                  final controller = viewModelState.controller!;
                  final currentAttempt = viewModelState.attempt;
                  
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: screenSize.width,
                        color: Colors.black,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            // 비디오 및 재생/일시정지 버튼
                            GestureDetector(
                              onTap: viewModel.togglePlayback,
                              child: Builder(
                                builder: (context) {
                                  if (!controller.value.isInitialized) {
                                    return const Center(child: CircularProgressIndicator(color: Colors.white));
                                  }
                                  
                                  final videoWidth = controller.value.size.width;
                                  final videoHeight = controller.value.size.height;
                                  final aspectRatio = videoWidth > 0 && videoHeight > 0 ? videoWidth / videoHeight : 16/9;
                                  final width = screenSize.width;
                                  
                                  double height = width * (16.0/9.0);
                                  if (currentAttempt.originalAspectRatio == '1:1' && currentAttempt.isCropped) {
                                    height = width;
                                  } else if (currentAttempt.originalAspectRatio == '4:5' && currentAttempt.isCropped) {
                                    height = width * (5.0/4.0);
                                  }

                                  return Container(
                                    width: width,
                                    height: height,
                                    color: Colors.black,
                                    child: Stack(
                                      children: [
                                        ...viewModel.platformImplementation.buildVideoOverlay(
                                          controller, 
                                          aspectRatio, 
                                          width, 
                                          videoWidth, 
                                          videoHeight, 
                                          currentAttempt
                                        ),
                                        ValueListenableBuilder(
                                          valueListenable: controller,
                                          builder: (context, value, child) {
                                            if (!value.isPlaying) {
                                              return Center(
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: Colors.black.withOpacity(0.5),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  padding: const EdgeInsets.all(12),
                                                  child: const Icon(Icons.play_arrow, color: Colors.white, size: 40),
                                                ),
                                              );
                                            }
                                            return const SizedBox.shrink();
                                          },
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
                
                // 오류 상태 표시
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('비디오 로딩 실패', style: TextStyle(color: Colors.white)),
                      const SizedBox(height: 8),
                      if (viewModelState.error != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text(
                            viewModelState.error!, 
                            style: const TextStyle(color: Colors.white70), 
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            
            // 비디오 컨트롤 오버레이
            if (viewModelState.isInitialized && viewModelState.controller != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 25,
                child: _buildVideoControlsOverlay(ref, viewModelState.controller!, viewModel),
              ),
          ],
        ),
      ),
    );
  }
  
  // 비디오 컨트롤 위젯 (기존과 동일, _buildVideoControlsOverlay에서 ViewModel 사용)
  Widget _buildVideoControlsOverlay(
    WidgetRef ref, 
    VideoPlayerController controller, 
    VideoPreviewViewModel viewModel
  ) {
    return viewModel.platformImplementation.buildVideoControls(
      controller,
      viewModel.togglePlayback, 
      viewModel.seekTo,       
    );
  }
}
