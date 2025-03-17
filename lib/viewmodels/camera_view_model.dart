import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:camera_practice/models/attempt.dart';
import 'package:camera_practice/models/boulder_problem.dart';
import 'package:camera_practice/models/camera_state.dart';
import 'package:camera_practice/services/camera_service.dart';
import 'package:camera_practice/services/gallery_service.dart';
import 'package:camera_practice/services/permission_service.dart';
import 'package:camera_practice/constants/app_constants.dart';

class CameraViewModel extends StateNotifier<CameraState> {
  final CameraService _cameraService;
  final GalleryService _galleryService;
  final PermissionService _permissionService;

  Future<void>? _initializeControllerFuture;

  CameraViewModel({
    required CameraService cameraService,
    required GalleryService galleryService,
    required PermissionService permissionService,
  }) : _cameraService = cameraService,
       _galleryService = galleryService,
       _permissionService = permissionService,
       super(
         const CameraState(
           currentDifficulty: AppConstants.defaultDifficulty,
           currentHoldColor: AppConstants.defaultHoldColor,
           currentAspectRatio: AppConstants.defaultAspectRatio,
         ),
       );

  // Getters
  bool get isRecording => state.isRecording;
  bool get hasPermission => state.hasPermission;
  List<BoulderProblem> get problems => state.problems;
  List<Attempt> get unassignedAttempts => state.unassignedAttempts;
  String get currentDifficulty => state.currentDifficulty;
  String get currentHoldColor => state.currentHoldColor;
  bool get shouldCreateNewProblem => state.shouldCreateNewProblem;
  CameraController get controller => _cameraService.controller;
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
      state.currentDifficulty == AppConstants.defaultDifficulty ||
      state.currentHoldColor == AppConstants.defaultHoldColor;

  // 초기화
  Future<void> initialize() async {
    _initializeControllerFuture = _cameraService.initialize();
    await _initializeControllerFuture;
    await _requestPermissions();
    // 난이도와 홀드 색상 초기화
    resetSettings();

    state = state.copyWith(controller: _cameraService.controller);
  }

  // 비율 변경 메소드 - 비활성화
  void setAspectRatio(String ratio) {
    // 비율 변경 기능 비활성화됨
    return;
  }

  // 리소스 해제
  void cleanUp() {
    _cameraService.dispose();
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
    final hasPermission =
        await _permissionService.requestPermissions();
    state = state.copyWith(hasPermission: hasPermission);
  }

  // 녹화 시작
  Future<void> startRecording() async {
    try {
      await _cameraService.startRecording();
      state = state.copyWith(isRecording: true);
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

      List<BoulderProblem> updatedProblems = List.from(
        state.problems,
      );

      // 기존 문제가 있고 새 문제를 생성할 필요가 없는 경우
      if (!state.shouldCreateNewProblem &&
          updatedProblems.isNotEmpty) {
        // 가장 최근 문제에 시도 추가
        final problem = updatedProblems.first;
        final updatedProblem = problem.copyWith(
          attempts: [attempt, ...problem.attempts],
        );
        updatedProblems[0] = updatedProblem;
      } else {
        // 새 문제 생성
        final problem = BoulderProblem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: '${updatedProblems.length + 1}번 문제',
          difficulty: state.currentDifficulty,
          holdColor: state.currentHoldColor,
          attempts: [attempt],
          isCompleted: false,
        );

        // 문제 목록에 추가
        updatedProblems.insert(0, problem);
      }

      // 메모리 최적화 - 너무 많은 문제가 있으면 자동 정리 작업 수행
      if (updatedProblems.length > 20) {
        _galleryService.cleanupTemporaryFiles();
      }

      state = state.copyWith(
        isRecording: false,
        problems: updatedProblems,
        shouldCreateNewProblem:
            updatedProblems.isEmpty, // 새 문제를 생성한 후에는 false로 설정
      );
    } catch (e) {
      print('녹화 중지 실패: $e');
    }
  }

  // 난이도 변경
  void setDifficulty(String difficulty) {
    state = state.copyWith(currentDifficulty: difficulty);
  }

  // 홀드 색상 변경
  void setHoldColor(String color) {
    state = state.copyWith(currentHoldColor: color);
  }

  // 모든 설정 초기화
  void resetSettings() {
    state = state.copyWith(
      currentDifficulty: AppConstants.defaultDifficulty,
      currentHoldColor: AppConstants.defaultHoldColor,
      // 비율은 항상 16:9로 고정
    );
  }

  // 문제에 시도 추가
  void addAttemptToExistingProblem(String problemId) {
    if (state.unassignedAttempts.isEmpty) return;

    List<BoulderProblem> updatedProblems = List.from(state.problems);
    List<Attempt> updatedUnassignedAttempts = List.from(
      state.unassignedAttempts,
    );

    final problemIndex = updatedProblems.indexWhere(
      (p) => p.id == problemId,
    );
    if (problemIndex == -1) return;

    final problem = updatedProblems[problemIndex];
    final updatedProblem = problem.copyWith(
      attempts: [
        ...problem.attempts,
        updatedUnassignedAttempts.first,
      ],
    );

    updatedProblems[problemIndex] = updatedProblem;
    updatedUnassignedAttempts.removeAt(0);

    state = state.copyWith(
      problems: updatedProblems,
      unassignedAttempts: updatedUnassignedAttempts,
    );
  }

  // 새 문제 생성
  void createNewProblem(String name, {bool isCompleted = false}) {
    if (state.unassignedAttempts.isEmpty) return;

    List<BoulderProblem> updatedProblems = List.from(state.problems);
    List<Attempt> updatedUnassignedAttempts = List.from(
      state.unassignedAttempts,
    );

    final problem = BoulderProblem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      difficulty: state.currentDifficulty,
      holdColor: state.currentHoldColor,
      attempts: [updatedUnassignedAttempts.first],
      isCompleted: isCompleted,
    );

    updatedProblems.insert(0, problem);
    updatedUnassignedAttempts.removeAt(0);

    // 메모리 최적화 - 임시 파일 정리
    _galleryService.cleanupTemporaryFiles();

    state = state.copyWith(
      problems: updatedProblems,
      unassignedAttempts: updatedUnassignedAttempts,
      currentDifficulty: AppConstants.defaultDifficulty,
      currentHoldColor: AppConstants.defaultHoldColor,
    );
  }

  // 완등 처리 - 현재 문제를 완등 상태로 변경하고 다음 촬영을 위한 새 문제 준비
  Future<bool> markAsCompleted() async {
    if (state.problems.isEmpty || !state.hasPermission) return false;

    try {
      List<BoulderProblem> updatedProblems = List.from(
        state.problems,
      );

      // 가장 최근 문제 가져오기
      final problemIndex = 0; // 가장 최근에 추가된 문제
      final problem = updatedProblems[problemIndex];

      // 완등 상태로 업데이트
      final updatedProblem = problem.copyWith(isCompleted: true);
      updatedProblems[problemIndex] = updatedProblem;

      state = state.copyWith(
        problems: updatedProblems,
        shouldCreateNewProblem: true, // 다음 촬영을 위해 새 문제 생성 플래그 활성화
        currentDifficulty: AppConstants.defaultDifficulty,
        currentHoldColor: AppConstants.defaultHoldColor,
      );

      return true;
    } catch (e) {
      print('완등 처리 실패: $e');
      return false;
    }
  }
}
