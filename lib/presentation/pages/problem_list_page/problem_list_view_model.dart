import 'package:flutter/foundation.dart';
import 'package:weclimbRevive/domain/entity/boulder_problem.dart';
import 'package:weclimbRevive/domain/entity/attempt.dart';
import 'package:weclimbRevive/domain/usecase/gallery/gallery_usecase.dart';
import 'package:weclimbRevive/domain/entity/climbing_gym.dart';

class ProblemListViewModel extends ChangeNotifier {
  final List<BoulderProblem> _problems;
  final GalleryUsecase _galleryUsecase;
  ClimbingGym? _selectedGym;

  ProblemListViewModel({
    required List<BoulderProblem> problems,
    required GalleryUsecase galleryUsecase,
    ClimbingGym? selectedGym,
  }) : _problems = problems,
       _galleryUsecase = galleryUsecase,
       _selectedGym = selectedGym;

  List<BoulderProblem> get problems => _problems;
  ClimbingGym? get selectedGym => _selectedGym;

  void setSelectedGym(ClimbingGym? gym) {
    _selectedGym = gym;
    notifyListeners();
  }

  // 완등된 문제 목록 반환
  List<BoulderProblem> get completedProblems {
    return _problems.where((problem) => problem.isCompleted).toList();
  }

  // 미완등 문제 목록 반환
  List<BoulderProblem> get uncompletedProblems {
    return _problems.where((problem) => !problem.isCompleted).toList();
  }

  // 삭제할 영상 개수 계산
  int get videosToDeleteCount {
    int count = 0;

    // 완등된 문제: 마지막 시도를 제외한 모든 이전 시도
    for (final problem in completedProblems) {
      if (problem.attempts.length > 1) {
        final deleteCount = problem.attempts.length - 1;
        count += deleteCount;
      }
    }

    // 미완등 문제: 모든 시도
    for (final problem in uncompletedProblems) {
      final deleteCount = problem.attempts.length;
      count += deleteCount;
    }

    return count;
  }

  /// 영상 정리 - 완등된 문제는 마지막 시도만 남기고, 미완등 문제는 전부 삭제
  Future<int> cleanupVideos(List<Attempt> attemptsToDelete) async {
    if (attemptsToDelete.isEmpty) {
      return 0;
    }

    // 수집된 모든 시도 영상을 한 번에 삭제
    final success = await _galleryUsecase.deleteVideosFromGallery(attemptsToDelete);
    
    if (success) {
      return attemptsToDelete.length;
    }

    return 0;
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
