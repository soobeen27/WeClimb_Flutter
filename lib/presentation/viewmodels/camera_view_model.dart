import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:weclimbRevive/domain/entities/attempt.dart';
import 'package:weclimbRevive/domain/entities/boulder_problem.dart';
import 'package:weclimbRevive/data/datasources/camera_service.dart';
import 'package:weclimbRevive/data/datasources/gallery_service.dart';
import 'package:weclimbRevive/data/datasources/permission_service.dart';
import 'package:weclimbRevive/core/constants/app_constants.dart';

class CameraViewModel extends ChangeNotifier {
  final CameraService _cameraService;
  final GalleryService _galleryService;
  final PermissionService _permissionService;

  bool _isRecording = false;
  bool _hasPermission = false;
  final List<BoulderProblem> _problems = [];
  final List<Attempt> _unassignedAttempts = [];
  String _currentDifficulty = AppConstants.defaultDifficulty;
  String _currentHoldColor = AppConstants.defaultHoldColor;

  // 카메라 비율 관련 프로퍼티
  final String _currentAspectRatio =
      AppConstants.defaultAspectRatio; // 기본 비율 사용

  // 새 문제 생성 여부를 결정하는 플래그
  bool _shouldCreateNewProblem = true;

  Future<void>? _initializeControllerFuture;

  // 초기화 상태 추적
  bool _isInitializing = false;
  bool _isInitialized = false;

  CameraViewModel({
    required CameraService cameraService,
    required GalleryService galleryService,
    required PermissionService permissionService,
  }) : _cameraService = cameraService,
       _galleryService = galleryService,
       _permissionService = permissionService;

  // Getters
  bool get isRecording => _isRecording;
  bool get hasPermission => _hasPermission;
  List<BoulderProblem> get problems => _problems;
  List<Attempt> get unassignedAttempts => _unassignedAttempts;
  String get currentDifficulty => _currentDifficulty;
  String get currentHoldColor => _currentHoldColor;
  bool get shouldCreateNewProblem => _shouldCreateNewProblem;
  CameraController get cameraController => _cameraService.controller;
  Future<void>? get initializeControllerFuture =>
      _initializeControllerFuture;

  // 카메라 비율 변경 중인지 여부
  bool get isChangingAspectRatio =>
      _cameraService.isChangingAspectRatio;

  // 카메라 비율 관련 getter
  String get currentAspectRatio => '16:9'; // 항상 16:9 비율 사용
  List<String> get availableAspectRatios => []; // 비율 옵션 숨김

  // 비율에 따른 AspectRatio 값 반환
  double get aspectRatioValue => 9 / 16; // 항상 9/16 (16:9 세로모드) 반환

  // 기본값 사용 여부 확인 - 난이도나 홀드 색상 중 하나라도 기본값이면 true
  bool get isUsingDefaultSettings =>
      _currentDifficulty == AppConstants.defaultDifficulty ||
      _currentHoldColor == AppConstants.defaultHoldColor;

  // 초기화
  Future<void> initialize() async {
    // 이미 초기화 중이거나 완료된 경우 중복 초기화 방지
    if (_isInitializing) {
      print('카메라 뷰모델이 이미 초기화 중입니다. 중복 호출 무시.');
      return _initializeControllerFuture;
    }

    if (_isInitialized) {
      print('카메라 뷰모델이 이미 초기화되었습니다. 중복 호출 무시.');
      return _initializeControllerFuture;
    }

    _isInitializing = true;
    notifyListeners(); // UI에 초기화 중임을 알림

    try {
      print('카메라 뷰모델 초기화 시작');

      // 1. 권한 요청 먼저 수행 (권한이 없으면 초기화 시도 자체가 실패할 수 있음)
      await _requestPermissions();
      print('권한 요청 완료');

      // 2. 메모리 최적화 및 캐시 정리
      await _galleryService.cleanupTemporaryFiles();

      // 3. 카메라 서비스 초기화 - 최대 3번까지 재시도
      int retryCount = 0;
      bool initialized = false;

      while (!initialized && retryCount < 3) {
        try {
          _initializeControllerFuture = _cameraService
              .initialize()
              .timeout(
                const Duration(seconds: 20), // 타임아웃 시간 증가
                onTimeout:
                    () => throw TimeoutException('카메라 초기화 시간 초과'),
              );

          print('카메라 서비스 초기화 요청됨 (시도: ${retryCount + 1})');
          await _initializeControllerFuture;
          initialized = true;
          print('카메라 서비스 초기화 완료');
        } catch (e) {
          retryCount++;
          print('카메라 초기화 실패 ($retryCount/3): $e');
          
          if (retryCount >= 3) {
            rethrow;
          }
          
          // 오래된 iOS 디바이스에서는 더 오래 기다림
          await Future.delayed(const Duration(seconds: 2));
        }
      }

      // 4. 설정 초기화
      resetSettings();
      print('카메라 뷰모델 초기화 완료');

      _isInitialized = true;
      notifyListeners(); // UI에 초기화 완료를 알림
    } catch (e) {
      print('카메라 초기화 오류: $e');
      _isInitializing = false;
      _isInitialized = false;
      notifyListeners(); // UI에 초기화 실패를 알림
      rethrow; // 오류를 상위로 전파
    } finally {
      _isInitializing = false;
    }
  }

  // 비율 변경 메소드 - 비활성화
  void setAspectRatio(String ratio) {
    // 비율 변경 기능 비활성화됨
    return;
  }

  @override
  void dispose() {
    try {
      // 모든 리소스 해제
      _cameraService.dispose();
      _isInitialized = false;
      _isInitializing = false;
      print('카메라 뷰모델 리소스 해제 완료');
    } catch (e) {
      print('카메라 뷰모델 리소스 해제 중 오류: $e');
    } finally {
      super.dispose();
    }
  }

