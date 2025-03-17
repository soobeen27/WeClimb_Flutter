import 'package:flutter/foundation.dart';
import 'package:camera_practice/models/boulder_problem.dart';
import 'package:camera_practice/models/attempt.dart';
import 'package:camera_practice/services/camera_service.dart';
import 'package:camera_practice/services/gallery_service.dart';

class ProblemListViewModel extends ChangeNotifier {
  final List<BoulderProblem> _problems;
  final CameraService _cameraService;
  final GalleryService _galleryService;

  ProblemListViewModel({
    required List<BoulderProblem> problems,
    required CameraService cameraService,
    required GalleryService galleryService,
  }) : _problems = problems,
       _cameraService = cameraService,
       _galleryService = galleryService;

  List<BoulderProblem> get problems => _problems;

  // 완등된 문제 목록 반환
  List<BoulderProblem> get completedProblems =>
      _problems.where((problem) => problem.isCompleted).toList();

  // 미완등 문제 목록 반환
  List<BoulderProblem> get uncompletedProblems =>
      _problems.where((problem) => !problem.isCompleted).toList();

  // 삭제할 영상 개수 계산
  int get videosToDeleteCount {
    int count = 0;

    // 완등된 문제: 마지막 시도를 제외한 모든 이전 시도
    for (final problem in completedProblems) {
      if (problem.attempts.length > 1) {
        count += problem.attempts.length - 1;
      }
    }

    // 미완등 문제: 모든 시도
    for (final problem in uncompletedProblems) {
      count += problem.attempts.length;
    }

    return count;
  }

  /// 영상 정리 - 완등된 문제는 마지막 시도만 남기고, 미완등 문제는 전부 삭제
  Future<int> deleteUncompletedVideos() async {
    if (_problems.isEmpty) return 0;

    // 삭제할 시도 목록
    final List<Attempt> attemptsToDelete = [];

    // 업데이트할 문제 목록: 완등된 문제와 미완등 문제 분리
    final List<BoulderProblem> completedProblemsToUpdate = [];
    final List<BoulderProblem> uncompletedProblemsToRemove = [];

    // 1. 완등된 문제: 마지막 시도를 제외한 모든 이전 시도 삭제
    for (final problem in completedProblems) {
      if (problem.attempts.length > 1) {
        // 마지막 시도(가장 최근 시도)를 제외한 모든 시도 추가
        attemptsToDelete.addAll(problem.attempts.sublist(1));
        completedProblemsToUpdate.add(problem);
      }
    }

    // 2. 미완등 문제: 모든 시도 삭제
    for (final problem in uncompletedProblems) {
      if (problem.attempts.isNotEmpty) {
        // 모든 시도를 삭제 목록에 추가
        for (final attempt in problem.attempts) {
          if (!attemptsToDelete.contains(attempt)) {
            attemptsToDelete.add(attempt);
          }
        }
        uncompletedProblemsToRemove.add(problem);
      }
    }

    if (attemptsToDelete.isEmpty) return 0;

    int deletedCount = attemptsToDelete.length;

    // 삭제 전 디버그 출력
    print('삭제 대상 시도 수: ${attemptsToDelete.length}');
    print('완등된 문제 중 정리할 문제 수: ${completedProblemsToUpdate.length}');
    print('미완등 문제 중 제거할 문제 수: ${uncompletedProblemsToRemove.length}');

    try {
      // 갤러리에서 비디오 삭제
      bool galleryDeleteResult = await _galleryService
          .deleteVideosFromGallery(attemptsToDelete);
      print('갤러리 삭제 결과: $galleryDeleteResult');

      // 로컬 파일 삭제 (썸네일 포함)
      await _galleryService.deleteLocalFiles(attemptsToDelete);

      // 완등된 문제는 마지막 시도만 남기고 나머지 제거
      for (final problem in completedProblemsToUpdate) {
        final index = _problems.indexOf(problem);
        if (index >= 0) {
          final updatedProblem = problem.copyWith(
            attempts: [problem.attempts.first], // 첫 번째 요소가 가장 최근 시도
          );
          _problems[index] = updatedProblem;
        }
      }

      // 미완등 문제는 목록에서 제거
      for (final problem in uncompletedProblemsToRemove) {
        _problems.remove(problem);
      }

      // 임시 파일 정리
      await _galleryService.cleanupTemporaryFiles();

      notifyListeners();
      return deletedCount;
    } catch (e) {
      print('영상 정리 실패: $e');
      return 0;
    }
  }

  /// 완등 상태 토글 (UI에서 사용하지 않지만 내부 로직용으로 유지)
  Future<bool> toggleCompletionStatus(int index) async {
    if (index < 0 || index >= _problems.length) return false;

    final problem = _problems[index];
    final wasCompleted = problem.isCompleted;
    final updatedProblem = problem.copyWith(
      isCompleted: !wasCompleted,
    );

    _problems[index] = updatedProblem;
    notifyListeners();
    return true;
  }

  /// 문제 정렬 - 난이도순
  void sortByDifficulty() {
    _problems.sort((a, b) {
      // V0, V1, V2 등의 난이도 문자열에서 숫자만 추출
      final aLevel = int.tryParse(a.difficulty.substring(1)) ?? 0;
      final bLevel = int.tryParse(b.difficulty.substring(1)) ?? 0;
      return aLevel.compareTo(bLevel);
    });
    notifyListeners();
  }

  /// 문제 정렬 - 날짜순
  void sortByDate() {
    _problems.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }

  /// 문제 정렬 - 완등 여부
  void sortByCompletion() {
    _problems.sort((a, b) {
      if (a.isCompleted == b.isCompleted) {
        return 0;
      }
      return a.isCompleted ? -1 : 1;
    });
    notifyListeners();
  }

  /// 문제 검색
  List<BoulderProblem> searchProblems(String query) {
    if (query.isEmpty) return _problems;

    return _problems.where((problem) {
      return problem.name.toLowerCase().contains(
            query.toLowerCase(),
          ) ||
          problem.difficulty.toLowerCase().contains(
            query.toLowerCase(),
          ) ||
          problem.holdColor.toLowerCase().contains(
            query.toLowerCase(),
          );
    }).toList();
  }
}
