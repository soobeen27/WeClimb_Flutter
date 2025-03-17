import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:camera_practice/models/attempt.dart';
import 'package:camera_practice/models/boulder_problem.dart';
import 'package:camera_practice/services/camera_service.dart';
import 'package:camera_practice/services/gallery_service.dart';
import 'package:camera_practice/services/permission_service.dart';
import 'package:camera_practice/constants/app_constants.dart';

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
    _initializeControllerFuture = _cameraService.initialize();
    await _initializeControllerFuture;
    await _requestPermissions();
    // 난이도와 홀드 색상 초기화
    resetSettings();
  }

  // 비율 변경 메소드 - 비활성화
  void setAspectRatio(String ratio) {
    // 비율 변경 기능 비활성화됨
    return;
  }

  @override
  void dispose() {
    _cameraService.dispose();
    super.dispose();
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
    _hasPermission = await _permissionService.requestPermissions();
    notifyListeners();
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
          attempts: [attempt, ...problem.attempts],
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

  // 메모리 최적화를 위한 캐시 정리
  Future<void> optimizeMemory() async {
    await _galleryService.cleanupTemporaryFiles();
  }
}