  // 카메라 미리보기 일시정지
  Future<void> pauseCamera() async {
    await _cameraService.pausePreview();
  }

  // 카메라 미리보기 재개
  Future<void> resumeCamera() async {
    await _cameraService.resumePreview();
  }

  // 권한 요청
  Future<void> _requestPermissions() async {
    try {
      print("권한 요청 시작");
      final permissionStatus =
          await _permissionService.requestPermissions();
      print("권한 상태: $permissionStatus");

      if (!permissionStatus) {
        throw Exception("카메라 또는 마이크 권한이 거부되었습니다");
      }

      _hasPermission = true;
      notifyListeners();
    } catch (e) {
      print("권한 요청 오류: $e");
      rethrow;
    }
  }

  // 녹화 시작
  Future<void> startRecording() async {
    try {
      await _cameraService.startRecording();
      _isRecording = true;
      notifyListeners();
    } catch (e) {
      print('녹화 시작 실패: $e');
    }
  }

  // 녹화 중지 - 메모리 최적화 버전
  Future<void> stopRecording() async {
    try {
      final result = await _cameraService.stopRecording();

      // 갤러리에 저장된 비디오로 attempt 생성
      final attempt = Attempt(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        videoPath: result.videoPath, // 갤러리 URI 또는 임시 경로
        thumbnailPath: result.thumbnailPath,
        createdAt: DateTime.now(),
      );

      _isRecording = false;

      // 기존 문제가 있고 새 문제를 생성할 필요가 없는 경우
      if (!_shouldCreateNewProblem && _problems.isNotEmpty) {
        // 가장 최근 문제에 시도 추가
        final problem = _problems.first;
        final updatedProblem = problem.copyWith(
          attempts: [...problem.attempts, attempt],
        );
        _problems[0] = updatedProblem;
      } else {
        // 새 문제 생성
        final problem = BoulderProblem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: '${_problems.length + 1}번 문제',
          difficulty: _currentDifficulty,
          holdColor: _currentHoldColor,
          attempts: [attempt],
          isCompleted: false,
        );

        // 문제 목록에 추가
        _problems.insert(0, problem);

        // 새 문제 생성 후 플래그 비활성화 (다음 촬영은 이 문제에 시도 추가)
        _shouldCreateNewProblem = false;
      }

      // 메모리 최적화 - 너무 많은 문제가 있으면 자동 정리 작업 수행
      if (_problems.length > 20) {
        _galleryService.cleanupTemporaryFiles();
      }

      notifyListeners();
    } catch (e) {
      print('녹화 중지 실패: $e');
    }
  }

  // 난이도 변경
  void setDifficulty(String difficulty) {
    _currentDifficulty = difficulty;
    notifyListeners();
  }

  // 홀드 색상 변경
  void setHoldColor(String color) {
    _currentHoldColor = color;
    notifyListeners();
  }

  // 모든 설정 초기화
  void resetSettings() {
    _currentDifficulty = AppConstants.defaultDifficulty;
    _currentHoldColor = AppConstants.defaultHoldColor;
    // 비율은 항상 16:9로 고정
    notifyListeners();
  }

  // 문제에 시도 추가
  void addAttemptToExistingProblem(String problemId) {
    if (_unassignedAttempts.isEmpty) return;

    final problemIndex = _problems.indexWhere(
      (p) => p.id == problemId,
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
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      difficulty: _currentDifficulty,
      holdColor: _currentHoldColor,
      attempts: [_unassignedAttempts.first],
      isCompleted: isCompleted,
    );

    _problems.insert(0, problem);
    _unassignedAttempts.removeAt(0);

    // 문제 생성 후 설정 초기화
    resetSettings();

    // 메모리 최적화 - 임시 파일 정리
    _galleryService.cleanupTemporaryFiles();

    notifyListeners();
  }

  // 완등 처리 - 현재 문제를 완등 상태로 변경하고 다음 촬영을 위한 새 문제 준비
  Future<bool> markAsCompleted() async {
    if (_problems.isEmpty || !_hasPermission) return false;

    try {
      // 가장 최근 문제 가져오기
      final problemIndex = 0; // 가장 최근에 추가된 문제
      final problem = _problems[problemIndex];

      // 완등 상태로 업데이트
      final updatedProblem = problem.copyWith(isCompleted: true);
      _problems[problemIndex] = updatedProblem;

      // 다음 촬영을 위해 새 문제 생성 플래그 활성화
      _shouldCreateNewProblem = true;

      // 설정 초기화
      resetSettings();

      notifyListeners();
      return true;
    } catch (e) {
      print('완등 처리 실패: $e');
      return false;
    }
  }

  // NEW 버튼 처리 - 다음 촬영부터 새 문제로 생성
  void createProblemWithAllAttempts() {
    if (_problems.isEmpty) return;

    // 다음 촬영을 위해 새 문제 생성 플래그 활성화
    _shouldCreateNewProblem = true;

    // 설정 초기화
    resetSettings();

    notifyListeners();
  }

  // 문제 목록 비우기
  void clearAllProblems() {
    _problems.clear();
    notifyListeners();
  }

  // 미할당 시도 목록 비우기
  void clearUnassignedAttempts() {
    _unassignedAttempts.clear();
    notifyListeners();
  }

  // 새 문제 생성 플래그 설정
  void setCreateNewProblemFlag(bool value) {
    _shouldCreateNewProblem = value;
    notifyListeners();
  }

  // 메모리 최적화를 위한 캐시 정리
  Future<void> optimizeMemory() async {
    await _galleryService.cleanupTemporaryFiles();
  }
}
