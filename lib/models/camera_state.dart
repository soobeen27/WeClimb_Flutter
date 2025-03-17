import 'package:flutter/foundation.dart';
import 'package:camera/camera.dart';
import 'package:camera_practice/models/attempt.dart';
import 'package:camera_practice/models/boulder_problem.dart';

@immutable
class CameraState {
  final bool isRecording;
  final bool hasPermission;
  final List<BoulderProblem> problems;
  final List<Attempt> unassignedAttempts;
  final String currentDifficulty;
  final String currentHoldColor;
  final String currentAspectRatio;
  final bool shouldCreateNewProblem;
  final bool isChangingAspectRatio;
  final CameraController? controller;

  const CameraState({
    this.isRecording = false,
    this.hasPermission = false,
    this.problems = const [],
    this.unassignedAttempts = const [],
    this.currentDifficulty = '',
    this.currentHoldColor = '',
    this.currentAspectRatio = '16:9',
    this.shouldCreateNewProblem = true,
    this.isChangingAspectRatio = false,
    this.controller,
  });

  CameraState copyWith({
    bool? isRecording,
    bool? hasPermission,
    List<BoulderProblem>? problems,
    List<Attempt>? unassignedAttempts,
    String? currentDifficulty,
    String? currentHoldColor,
    String? currentAspectRatio,
    bool? shouldCreateNewProblem,
    bool? isChangingAspectRatio,
    CameraController? controller,
  }) {
    return CameraState(
      isRecording: isRecording ?? this.isRecording,
      hasPermission: hasPermission ?? this.hasPermission,
      problems: problems ?? this.problems,
      unassignedAttempts:
          unassignedAttempts ?? this.unassignedAttempts,
      currentDifficulty: currentDifficulty ?? this.currentDifficulty,
      currentHoldColor: currentHoldColor ?? this.currentHoldColor,
      currentAspectRatio:
          currentAspectRatio ?? this.currentAspectRatio,
      shouldCreateNewProblem:
          shouldCreateNewProblem ?? this.shouldCreateNewProblem,
      isChangingAspectRatio:
          isChangingAspectRatio ?? this.isChangingAspectRatio,
      controller: controller ?? this.controller,
    );
  }
}
