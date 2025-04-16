import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'package:weclimb_revive/domain/entity/attempt.dart';

// 현재 보고 있는 비디오 정보를 관리하는 상태 클래스
class VideoPreviewState {
  final String? activeVideoPath; // 현재 보고 있는 비디오 경로
  final Attempt? attempt; // 현재 보고 있는 시도 정보
  final bool isPreviewActive; // 미리보기 화면이 활성화되어 있는지 여부

  VideoPreviewState({
    this.activeVideoPath,
    this.attempt,
    this.isPreviewActive = false,
  });

  // 복사 메서드
  VideoPreviewState copyWith({
    String? activeVideoPath,
    Attempt? attempt,
    bool? isPreviewActive,
  }) {
    return VideoPreviewState(
      activeVideoPath: activeVideoPath ?? this.activeVideoPath,
      attempt: attempt ?? this.attempt,
      isPreviewActive: isPreviewActive ?? this.isPreviewActive,
    );
  }
}

// 현재 활성화된 비디오 파일 경로를 추적하는 전역 변수 (파일 보호용)
List<String> _activeVideoPaths = [];

// VideoPreviewState를 관리하는 StateNotifier
class VideoPreviewNotifier extends StateNotifier<VideoPreviewState> {
  VideoPreviewNotifier() : super(VideoPreviewState());

  // 미리보기 시작 - 비디오 경로와 시도 정보 설정
  void startPreview(String videoPath, Attempt attempt) {
    // 전역 보호 목록에 추가
    if (!_activeVideoPaths.contains(videoPath)) {
      _activeVideoPaths.add(videoPath);
    }
    
    // 크롭된 파일이 있으면 함께 보호
    if (attempt.isCropped && attempt.croppedVideoPath != null) {
      if (!_activeVideoPaths.contains(attempt.croppedVideoPath!)) {
        _activeVideoPaths.add(attempt.croppedVideoPath!);
      }
    }
    
    state = state.copyWith(
      activeVideoPath: videoPath,
      attempt: attempt,
      isPreviewActive: true,
    );
    print('비디오 미리보기 시작: $videoPath');
    print('현재 보호 중인 비디오 파일: $_activeVideoPaths');
  }

  // 미리보기 종료 - 원본 비디오 파일 삭제 여부 확인 및 처리
  Future<void> endPreview() async {
    final currentState = state;
    
    // 현재 상태 로깅
    print('미리보기 종료 처리 시작');
    print('활성화 상태: ${currentState.isPreviewActive}');
    print('현재 파일 경로: ${currentState.activeVideoPath}');
    print('현재 보호 파일 목록: $_activeVideoPaths');
    
    // 전역 보호 목록에서 먼저 현재 파일 제거
    if (currentState.activeVideoPath != null) {
      _activeVideoPaths.remove(currentState.activeVideoPath);
    }
    
    // 미리보기가 활성화되어 있고, 시도 정보가 있는 경우
    if (currentState.isPreviewActive && 
        currentState.attempt != null && 
        currentState.activeVideoPath != null) {
      
      final attempt = currentState.attempt!;
      final originalVideoPath = currentState.activeVideoPath!;
      
      print('미리보기 종료 처리: ${originalVideoPath}');
      print('isCropped: ${attempt.isCropped}');
      print('croppedVideoPath: ${attempt.croppedVideoPath}');
      
      // 크롭된 비디오가 있으면 보호 목록에서 제거
      if (attempt.croppedVideoPath != null) {
        _activeVideoPaths.remove(attempt.croppedVideoPath);
      }
      
      // 크롭 완료되고 크롭된 경로가 있으며, 현재 보고 있는 영상이 원본인 경우에만 삭제
      if (attempt.isCropped && 
          attempt.croppedVideoPath != null && 
          attempt.croppedVideoPath != originalVideoPath) {
        
        try {
          // 원본 파일이 존재하는지 다시 한번 확인
          final originalFile = File(originalVideoPath);
          
          // 갤러리에 저장된 파일이 있는지 확인 (크롭된 파일 또는 원본)
          final hasGalleryFile = attempt.croppedVideoPath != null && 
                               File(attempt.croppedVideoPath!).existsSync();
          
          // 갤러리 파일이 있고 원본 파일도 존재하는 경우만 삭제
          if (hasGalleryFile && await originalFile.exists()) {
            await originalFile.delete();
            print('미리보기 종료 후 원본 파일 삭제 성공: $originalVideoPath');
          } else if (!await originalFile.exists()) {
            print('원본 파일이 이미 존재하지 않음: $originalVideoPath');
          } else {
            print('안전을 위해 원본 파일 유지: $originalVideoPath (갤러리 파일 없음)');
          }
        } catch (e) {
          print('원본 파일 삭제 오류: $originalVideoPath, $e');
        }
      }
    }
    
    // 상태 초기화
    state = VideoPreviewState();
    print('비디오 미리보기 종료');
    print('남은 보호 중인 비디오 파일: $_activeVideoPaths');
  }
  
  // 현재 활성화된 비디오 파일을 체크하는 메서드
  static bool isFileProtected(String filePath) {
    return _activeVideoPaths.contains(filePath);
  }
  
  // 디버그 용 로그 출력
  void logCurrentState() {
    print('현재 미리보기 상태: 활성화=${state.isPreviewActive}, 경로=${state.activeVideoPath}');
    print('현재 보호 중인 비디오 파일: $_activeVideoPaths');
  }
}

// Provider 정의
final videoPreviewProvider = StateNotifierProvider<VideoPreviewNotifier, VideoPreviewState>((ref) {
  return VideoPreviewNotifier();
}); 