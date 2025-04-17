import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/usecase/camera/camera_usecase.dart';
import 'package:weclimb_revive/domain/usecase/permission/permission_usecase.dart';
import 'package:weclimb_revive/domain/usecase/gallery/gallery_usecase.dart';
import 'package:weclimb_revive/domain/usecase/video/video_processor_usecase.dart';
import 'package:weclimb_revive/core/constants/app_constants.dart';
import 'package:path_provider/path_provider.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimb_revive/data/data_source/camera/camera_datasource.dart';
import 'package:weclimb_revive/presentation/providers/video_preview_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem_repository.dart';
import 'package:weclimb_revive/data/data_source/gallery/gallery_datasource.dart';
import 'package:weclimb_revive/data/data_source/gallery/gallery_datasource_impl.dart';

class CameraViewModel extends ChangeNotifier {
  final CameraUsecase _cameraUsecase;
  final GalleryUsecase _galleryUsecase;
  final PermissionUsecase _permissionUsecase;
  final VideoProcessorUsecase _videoProcessorUsecase;
  final BoulderProblemRepository _boulderProblemRepository;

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
    required BoulderProblemRepository boulderProblemRepository,
  }) : _cameraUsecase = cameraUsecase,
       _galleryUsecase = galleryUsecase,
       _permissionUsecase = permissionUsecase,
       _videoProcessorUsecase = videoProcessorUsecase,
       _boulderProblemRepository = boulderProblemRepository;

  // 직접 GalleryDataSource 접근 방식으로 운동 세션 시작 시간 설정 (추가 메서드)
  void initWorkoutSession(GalleryDataSource galleryDataSource) {
    // 운동 세션 시작 시간 설정
    if (galleryDataSource is GalleryDataSourceImpl) {
      (galleryDataSource as GalleryDataSourceImpl).setWorkoutSessionStartTime(DateTime.now());
    }
  }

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
      case '4:5':
        return 4 / 5;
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
      
      // 3. 운동 세션 시작 시간 설정 (썸네일 보호를 위해)
      _setWorkoutSessionStartTime();

      // 4. 카메라 초기화
      _initializeControllerFuture = _cameraUsecase.initialize();
      await _initializeControllerFuture;

      // 5. 최소/최대 줌 레벨 가져오기
      try {
        _minZoom = await controller.getMinZoomLevel();
        _maxZoom = await controller.getMaxZoomLevel();
        
        // 일부 기기에서 최소 줌이 1보다 작은 경우 1로 제한
        if (_minZoom < 1.0) {
          _minZoom = 1.0;
        }
        
        // iOS에서 최대 줌이 너무 높게 나오는 경우 10으로 제한
        if (_maxZoom > 10.0) {
          print('카메라 최대 줌 제한: 원래 $_maxZoom -> 10.0으로 제한');
          _maxZoom = 10.0;
        }
        
        _currentZoom = 1.0;
      } catch (e) {
        // 기본값 사용
        _minZoom = 1.0;
        _maxZoom = 5.0;
        _currentZoom = 1.0;
      }

      // 6. 설정 초기화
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
  
  // 운동 세션 시작 시간 설정 (썸네일 보호용)
  void _setWorkoutSessionStartTime() {
    try {
      final now = DateTime.now();
      print('운동 세션 시작 시간 설정: $now');
      
      // 기존 캐시 정리
      _galleryUsecase.clearCache();
      
      // GalleryUsecase를 통해 운동 세션 시작 시간 설정
      _galleryUsecase.setWorkoutSessionStartTime(now);
    } catch (e) {
      print('운동 세션 시작 시간 설정 실패: $e');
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

    // >> 새로운 로직: 이전 시도들의 크롭 후처리 진행 <<
    await processPendingCroppedVideos();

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
      
      // 임시 디렉토리에 할당된 UUID로 Attempt 객체 생성
      final newAttempt = Attempt(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        videoPath: originalVideoPath,
        thumbnailPath: null, // 썸네일은 백그라운드에서 생성
        createdAt: DateTime.now(),
        isProcessing: true, // 모든 비디오는 처리 중 상태로 시작
        isCropped: false,
        originalAspectRatio: _currentAspectRatio,
      );

      // 현재 사용자 ID 가져오기
      final currentUser = FirebaseAuth.instance.currentUser;
      
      // 문제 생성 또는 시도 추가
      if (_shouldCreateNewProblem) {
        final problemId = DateTime.now().millisecondsSinceEpoch.toString();
        final problem = BoulderProblem(
          uid: problemId,
          gymName: _selectedGym?.name ?? "기록만 남기기",
          grade: _currentDifficulty,
          hold: _currentHoldColor,
          tryTimes: 1,
          date: DateTime.now(),
          finish: false,
          attempts: [newAttempt],
        );
        _problems.insert(0, problem);
        _shouldCreateNewProblem = false;
        
        // 파이어스토어에 저장 (사용자가 로그인한 경우만)
        if (currentUser != null) {
          try {
            await _boulderProblemRepository.saveProblem(
              currentUser.uid, 
              problem
          );
        } catch (e) {
            print('파이어스토어에 문제 저장 중 오류: $e');
          }
        }
      } else if (_problems.isNotEmpty) {
        final problem = _problems.first;
        final updatedProblem = problem.copyWith(
          tryTimes: problem.tryTimes + 1,
          attempts: [newAttempt, ...problem.attempts],
        );
        _problems[0] = updatedProblem;
        
        // 파이어스토어에 문제 업데이트 (사용자가 로그인한 경우만)
        if (currentUser != null) {
          try {
            await _boulderProblemRepository.updateProblem(
              currentUser.uid, 
              updatedProblem
            );
      } catch (e) {
            print('파이어스토어에 문제 업데이트 중 오류: $e');
          }
        }
      } else {
        _unassignedAttempts.insert(0, newAttempt);
      }

      // UI 업데이트 후 즉시 다음 화면으로 이동
      notifyListeners();

      // 모든 비디오 처리를 백그라운드로 이동
      unawaited(_processVideoWithThumbnail(
        originalVideoPath: originalVideoPath,
        attemptId: newAttempt.id,
      ));
    } catch (e) {
      print('녹화 중지 오류: $e');
      rethrow;
    }
  }

  // 비디오와 썸네일을 백그라운드에서 처리 (수정됨)
  Future<void> _processVideoWithThumbnail({
    required String originalVideoPath,
    required String attemptId,
  }) async {
    String? thumbnailPath;
    // --- 0. 크롭 정보 미리 계산 --- 
    // 이 로직은 cropVideoToAspectRatio에서도 사용되므로, 별도 함수로 분리하거나 여기서 계산
    // TODO: 비디오 크기(inputWidth, inputHeight) 가져오는 로직 필요
    int inputWidth = 1080; // 임시값
    int inputHeight = 1920; // 임시값
    // ViewModel의 현재 aspectRatio와 alignment 사용
    final Map<String, double>? cropDimensions = _calculateCropDimensions(
        inputWidth, inputHeight, _currentAspectRatio, const Alignment(0, 0)); // Alignment 임시
    
    // 크롭 정보가 없으면 썸네일 생성 실패 처리 (또는 원본 비율 썸네일 생성)
    if (cropDimensions == null) {
       print('[$attemptId] Failed to calculate crop dimensions for thumbnail.');
       _updateAttemptProcessingStatus(attemptId, false); 
       return;
    }
    
    try {
      // --- 1. 썸네일 생성 (크롭 정보 전달) ---
      print('[$attemptId] Starting thumbnail generation...');
      final tempDir = await getTemporaryDirectory();
      thumbnailPath = await _videoProcessorUsecase.generateThumbnail(
        videoPath: originalVideoPath,
        outputDir: tempDir.path,
        timeMs: 20, // 1초(1000ms)에서 20ms로 변경 (거의 첫 프레임)
        // 계산된 크롭 정보 전달
        cropX: cropDimensions['x']!,
        cropY: cropDimensions['y']!,
        cropWidth: cropDimensions['width']!,
        cropHeight: cropDimensions['height']!,
        originalAspectRatio: _currentAspectRatio, // 원본 비율 전달
      );
      
      if (thumbnailPath != null) {
        print('[$attemptId] Thumbnail generated: $thumbnailPath');
        // 생성된 썸네일 경로로 Attempt 업데이트 (UI 업데이트 발생)
        _updateAttemptThumbnail(attemptId, thumbnailPath);
      } else {
        print('[$attemptId] Thumbnail generation failed.');
        // 썸네일 생성 실패 시에도 비디오 처리는 계속 진행 (선택적)
      }

      // --- 2. 비디오 처리 (기존 로직) ---
      if (_currentAspectRatio == '1:1' || _currentAspectRatio == '4:5') {
         print('[$attemptId] Starting background video cropping...');
         // _processVideoInBackground 호출 시에도 cropDimensions 전달 고려 가능
        await _processVideoInBackground(
          originalVideoPath: originalVideoPath,
          attemptId: attemptId,
          // cropDimensions: cropDimensions, // 필요 시 전달
        );
      } else {
         print('[$attemptId] Starting background video save to gallery...');
        await _saveToGalleryInBackground(originalVideoPath, attemptId);
      }
    } catch (e) {
      print('[$attemptId] Error during video/thumbnail processing: $e');
      // 썸네일 생성에 실패했더라도 비디오 처리 상태는 업데이트해야 할 수 있음
      // 또는 썸네일 경로 업데이트 실패 시 isProcessing을 false로 변경
      _updateAttemptProcessingStatus(attemptId, false); 
    }
  }

  // 시도 객체의 썸네일 경로 업데이트 (기존 함수 유지)
  void _updateAttemptThumbnail(String attemptId, String thumbnailPath) {
    // 문제 목록에서 시도 찾기
    for (var i = 0; i < _problems.length; i++) {
      final problem = _problems[i];
      final attemptIndex = problem.attempts.indexWhere((a) => a.id == attemptId);
      if (attemptIndex != -1) {
        final updatedAttempt = problem.attempts[attemptIndex].copyWith(
          thumbnailPath: thumbnailPath,
          isProcessing: problem.attempts[attemptIndex].isProcessing, // 처리 상태는 유지될 수 있음
        );
        final updatedAttempts = List<Attempt>.from(problem.attempts);
        updatedAttempts[attemptIndex] = updatedAttempt;
        _problems[i] = problem.copyWith(attempts: updatedAttempts);
        notifyListeners(); // UI 갱신
        return;
      }
    }

    // 미할당 시도에서 찾기
    final unassignedIndex = _unassignedAttempts.indexWhere((a) => a.id == attemptId);
    if (unassignedIndex != -1) {
      final updatedAttempt = _unassignedAttempts[unassignedIndex].copyWith(
        thumbnailPath: thumbnailPath,
        isProcessing: _unassignedAttempts[unassignedIndex].isProcessing,
      );
      _unassignedAttempts[unassignedIndex] = updatedAttempt;
      notifyListeners(); // UI 갱신
    }
  }

  // 시도 객체의 처리 상태 업데이트 (기존 함수 유지)
  void _updateAttemptProcessingStatus(String attemptId, bool isProcessing) {
    // 문제 목록에서 시도 찾기
    for (var problem in _problems) {
      final attemptIndex = problem.attempts.indexWhere((a) => a.id == attemptId);
      if (attemptIndex != -1) {
        final updatedAttempt = problem.attempts[attemptIndex].copyWith(
          isProcessing: isProcessing,
        );
        final updatedAttempts = List<Attempt>.from(problem.attempts);
        updatedAttempts[attemptIndex] = updatedAttempt;
        _problems[_problems.indexOf(problem)] = problem.copyWith(
          attempts: updatedAttempts,
        );
      notifyListeners();
        return;
      }
    }

    // 미할당 시도에서 찾기
    final unassignedIndex = _unassignedAttempts.indexWhere((a) => a.id == attemptId);
    if (unassignedIndex != -1) {
      final updatedAttempt = _unassignedAttempts[unassignedIndex].copyWith(
        isProcessing: isProcessing,
      );
      _unassignedAttempts[unassignedIndex] = updatedAttempt;
      notifyListeners();
    }
  }

  // 백그라운드에서 비디오 크롭 처리 후 갤러리 저장 (기존 함수 유지)
  Future<void> _processVideoInBackground({
    required String originalVideoPath,
    required String attemptId,
  }) async {
    _isCroppingVideo = true;
    notifyListeners();

    String? croppedPath;
    bool cropSuccess = false;
    try {
      // 카메라 미리보기에서 설정된 Alignment 값 사용
      final cropAlignment = const Alignment(0, 0);
      
      // 비디오 크롭 처리 (시간 소요)
      croppedPath = await _videoProcessorUsecase.cropVideoToAspectRatio(
        originalVideoPath,
        _currentAspectRatio,
        cropAlignment,
      );
      
      // 크롭된 파일 검증
      if (croppedPath != null && croppedPath.isNotEmpty) {
        final croppedFile = File(croppedPath);
        if (croppedFile.existsSync() && await croppedFile.length() > 0) {
          cropSuccess = true;
        }
      }
    } catch (e) {
      print('비디오 크롭 처리 오류: $e');
      cropSuccess = false;
    }

    // 크롭 결과에 따른 처리
    if (cropSuccess && croppedPath != null) {
      // 크롭 성공시 크롭된 파일로 갤러리 저장
      await _saveProcessedVideoToGallery(croppedPath, attemptId, true);
    } else {
      // 크롭 실패시 원본 파일로 갤러리 저장
      await _saveProcessedVideoToGallery(originalVideoPath, attemptId, false);
    }

    _isCroppingVideo = false;
    notifyListeners();
  }

  // 갤러리 저장 (9:16 원본 비디오용 - 기존 함수 유지)
  Future<void> _saveToGalleryInBackground(String videoPath, String attemptId) async {
    await _saveProcessedVideoToGallery(videoPath, attemptId, false);
  }
  
  // 비디오를 갤러리에 저장하고 Attempt 정보 업데이트 (기존 함수 유지)
  Future<void> _saveProcessedVideoToGallery(String videoPath, String attemptId, bool isCropped) async {
    try {
      // 1. 갤러리에 저장
      final savedResult = await _galleryUsecase.saveVideoToGallery(videoPath);
      final String? savedVideoPath = savedResult['path'];
      final String? assetId = savedResult['assetId'];
      
      // 갤러리 저장 실패 시 처리
      if (savedVideoPath == null || assetId == null) {
        print('갤러리 저장 실패: 경로 또는 assetId가 null');
        _updateAttemptProcessingStatus(attemptId, false);
        return;
      }
      
      // 2. Attempt 객체 찾아서 상태 업데이트
      final problemIndex = _problems.indexWhere((p) => p.attempts.any((a) => a.id == attemptId));
      if (problemIndex != -1) {
        final problem = _problems[problemIndex];
        final attemptIndex = problem.attempts.indexWhere((a) => a.id == attemptId);
        
        if (attemptIndex != -1) {
          final attempt = problem.attempts[attemptIndex];
          
          // 원본 비디오 경로 (임시 파일)
          final originalVideoPath = attempt.videoPath;
          // 크롭된 비디오 경로 (있는 경우, 임시 파일)
          final croppedTempPath = isCropped ? videoPath : null;
          
          // 갤러리 비디오 경로로 Attempt 정보 업데이트
          final updatedAttempt = attempt.copyWith(
            isProcessing: false, // 처리 완료
            isCropped: isCropped, // 크롭 완료 여부
            videoPath: savedVideoPath, // 갤러리에 저장된 경로로 업데이트
            croppedVideoPath: isCropped ? savedVideoPath : null, // 크롭된 경우 갤러리 경로 사용
            assetId: assetId, // 갤러리 Asset ID 저장
          );
          
          final updatedAttempts = List<Attempt>.from(problem.attempts);
          updatedAttempts[attemptIndex] = updatedAttempt;
          _problems[problemIndex] = problem.copyWith(attempts: updatedAttempts);
          
          notifyListeners(); // UI 업데이트
          
          // 3. 임시 파일 삭제 (모든 비디오 파일)
          // 원본 임시 파일 삭제
          _deleteFileIfExists(originalVideoPath, '원본 임시');
          
          // 크롭된 임시 파일이 있고 원본과 다른 경우 삭제
          if (isCropped && croppedTempPath != null && croppedTempPath != originalVideoPath) {
            _deleteFileIfExists(croppedTempPath, '크롭된 임시');
          }
        }
      }
      
      // 4. 적극적인 임시 파일 정리 (성능 개선)
      try {
        await _galleryUsecase.cleanupTemporaryFiles();
    } catch (e) {
        print('임시 파일 정리 오류: $e');
      }
      
    } catch (e) {
      print('갤러리 저장 및 정보 업데이트 오류: $e');
      _updateAttemptProcessingStatus(attemptId, false);
    }
  }

  // 파일 존재하면 삭제하는 헬퍼 메서드 (기존 함수 유지)
  Future<void> _deleteFileIfExists(String filePath, String fileType) async {
    try {
      // 미리보기 중인 파일인지 확인
      final isProtected = VideoPreviewNotifier.isFileProtected(filePath);
      if (isProtected) {
        print('$fileType 파일이 미리보기 중이므로 삭제하지 않음: $filePath');
        return;
      }
      
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        print('$fileType 파일 삭제 성공: $filePath');
      } else {
        print('$fileType 파일이 이미 존재하지 않음: $filePath');
      }
    } catch (e) {
      print('$fileType 파일 삭제 오류: $filePath, $e');
    }
  }

  // 크롭 진행 중인지 확인하는 getter (기존 getter 유지)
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
  Future<void> createNewProblem(String name, {bool isCompleted = false}) async {
    if (_unassignedAttempts.isEmpty) return;

    try {
      // 현재 사용자 ID 가져오기
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        print('사용자 인증 정보가 없습니다.');
        return;
      }
      
      final problemId = DateTime.now().millisecondsSinceEpoch.toString();
    final problem = BoulderProblem(
        uid: problemId,
        gymName: name,
        grade: _currentDifficulty,
        hold: _currentHoldColor,
        tryTimes: 1,
        date: DateTime.now(),
        finish: isCompleted,
      attempts: [_unassignedAttempts.first],
    );

      // 메모리에 문제 추가
    _problems.insert(0, problem);
    _unassignedAttempts.removeAt(0);

      // 파이어스토어에 문제 저장
      await _boulderProblemRepository.saveProblem(
        currentUser.uid, 
        problem
      );

      // 문제 생성 후 홀드색만 초기화
      resetHoldColor();

    // 메모리 최적화 - 임시 파일 정리
      _galleryUsecase.cleanupTemporaryFiles();

    notifyListeners();
    } catch (e) {
      print('새 문제 저장 중 오류 발생: $e');
    }
  }

  // 완등 처리
  Future<bool> markAsCompleted({int? satisfaction}) async {
    if (_problems.isEmpty) {
      return false;
    }

    try {
      // 현재 사용자 ID 가져오기
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        print('사용자 인증 정보가 없습니다.');
        return false;
      }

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
      
      // 파이어스토어에 완등 상태 업데이트
      await _boulderProblemRepository.markProblemAsComplete(
        currentUser.uid, 
        problem.uid, 
        problem.tryTimes,
        satisfaction
      );

      // 다음 촬영을 위해 새 문제 생성 플래그 활성화
      _shouldCreateNewProblem = true;

      // 홀드색만 초기화
      resetHoldColor();

      notifyListeners();
      return true;
    } catch (e) {
      print('완등 처리 중 오류 발생: $e');
      return false;
    }
  }

  // 패스 처리
  Future<bool> markAsPassed() async {
    if (_problems.isEmpty) {
      return false;
    }

    try {
      // 현재 사용자 ID 가져오기
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        print('사용자 인증 정보가 없습니다.');
        return false;
      }
      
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
      
      // 파이어스토어에 패스 상태 업데이트
      await _boulderProblemRepository.markProblemAsPassed(
        currentUser.uid, 
        problem.uid, 
        problem.tryTimes
      );

    // 다음 촬영을 위해 새 문제 생성 플래그 활성화
    _shouldCreateNewProblem = true;

      // 홀드색만 초기화
      resetHoldColor();

    notifyListeners();
      return true;
    } catch (e) {
      print('패스 처리 중 오류 발생: $e');
      return false;
    }
  }

  // 문제 다시 시도하기
  Future<void> retryProblem(BoulderProblem problem) async {
    try {
      // 현재 사용자 ID 가져오기
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        print('사용자 인증 정보가 없습니다.');
        return;
      }
    
      // 기존 문제를 파이어스토어에서 삭제
      await _boulderProblemRepository.deleteProblem(currentUser.uid, problem.uid);
      
      // 메모리에서 기존 문제 삭제
      _problems.removeWhere((p) => p.uid == problem.uid);
      
      // 새로운 문제 생성 (기존 시도 정보 유지)
      final newProblemId = DateTime.now().millisecondsSinceEpoch.toString();
      final newProblem = BoulderProblem(
        uid: newProblemId,  // 새로운 ID 부여
        gymName: problem.gymName,
        grade: problem.grade,
        hold: problem.hold,
        tryTimes: problem.tryTimes,
        date: DateTime.now(),
        finish: false,
        satisfaction: null,
        attempts: problem.attempts,  // 기존 시도 정보 유지
      );
      
      // 메모리에 새 문제 추가
      _problems.insert(0, newProblem);
      
      // 파이어스토어에 새 문제 저장
      await _boulderProblemRepository.saveProblem(
        currentUser.uid, 
        newProblem
      );
      
      // 새 문제 생성 플래그 비활성화
      _shouldCreateNewProblem = false;
      
      // 난이도와 홀드색 설정
      _currentDifficulty = problem.grade;
      _currentHoldColor = problem.hold;
      
    notifyListeners();
    } catch (e) {
      print('문제 재시도 처리 중 오류 발생: $e');
    }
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
        case '4:5':
          aspectRatioValue = 4 / 5;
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
  void setZoomLevel(double zoomLevel) {
    if (_isRecording) return; // 녹화 중에는 줌 변경 불가
    
    if (zoomLevel < _minZoom) zoomLevel = _minZoom;
    if (zoomLevel > _maxZoom) zoomLevel = _maxZoom;
    
    try {
      if (_cameraUsecase.controller.value.isInitialized) {
        _cameraUsecase.controller.setZoomLevel(zoomLevel);
        _currentZoom = zoomLevel;
    notifyListeners();
      }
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

  // 포커스 관련 메서드
  Future<void> setFocusPoint(Offset point) async {
    if (_isRecording) return; // 녹화 중에는 포커스 변경 불가
    
    try {
      await _cameraUsecase.setFocusPoint(point);
      notifyListeners();
    } catch (e) {
      print('포커스 설정 오류: $e');
    }
  }
  
  Future<void> setFocusMode(FocusMode mode) async {
    if (_isRecording) return; // 녹화 중에는 포커스 모드 변경 불가
    
    try {
      await _cameraUsecase.setFocusMode(mode);
      notifyListeners();
    } catch (e) {
      print('포커스 모드 설정 오류: $e');
    }
  }

  // 카메라 재초기화
  Future<void> reinitializeCamera() async {
    if (_isDisposed) return;
    
    try {
      print('카메라 재초기화 시작');
      
      // 초기화 상태 업데이트
      _isInitialized = false;
      _isInitializing = true;
      notifyListeners();
      
      // 현재 설정 저장
      final savedZoom = _currentZoom;
      final savedAspectRatio = _currentAspectRatio;
      
      // 기존 컨트롤러 해제
      _cameraUsecase.dispose();
      
      // 카메라 리소스 완전 해제를 위한 대기
      await Future.delayed(const Duration(milliseconds: 500));
      
      // 카메라 다시 초기화
      _initializeControllerFuture = _cameraUsecase.initialize();
      await _initializeControllerFuture;
      
      // 줌 레벨 복원 로직 (줌 설정은 카메라 초기화 후 별도로 수행)
      // 참고: 일부 기기에서는 줌 설정이 지원되지 않을 수 있음
      _currentZoom = savedZoom;
      
      // 상태 업데이트
      _isInitialized = true;
      _isInitializing = false;
      
      print('카메라 재초기화 완료');
      notifyListeners();
      
    } catch (e) {
      print('카메라 재초기화 오류: $e');
      _isInitialized = false;
      _isInitializing = false;
      notifyListeners();
    }
  }
  
  // 카메라 유효성 확인
  Future<bool> checkCameraValid() async {
    if (!_isInitialized || 
        controller == null || 
        !controller.value.isInitialized) {
      print('카메라가 유효하지 않음: 재초기화 필요');
      return false;
    }
    return true;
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
    
    // 상태 추적
    _isDisposed = true;
    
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

  // >> 새로운 메서드: 크롭 완료된 비디오 경로 업데이트 및 원본 삭제 <<
  Future<void> processPendingCroppedVideos() async {
    // 모든 문제와 시도를 확인
    bool updated = false;
    
    for (int i = 0; i < _problems.length; i++) {
      final problem = _problems[i];
      
      for (int j = 0; j < problem.attempts.length; j++) {
        final attempt = problem.attempts[j];
        
        // 크롭 완료되고 크롭된 비디오 경로가 있는 경우
        if (attempt.isCropped && attempt.croppedVideoPath != null) {
          // 원본 경로가 크롭된 경로와 다른 경우 (아직 업데이트되지 않은 상태)
          final String originalPath = attempt.videoPath;
          if (originalPath != attempt.croppedVideoPath) {
            // 갤러리에 저장된 경로로 업데이트
            final updatedAttempt = attempt.copyWith(
              videoPath: attempt.croppedVideoPath, // 갤러리에 저장된 크롭 비디오 경로로 업데이트
            );
            
            final updatedAttempts = List<Attempt>.from(problem.attempts);
            updatedAttempts[j] = updatedAttempt;
            _problems[i] = problem.copyWith(attempts: updatedAttempts);
            updated = true;
            
            // 원본 임시 파일 삭제
            _deleteFileIfExists(originalPath, '크롭 완료 후 원본');
          }
        }
      }
    }
    
    // 변경사항이 있으면 UI 업데이트 및 추가 정리
    if (updated) {
      notifyListeners();
      // 임시 파일 정리 실행
      await _galleryUsecase.cleanupTemporaryFiles();
    }
  }

  // --- 크롭 계산 로직 추가 (AVFoundationVideoProcessor에서 이동) ---
  Map<String, double>? _calculateCropDimensions(
    int inputWidth,
    int inputHeight,
    String aspectRatio,
    Alignment alignment,
  ) {
    print("Calculating crop dimensions for ${inputWidth}x$inputHeight -> $aspectRatio with $alignment");
    double targetRatioValue;
    final parts = aspectRatio.split(':');
    if (parts.length == 2) {
      final w = double.tryParse(parts[0]);
      final h = double.tryParse(parts[1]);
      if (w != null && h != null && h != 0) {
        targetRatioValue = w / h;
      } else {
         print("Invalid aspect ratio format: $aspectRatio");
         return null;
      }
    } else {
       print("Invalid aspect ratio format: $aspectRatio");
       return null;
    }

    // TODO: 회전 정보 고려 필요
    double currentRatio = inputWidth / inputHeight;
    double cropWidth, cropHeight, offsetX, offsetY;
    int calcWidth = inputWidth;
    int calcHeight = inputHeight;

    if (currentRatio > targetRatioValue) {
      cropHeight = calcHeight.toDouble();
      cropWidth = (cropHeight * targetRatioValue).roundToDouble();
      final totalOffsetX = calcWidth - cropWidth;
      offsetX = (totalOffsetX * (alignment.x + 1.0) / 2.0).roundToDouble();
      offsetX = offsetX.clamp(0.0, (calcWidth - cropWidth).toDouble()); 
      offsetY = 0.0;
    } else {
      cropWidth = calcWidth.toDouble();
      cropHeight = (cropWidth / targetRatioValue).roundToDouble();
      final totalOffsetY = calcHeight - cropHeight;
      offsetY = (totalOffsetY * (alignment.y + 1.0) / 2.0).roundToDouble();
      offsetY = offsetY.clamp(0.0, (calcHeight - cropHeight).toDouble()); 
      offsetX = 0.0;
    }

    print('Calculated Crop Params - Size: ${cropWidth}x$cropHeight, Offset: ($offsetX, $offsetY)');

    return {
      'x': offsetX,
      'y': offsetY,
      'width': cropWidth,
      'height': cropHeight,
    };
  }
} 