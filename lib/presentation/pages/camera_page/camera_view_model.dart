import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:weclimbRevive/domain/entity/attempt.dart';
import 'package:weclimbRevive/domain/entity/boulder_problem.dart';
import 'package:weclimbRevive/domain/usecase/camera/camera_usecase.dart';
import 'package:weclimbRevive/domain/usecase/permission/permission_usecase.dart';
import 'package:weclimbRevive/domain/usecase/gallery/gallery_usecase.dart';
import 'package:weclimbRevive/domain/usecase/video/video_processor_usecase.dart';
import 'package:weclimbRevive/core/constants/app_constants.dart';
import 'package:path_provider/path_provider.dart';
import 'package:weclimbRevive/domain/entity/climbing_gym.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimbRevive/data/data_source/camera/camera_datasource.dart';

class CameraViewModel extends ChangeNotifier {
  final CameraUsecase _cameraUsecase;
  final GalleryUsecase _galleryUsecase;
  final PermissionUsecase _permissionUsecase;
  final VideoProcessorUsecase _videoProcessorUsecase;

  bool _isRecording = false;
  bool _hasPermission = false;
  final List<BoulderProblem> _problems = [];
  final List<Attempt> _unassignedAttempts = [];
  String _currentDifficulty = AppConstants.defaultDifficulty;
  String _currentHoldColor = AppConstants.defaultHoldColor;
  ClimbingGym? _selectedGym;
  BoulderProblem? _currentProblem;

  // 카메라 비율 관련 프로퍼티
  String _currentAspectRatio = AppConstants.defaultAspectRatio;
  double _currentZoom = 1.0;
  double _minZoom = 1.0;
  double _maxZoom = 5.0;

  // 새 문제 생성 여부를 결정하는 플래그
  bool _shouldCreateNewProblem = true;

  Future<void>? _initializeControllerFuture;

  // 초기화 상태 추적
  bool _isInitializing = false;
  bool _isInitialized = false;
  bool _isDisposed = false;

  // 녹화 타이머 관련 변수 (View에서 이동)
  int _recordingSeconds = 0;
  Timer? _recordingTimer;

  // 상태 관련 변수들
  bool _isCroppingVideo = false; // 비디오 크롭 진행 중 상태

  CameraViewModel({
    required CameraUsecase cameraUsecase,
    required GalleryUsecase galleryUsecase,
    required PermissionUsecase permissionUsecase,
    required VideoProcessorUsecase videoProcessorUsecase,
  }) : _cameraUsecase = cameraUsecase,
       _galleryUsecase = galleryUsecase,
       _permissionUsecase = permissionUsecase,
       _videoProcessorUsecase = videoProcessorUsecase;

  // Getters
  bool get isRecording => _isRecording;
  bool get hasPermission => _hasPermission;
  List<BoulderProblem> get problems => _problems;
  List<Attempt> get unassignedAttempts => _unassignedAttempts;
  String get currentDifficulty => _currentDifficulty;
  String get currentHoldColor => _currentHoldColor;
  bool get shouldCreateNewProblem => _shouldCreateNewProblem;
  CameraController get controller => _cameraUsecase.controller;
  Future<void>? get initializeControllerFuture =>
      _initializeControllerFuture;
  ClimbingGym? get selectedGym => _selectedGym;
  BoulderProblem? get currentProblem {
    return _problems.isNotEmpty && !_shouldCreateNewProblem ? _problems.first : null;
  }

  // 카메라 비율 변경 중인지 여부
  bool get isChangingAspectRatio =>
      _cameraUsecase.isChangingAspectRatio;

  // 카메라 비율 관련 getter
  String get currentAspectRatio => _currentAspectRatio;
  List<String> get availableAspectRatios => AppConstants.aspectRatios;

  // 비율에 따른 AspectRatio 값 반환
  double get aspectRatioValue {
    switch (_currentAspectRatio) {
      case '16:9':
        return 9 / 16;
      case '1:1':
        return 1.0;
      default:
        return 9 / 16;
    }
  }

