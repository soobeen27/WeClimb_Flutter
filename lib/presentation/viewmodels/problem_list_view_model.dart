import 'package:flutter/foundation.dart';
import 'package:weclimbRevive/domain/entities/boulder_problem.dart';
import 'package:weclimbRevive/domain/entities/attempt.dart';
import 'package:weclimbRevive/data/datasources/camera_service.dart';
import 'package:weclimbRevive/data/datasources/gallery_service.dart';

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
  Future<int> cleanupVideos() async {
    int deletedCount = 0;
    List<Attempt> attemptsToDelete = [];

    // 완등된 문제 처리 - 마지막 시도만 남기고 나머지 시도 수집
    for (final problem in completedProblems) {
      if (problem.attempts.length > 1) {
        // 첫 번째 시도(가장 최근)를 제외한 모든 시도 수집
        attemptsToDelete.addAll(problem.attempts.sublist(1));
        deletedCount += problem.attempts.length - 1;
      }
    }

    // 미완등 문제 처리 - 모든 시도 수집
    for (final problem in uncompletedProblems) {
      attemptsToDelete.addAll(problem.attempts);
      deletedCount += problem.attempts.length;
    }

    // 수집된 모든 시도 영상을 한 번에 삭제
    if (attemptsToDelete.isNotEmpty) {
      await _galleryService.deleteVideosFromGallery(attemptsToDelete);
    }

    return deletedCount;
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
