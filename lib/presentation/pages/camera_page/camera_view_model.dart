import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:weclimbRevive/domain/entity/attempt.dart';
import 'package:weclimbRevive/domain/entity/boulder_problem.dart';
import 'package:weclimbRevive/domain/usecase/camera/camera_usecase.dart';
import 'package:weclimbRevive/domain/usecase/permission/permission_usecase.dart';
import 'package:weclimbRevive/domain/usecase/gallery/gallery_usecase.dart';
import 'package:weclimbRevive/core/constants/app_constants.dart';
import 'package:path_provider/path_provider.dart';
import 'package:weclimbRevive/domain/entity/climbing_gym.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';

class CameraViewModel extends ChangeNotifier {
  final CameraUsecase _cameraUsecase;
  final GalleryUsecase _galleryUsecase;
  final PermissionUsecase _permissionUsecase;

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

  CameraViewModel({
    required CameraUsecase cameraUsecase,
    required GalleryUsecase galleryUsecase,
    required PermissionUsecase permissionUsecase,
  }) : _cameraUsecase = cameraUsecase,
       _galleryUsecase = galleryUsecase,
       _permissionUsecase = permissionUsecase;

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
    print('=== currentProblem getter ===');
    print('_problems.isEmpty: ${_problems.isEmpty}');
    print('_shouldCreateNewProblem: $_shouldCreateNewProblem');
    print('_problems.length: ${_problems.length}');
    if (_problems.isNotEmpty) {
      print('첫 번째 문제 ID: ${_problems.first.uid}');
      print('첫 번째 문제 시도 수: ${_problems.first.tryTimes}');
    }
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
        print('줌 레벨 초기화 오류: $e');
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

  // 녹화 시작
  Future<void> startRecording() async {
    if (_isRecording) return;

    try {
      await _cameraUsecase.startRecording();
      _isRecording = true;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 녹화 중지
  Future<void> stopRecording() async {
    if (!_isRecording) return;

    try {
      print('=== stopRecording 시작 ===');
      print('_shouldCreateNewProblem: $_shouldCreateNewProblem');
      print('_problems.length: ${_problems.length}');
      if (_problems.isNotEmpty) {
        print('현재 문제 ID: ${_problems.first.uid}');
        print('현재 문제 시도 수: ${_problems.first.tryTimes}');
      }
      
      final result = await _cameraUsecase.stopRecording();
      _isRecording = false;
      
      // 갤러리에 저장
      final savedVideoPath = await _galleryUsecase.saveVideoToGallery(result.videoPath);
      if (savedVideoPath == null) {
        throw Exception('갤러리 저장 실패');
      }
      
      print('비디오 저장 경로: $savedVideoPath');
      
      // 썸네일 생성
      String thumbnailPath = '';
      try {
        final generatedThumbnail = await _galleryUsecase.generateThumbnail(savedVideoPath);
        thumbnailPath = generatedThumbnail ?? '';
        print('썸네일 생성 경로: $thumbnailPath');
      } catch (e) {
        print('썸네일 생성 실패: $e');
      }

      // Attempt 생성
      final attempt = Attempt(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        videoPath: savedVideoPath,
        thumbnailPath: thumbnailPath,
        createdAt: DateTime.now(),
      );

      // 문제 생성 또는 시도 추가 로직
      if (_shouldCreateNewProblem) {
        print('새로운 문제 생성 (완등/패스 후)');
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

        print('새로운 문제 생성됨:');
        print('- ID: ${problem.uid}');
        print('- 이름: ${problem.gymName}');
        print('- 난이도: ${problem.grade}');
        print('- 홀드색: ${problem.hold}');

        // 문제 목록에 추가
        _problems.insert(0, problem);
        print('새로운 문제가 목록의 첫 번째 위치에 추가됨');

        // 새 문제 생성 후 플래그 비활성화
        _shouldCreateNewProblem = false;
        print('_shouldCreateNewProblem을 false로 설정');
      } else if (_problems.isNotEmpty) {
        print('기존 문제에 시도 추가');
        // 기존 문제에 시도 추가
        final problem = _problems.first;
        print('기존 문제 정보:');
        print('- ID: ${problem.uid}');
        print('- 이름: ${problem.gymName}');
        print('- 현재 시도 수: ${problem.tryTimes}');
        
        final updatedProblem = problem.copyWith(
          tryTimes: problem.tryTimes + 1,
          attempts: [...problem.attempts, attempt],
        );
        _problems[0] = updatedProblem;
        print('시도 추가 완료 (새로운 시도 수: ${updatedProblem.tryTimes})');
      } else {
        print('첫 번째 문제 생성');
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

      // 임시 파일 정리
      await _galleryUsecase.cleanupTemporaryFiles();
      
      notifyListeners();
      return;
    } catch (e) {
      print('stopRecording 에러 발생: $e');
      _isRecording = false;
      notifyListeners();
      rethrow;
    }
  }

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
      print('줌 설정 오류: $e');
    }
  }

  // 자원 해제
  @override
  void dispose() {
    _isDisposed = true;
    _cameraUsecase.dispose();
    super.dispose();
  }
} 