  // 녹화 타이머 관련 getter 추가
  int get recordingSeconds => _recordingSeconds;

  // 기본값 사용 여부 확인 - 난이도나 홀드 색상 중 하나라도 기본값이면 true
  bool get isUsingDefaultSettings =>
      _currentDifficulty == AppConstants.defaultDifficulty ||
      _currentHoldColor == AppConstants.defaultHoldColor;

  bool get isInitialized => _isInitialized;

  // 선택된 암장의 난이도 색상 가져오기
  String? getCurrentGradeColor() {
    if (_selectedGym == null) {
      return null;
    }
    final color = _selectedGym!.getGradeColor(_currentDifficulty);
    return color;
  }

  // 암장 선택
  void selectGym(ClimbingGym gym) {
    _selectedGym = gym.copyWith(selectedTime: DateTime.now());
    notifyListeners();
  }

  // 초기화
  Future<void> initialize() async {
    if (_isInitializing || _isInitialized) {
      return _initializeControllerFuture;
    }

    _isInitializing = true;
    notifyListeners();

    try {
      // 1. 권한 요청
      _hasPermission = await _permissionUsecase.requestPermissions();

      if (!_hasPermission) {
        throw Exception('카메라 또는 저장소 권한이 거부되었습니다.');
      }

      // 2. 임시 파일 정리
      await _galleryUsecase.cleanupTemporaryFiles();

      // 3. 카메라 초기화
      _initializeControllerFuture = _cameraUsecase.initialize();
      await _initializeControllerFuture;

      // 4. 최소/최대 줌 레벨 가져오기
      try {
        _minZoom = await controller.getMinZoomLevel();
        _maxZoom = await controller.getMaxZoomLevel();
        _currentZoom = _minZoom;
      } catch (e) {
        // 기본값 사용
        _minZoom = 1.0;
        _maxZoom = 5.0;
        _currentZoom = 1.0;
      }

      // 5. 설정 초기화
      resetSettings();

      _isInitialized = true;
      _isInitializing = false;
      notifyListeners();
    } catch (e) {
      _isInitialized = false;
      _isInitializing = false;
      notifyListeners();
      rethrow;
    }
  }

  // 설정 초기화
  void resetSettings() {
    _currentDifficulty = AppConstants.defaultDifficulty;
    _currentHoldColor = AppConstants.defaultHoldColor;
    _shouldCreateNewProblem = true;
    notifyListeners();
  }

  // 홀드색만 초기화
  void resetHoldColor() {
    _currentHoldColor = AppConstants.defaultHoldColor;
    notifyListeners();
  }

  // 새 문제 설정 변경
  void setShouldCreateNewProblem(bool value) {
    _shouldCreateNewProblem = value;
    notifyListeners();
  }

  // 난이도 설정
  void setDifficulty(String difficulty) {
    if (_currentDifficulty != difficulty) {
      _currentDifficulty = difficulty;
      notifyListeners();
    }
  }

  // 홀드 색상 설정
  void setHoldColor(String color) {
    if (_currentHoldColor != color) {
      _currentHoldColor = color;
      notifyListeners();
    }
  }

