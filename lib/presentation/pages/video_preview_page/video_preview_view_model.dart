import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:weclimb_revive/domain/usecase/gallery/gallery_usecase.dart';
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_factory.dart';
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_platform_interface.dart';
import 'package:weclimb_revive/core/dicontainer/dicontainer.dart'; // 경로 수정
import 'package:weclimb_revive/presentation/providers/video_preview_provider.dart'; // 전역 미리보기 상태 프로바이더

// ViewModel의 상태를 정의하는 클래스
@immutable
class VideoPreviewModelState {
  final bool isLoading;
  final bool isInitialized;
  final VideoPlayerController? controller;
  final String? error;
  final Attempt attempt;

  const VideoPreviewModelState({
    required this.isLoading,
    required this.isInitialized,
    this.controller,
    this.error,
    required this.attempt,
  });

  // 초기 상태
  factory VideoPreviewModelState.initial(Attempt initialAttempt) =>
      VideoPreviewModelState(
        isLoading: true,
        isInitialized: false,
        controller: null,
        error: null,
        attempt: initialAttempt,
      );

  // 상태 복사 메서드
  VideoPreviewModelState copyWith({
    bool? isLoading,
    bool? isInitialized,
    VideoPlayerController? controller,
    String? error,
    Attempt? attempt,
    bool clearError = false,
  }) {
    return VideoPreviewModelState(
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
      controller: controller ?? this.controller,
      error: clearError ? null : error ?? this.error,
      attempt: attempt ?? this.attempt,
    );
  }
}

// ViewModel 클래스 (StateNotifier)
class VideoPreviewViewModel extends StateNotifier<VideoPreviewModelState> {
  final VideoPreviewPlatformInterface _platformImplementation;
  final GalleryUsecase _galleryUsecase;
  final Ref _ref; // Ref 타입 사용
  final String _initialVideoPath;

  VideoPreviewViewModel(
    this._ref, // Ref 주입
    Attempt initialAttempt, 
    this._initialVideoPath,
  ) : _platformImplementation = VideoPreviewFactory.create(),
        _galleryUsecase = _ref.read(galleryUsecaseProvider), // ref.read 사용
        super(VideoPreviewModelState.initial(initialAttempt)) {
    _initializeVideoPlayer(_initialVideoPath, initialAttempt);
  }
  
  // 비디오 플레이어 초기화 로직
  Future<void> _initializeVideoPlayer(String videoPath, Attempt currentAttempt) async {
    if (state.isLoading) {
      print('ViewModel: 이미 초기화 진행 중');
      // return; // 중복 초기화 방지 (필요에 따라 주석 해제)
    }
    state = state.copyWith(isLoading: true, isInitialized: false, error: null, clearError: true);

    try {
      String videoPathToUse = (currentAttempt.isCropped && 
                               currentAttempt.croppedVideoPath != null &&
                               currentAttempt.croppedVideoPath!.isNotEmpty) 
                               ? currentAttempt.croppedVideoPath! 
                               : videoPath;
      
      print('ViewModel: 사용할 비디오 경로: $videoPathToUse (원본: $videoPath)');
      
      File videoFile = File(videoPathToUse);
      if (!await videoFile.exists()) {
        print('ViewModel: 비디오 파일 없음: $videoPathToUse');
        // 대체 파일 또는 갤러리 로직 (기존 _initializeVideoPlayer 내용 참고)
        // ... (생략)
         if (currentAttempt.assetId != null) {
            print('ViewModel: 갤러리 파일 시도 (assetId: ${currentAttempt.assetId})');
            // 갤러리 로직 추가 필요
         }
        throw Exception('비디오 파일을 찾을 수 없습니다: $videoPathToUse');
      }

      print('ViewModel: 비디오 파일 확인: $videoPathToUse');

      // 이전 컨트롤러 해제 (재시도 등의 경우)
      if (state.controller != null) {
        await _platformImplementation.disposeVideoPlayer(state.controller!); 
      }
      
      final newController = await _platformImplementation.createVideoPlayerController(videoPathToUse);
      await _platformImplementation.initializeVideoPlayer(newController);
      
      // 마운트 상태 확인 (ViewModel에서는 직접 확인 불가, 호출 측에서 관리)
      state = state.copyWith(
        isLoading: false, 
        isInitialized: true, 
        controller: newController, 
        attempt: currentAttempt, // 시도 정보 업데이트
      );
      print('ViewModel: 비디오 플레이어 초기화 성공');

    } catch (e) {
      print('ViewModel: 비디오 컨트롤러 초기화 실패: $e');
      if (e is TimeoutException) {
        state = state.copyWith(isLoading: false, isInitialized: false, error: '비디오 로딩 시간 초과');
      } else {
        state = state.copyWith(isLoading: false, isInitialized: false, error: '비디오 로딩 실패: ${e.toString()}');
      }
      // 자동 재시도 로직 호출
      _retryWithLatestVideo(); 
    }
  }