  // 촬영 타이머 시작 (View에서 이동)
  void startRecordingTimer() {
    _recordingSeconds = 0;
    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _recordingSeconds++;
      notifyListeners();
    });
  }

  // 촬영 타이머 정지 (View에서 이동)
  void stopRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _recordingSeconds = 0;
    notifyListeners();
  }

  // 녹화 상태 변경 감지 및 타이머 처리 (View에서 이동)
  void checkRecordingStatus() {
    if (_isRecording && _recordingTimer == null) {
      startRecordingTimer();
    } else if (!_isRecording && _recordingTimer != null) {
      stopRecordingTimer();
    }
  }

  // 녹화 시작
  Future<void> startRecording() async {
    if (_isRecording || !_isInitialized) return;
    try {
      await _cameraUsecase.startRecording();
      _isRecording = true;
      _startRecordingTimer(); // 녹화 시작 시 타이머도 시작
      notifyListeners();
    } catch (e) {
      print('Error starting recording: $e');
      rethrow;
    }
  }

  // 녹화 중지
  Future<void> stopRecording() async {
    if (!_isRecording) return;

    try {
      final result = await _cameraUsecase.stopRecording();
      _isRecording = false;
      _stopRecordingTimer(); // 녹화 중지 시 타이머도 중지
      
      // 카메라에서 받은 원본 비디오 경로 (임시 저장소)
      final originalVideoPath = result.videoPath;
      
      // Attempt 생성 - 일단 원본 비디오로 생성
      final attempt = Attempt(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        videoPath: originalVideoPath,
        thumbnailPath: null, // 썸네일은 후처리로 설정
        createdAt: DateTime.now(),
      );

      // 문제 생성 또는 시도 추가 로직
      if (_shouldCreateNewProblem) {
        // 새 문제 생성
        final problem = BoulderProblem(
          uid: DateTime.now().millisecondsSinceEpoch.toString(),
          gymName: '${_problems.length + 1}번 문제',
          grade: _currentDifficulty,
          hold: _currentHoldColor,
          tryTimes: 1,
          date: DateTime.now(),
          finish: false,
          attempts: [attempt],
        );

        // 문제 목록에 추가
        _problems.insert(0, problem);

        // 새 문제 생성 후 플래그 비활성화
        _shouldCreateNewProblem = false;
      } else if (_problems.isNotEmpty) {
        // 기존 문제에 시도 추가
        final problem = _problems.first;
        
        final updatedProblem = problem.copyWith(
          tryTimes: problem.tryTimes + 1,
          attempts: [...problem.attempts, attempt],
        );
        _problems[0] = updatedProblem;
      } else {
        // 첫 번째 문제 생성
        final problem = BoulderProblem(
          uid: DateTime.now().millisecondsSinceEpoch.toString(),
          gymName: '1번 문제',
          grade: _currentDifficulty,
          hold: _currentHoldColor,
          tryTimes: 1,
          date: DateTime.now(),
          finish: false,
          attempts: [attempt],
        );

        _problems.add(problem);
      }
      
      // 즉시 UI 업데이트하여 다음 화면으로 넘어갈 수 있도록 함
      notifyListeners();

      // 백그라운드에서 비디오 후처리 시작 (1:1 비율일 때만)
      if (_currentAspectRatio == '1:1') {
        _isCroppingVideo = true;
        notifyListeners(); // 크롭 상태 업데이트
        
        // 별도 Future로 분리하여 UI 차단 방지
        _processVideoInBackground(
          originalVideoPath: originalVideoPath,
          attemptId: attempt.id,
        );
      } else {
        // 1:1이 아닌 경우 갤러리 저장만 진행
        _saveToGalleryInBackground(originalVideoPath, attempt.id);
      }
    } catch (e) {
      _isRecording = false;
      print('Error stopping recording: $e');
      notifyListeners();
      rethrow;
    }
  }

  // 별도 백그라운드 작업으로 비디오 처리 (UI 차단 방지)
  Future<void> _processVideoInBackground({
    required String originalVideoPath,
    required String attemptId,
  }) async {
    try {
      // 카메라 미리보기에서 설정된 Alignment 값 사용
      final cropAlignment = const Alignment(0, 0);
      
      // 비디오 크롭 처리
      final croppedPath = await _videoProcessorUsecase.cropVideoToAspectRatio(
        originalVideoPath,
        _currentAspectRatio,  // String 타입 전달
        cropAlignment,
      );
      
      // 크롭된 파일이 존재하고 크기가 0이 아닌지 확인
      final croppedFile = File(croppedPath);
      String processedVideoPath = originalVideoPath;
      if (croppedFile.existsSync() && await croppedFile.length() > 0) {
        // 원본과 다른 경로인지 확인 (실제로 크롭된 것인지 확인)
        if (croppedPath != originalVideoPath) {
          processedVideoPath = croppedPath;
        }
      }
      
      // 갤러리 저장 처리
      _saveToGalleryInBackground(processedVideoPath, attemptId);
    } catch (e) {
      print('비디오 크롭 처리 오류: $e');
      // 오류 발생시 원본 비디오 사용하여 갤러리 저장
      _saveToGalleryInBackground(originalVideoPath, attemptId);
    }
  }
  
  // 갤러리 저장 및 썸네일 처리
  Future<void> _saveToGalleryInBackground(String videoPath, String attemptId) async {
    try {
      // 갤러리에 저장
      final savedResult = await _galleryUsecase.saveVideoToGallery(videoPath);
      final savedVideoPath = savedResult['path'];
      final assetId = savedResult['assetId'];
      
      if (savedVideoPath == null) {
        throw Exception('비디오 갤러리 저장 실패');
      }
      
      // 썸네일 생성 및 처리
      String? thumbnailPath;
      try {
        // 썸네일 생성
        final tempThumbnail = await _galleryUsecase.generateThumbnail(savedVideoPath);
        
        // 썸네일 파일 확인
        if (tempThumbnail != null && tempThumbnail.isNotEmpty) {
          final thumbnailFile = File(tempThumbnail);
          if (thumbnailFile.existsSync() && await thumbnailFile.length() > 0) {
            // 1:1 비율에서만 크롭 시도
            if (_currentAspectRatio == '1:1') {
              try {
                final cropAlignment = const Alignment(0, -0.15);
                
                final tempDir = await getTemporaryDirectory();
                final backupPath = '${tempDir.path}/backup_thumb_${DateTime.now().millisecondsSinceEpoch}.jpg';
                
                // 안전하게 백업 생성
                await thumbnailFile.copy(backupPath);
                
                // 크롭 시도
                final croppedResult = await _videoProcessorUsecase.cropThumbnailToAspectRatio(
                  tempThumbnail,
                  _currentAspectRatio,
                  cropAlignment,
                );
                
                // 결과 파일 검증
                final resultFile = File(croppedResult);
                if (resultFile.existsSync() && await resultFile.length() > 0) {
                  thumbnailPath = croppedResult;
                } else if (File(backupPath).existsSync()) {
                  thumbnailPath = backupPath;
                } else {
                  thumbnailPath = tempThumbnail;
                }
              } catch (e) {
                thumbnailPath = tempThumbnail;
              }
            } else {
              // 1:1이 아닌 경우 크롭 없이 사용
              thumbnailPath = tempThumbnail;
            }
          }
        }
      } catch (e) {
        // 썸네일 없이 진행
      }
      
      // 문제 목록에서 해당 Attempt 찾아 업데이트
      _updateAttemptInfo(attemptId, savedVideoPath, thumbnailPath, assetId);
      
      // 임시 파일 정리
      await _galleryUsecase.cleanupTemporaryFiles();
      
    } catch (e) {
      print('비디오 갤러리 저장 오류: $e');
    } finally {
      _isCroppingVideo = false;
      notifyListeners(); // 처리 완료 상태 업데이트
    }
  }
  
  // 특정 Attempt 정보 업데이트
  void _updateAttemptInfo(String attemptId, String videoPath, String? thumbnailPath, String? assetId) {
    // 모든 문제 순회
    for (int i = 0; i < _problems.length; i++) {
      final problem = _problems[i];
      
      // 해당 문제의 모든 시도 순회
      for (int j = 0; j < problem.attempts.length; j++) {
        final attempt = problem.attempts[j];
        
        // ID로 일치하는 Attempt 찾기
        if (attempt.id == attemptId) {
          // 업데이트된 Attempt 생성
          final updatedAttempt = attempt.copyWith(
            videoPath: videoPath,
            thumbnailPath: thumbnailPath,
            assetId: assetId,
          );
          
          // 기존 Attempt 목록에서 업데이트된 것으로 교체
          final updatedAttempts = List<Attempt>.from(problem.attempts);
          updatedAttempts[j] = updatedAttempt;
          
          // 문제 업데이트
          final updatedProblem = problem.copyWith(
            attempts: updatedAttempts,
          );
          
          // 문제 목록 업데이트
          _problems[i] = updatedProblem;
          
          // 찾았으니 상태 업데이트 후 종료
          notifyListeners();
          return;
        }
      }
    }
  }

  // 크롭 진행 중인지 확인하는 getter
  bool get isCroppingVideo => _isCroppingVideo;

  // 카메라 미리보기 일시정지
  Future<void> pauseCamera() async {
    await _cameraUsecase.pausePreview();
  }

  // 카메라 미리보기 재개
  Future<void> resumeCamera() async {
    await _cameraUsecase.resumePreview();
  }

  // 문제에 시도 추가
  void addAttemptToExistingProblem(String problemId) {
    if (_unassignedAttempts.isEmpty) return;

    final problemIndex = _problems.indexWhere(
      (p) => p.uid == problemId,
    );
    if (problemIndex == -1) return;

    final problem = _problems[problemIndex];
    final updatedProblem = problem.copyWith(
      attempts: [...problem.attempts, _unassignedAttempts.first],
    );

    _problems[problemIndex] = updatedProblem;
    _unassignedAttempts.removeAt(0);
    notifyListeners();
  }

  // 새 문제 생성
  void createNewProblem(String name, {bool isCompleted = false}) {
    if (_unassignedAttempts.isEmpty) return;

    final problem = BoulderProblem(
      uid: DateTime.now().millisecondsSinceEpoch.toString(),
      gymName: name,
      grade: _currentDifficulty,
      hold: _currentHoldColor,
      tryTimes: 1,
      date: DateTime.now(),
      finish: isCompleted,
      attempts: [_unassignedAttempts.first],
    );

    _problems.insert(0, problem);
    _unassignedAttempts.removeAt(0);

    // 문제 생성 후 홀드색만 초기화
    resetHoldColor();

    // 메모리 최적화 - 임시 파일 정리
    _galleryUsecase.cleanupTemporaryFiles();

    notifyListeners();
  }

  // 완등 처리
  Future<bool> markAsCompleted({int? satisfaction}) async {
    if (_problems.isEmpty) {
      return false;
    }

    try {
      // 가장 최근 문제 가져오기
      final problemIndex = 0; // 가장 최근에 추가된 문제
      final problem = _problems[problemIndex];

      // 이미 완등된 문제인지 확인
      if (problem.finish) {
        return false;
      }

      // 만족도가 null이거나 0보다 작은 경우 처리
      if (satisfaction == null || satisfaction < 0) {
        return false;
      }

      // 완등 상태로 업데이트
      final updatedProblem = problem.copyWith(
        finish: true,
        satisfaction: satisfaction,
      );
      _problems[problemIndex] = updatedProblem;

      // 다음 촬영을 위해 새 문제 생성 플래그 활성화
      _shouldCreateNewProblem = true;

      // 홀드색만 초기화
      resetHoldColor();

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  // 패스 처리
  Future<bool> markAsPassed() async {
    if (_problems.isEmpty) {
      return false;
    }

    try {
      // 가장 최근 문제 가져오기
      final problemIndex = 0; // 가장 최근에 추가된 문제
      final problem = _problems[problemIndex];

      // 이미 완등된 문제인지 확인
      if (problem.finish) {
        return false;
      }

      // 패스 상태로 업데이트 (만족도를 null로 설정)
      final updatedProblem = problem.copyWith(
        finish: true,
        satisfaction: null,  // 패스한 문제는 만족도를 null로 설정
      );
      _problems[problemIndex] = updatedProblem;

      // 다음 촬영을 위해 새 문제 생성 플래그 활성화
      _shouldCreateNewProblem = true;

      // 홀드색만 초기화
      resetHoldColor();

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  // 문제 다시 시도하기
  void retryProblem(BoulderProblem problem) {
    // 기존 문제를 삭제
    _problems.removeWhere((p) => p.uid == problem.uid);
    
    // 새로운 문제 생성 (기존 시도 정보 유지)
    final newProblem = BoulderProblem(
      uid: DateTime.now().millisecondsSinceEpoch.toString(),  // 새로운 ID 부여
      gymName: problem.gymName,
      grade: problem.grade,
      hold: problem.hold,
      tryTimes: problem.tryTimes,
      date: DateTime.now(),
      finish: false,
      satisfaction: null,
      attempts: problem.attempts,  // 기존 시도 정보 유지
    );
    
    // 새 문제를 리스트의 맨 앞에 추가
    _problems.insert(0, newProblem);
    
    // 새 문제 생성 플래그 비활성화
    _shouldCreateNewProblem = false;
    
    // 난이도와 홀드색 설정
    _currentDifficulty = problem.grade;
    _currentHoldColor = problem.hold;
    
    notifyListeners();
  }

  // 카메라 비율 변경
  Future<void> setAspectRatio(String ratio) async {
    if (ratio == _currentAspectRatio) {
      return;
    }

    try {
      _currentAspectRatio = ratio;
      
      double aspectRatioValue;
      switch (ratio) {
        case '16:9':
          aspectRatioValue = 9 / 16;
          break;
        case '1:1':
          aspectRatioValue = 1.0;
          break;
        default:
          aspectRatioValue = 9 / 16;
      }
      
      // UI 레벨에서만 비율 변경 처리
      await _cameraUsecase.setAspectRatio(aspectRatioValue);
      notifyListeners();
    } catch (e) {
      // 오류 처리 (더 단순화됨)
      _currentAspectRatio = AppConstants.defaultAspectRatio;
      notifyListeners();
    }
  }

  // Zoom 관련 getter
  double get currentZoom => _currentZoom;
  double get minZoom => _minZoom;
  double get maxZoom => _maxZoom;

  // 줌 레벨 설정
  Future<void> setZoomLevel(double zoom) async {
    if (zoom < _minZoom) zoom = _minZoom;
    if (zoom > _maxZoom) zoom = _maxZoom;

    try {
      await controller.setZoomLevel(zoom);
      _currentZoom = zoom;
      notifyListeners();
    } catch (e) {
      // 오류 무시
    }
  }

  /// 녹화 타이머 시작
  void _startRecordingTimer() {
    _recordingSeconds = 0;
    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _recordingSeconds++;
      notifyListeners();
    });
  }

  /// 녹화 타이머 정지
  void _stopRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _recordingSeconds = 0;
  }

  // 자원 해제
  @override
  void dispose() {
    // 타이머 해제
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _recordingSeconds = 0;
    
    // 카메라 컨트롤러 해제
    _cameraUsecase.dispose();
    
    // 임시 파일 정리
    _cleanupResources();
    
    // 캐시 정리
    _galleryUsecase.clearCache();
    
    super.dispose();
  }
  
  // 임시 파일 및 리소스 정리를 위한 메서드
  Future<void> _cleanupResources() async {
    try {
      // 갤러리 임시 파일 정리
      await _galleryUsecase.cleanupTemporaryFiles();
      
      // 메모리에 로드된 큰 객체 참조 해제
      _problems.clear();
      _currentProblem = null;
      _shouldCreateNewProblem = true;
      
      // 이미지 캐시 정리
      PaintingBinding.instance.imageCache.clear();
      
    } catch (e) {
      // 정리 실패 시에도 계속 진행
    }
  }
} 