  // 최신 비디오로 재시도
  Future<void> _retryWithLatestVideo() async {
    print('ViewModel: 갤러리 최신 비디오 재시도');
    state = state.copyWith(isLoading: true, error: null, clearError: true);
    
    try {
      final latestVideoResult = await _galleryUsecase.getLatestVideoFromGallery();
      
      if (latestVideoResult == null || latestVideoResult['path'] == null) {
        print('ViewModel: 최신 비디오 찾기 실패');
        state = state.copyWith(isLoading: false, error: '갤러리에서 최신 비디오를 찾을 수 없습니다.');
        return;
      }
      
      final newVideoPath = latestVideoResult['path']!;
      final newAssetId = latestVideoResult['assetId'];
      print('ViewModel: 갤러리 최신 비디오 찾음: $newVideoPath');
      
      final updatedAttempt = state.attempt.copyWith(
        videoPath: newVideoPath,
        assetId: newAssetId,
        // 갤러리에서 가져왔으므로 isCropped는 상황에 맞게 판단 필요 (여기선 false로 가정)
        isCropped: false, 
        croppedVideoPath: null,
      );
      
      // 전역 프로바이더 업데이트 (선택적, 필요시)
      // _ref(videoPreviewProvider.notifier).startPreview(newVideoPath, updatedAttempt);
      
      // 새 정보로 다시 초기화
      await _initializeVideoPlayer(newVideoPath, updatedAttempt);
      
    } catch (e) {
      print('ViewModel: 최신 비디오 재시도 중 오류: $e');
      state = state.copyWith(isLoading: false, error: '최신 비디오 로딩 중 오류 발생');
    }
  }
  
  // 재생/일시정지 토글
  void togglePlayback() {
    if (state.controller != null && state.isInitialized) {
      _platformImplementation.togglePlayPause(state.controller!);
      // notifyListeners() 대신 StateNotifier가 상태 변경 감지
      // 상태 변경을 명시적으로 알릴 필요는 없음 (VideoPlayerController의 ValueNotifier 덕분)
    }
  }
  
  // 특정 위치로 이동
  void seekTo(Duration position) {
    if (state.controller != null && state.isInitialized) {
      _platformImplementation.seekTo(state.controller!, position);
    }
  }
  
  // 플랫폼 구현체 가져오기 (View에서 사용)
  VideoPreviewPlatformInterface get platformImplementation => _platformImplementation;

  // ViewModel 소멸 시 리소스 정리
  @override
  void dispose() {
    print('ViewModel: dispose 호출');
    if (state.controller != null) {
      _platformImplementation.disposeVideoPlayer(state.controller!); 
      print('ViewModel: 비디오 컨트롤러 해제 완료');
    }
    super.dispose();
  }
}

// ViewModel을 위한 Provider 정의
// .autoDispose를 사용하여 화면이 사라질 때 ViewModel도 자동으로 파괴되도록 설정
final videoPreviewViewModelProvider = StateNotifierProvider.autoDispose
    .family<VideoPreviewViewModel, VideoPreviewModelState, Attempt>(
      (ref, initialAttempt) {
        // .family를 사용하여 초기 Attempt 객체를 ViewModel에 전달
        // 초기 비디오 경로는 initialAttempt에서 가져옴
        final initialVideoPath = initialAttempt.videoPath;
        return VideoPreviewViewModel(ref, initialAttempt, initialVideoPath); // ref 전달
      },
    ); 