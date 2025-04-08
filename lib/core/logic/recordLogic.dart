import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/presentation/pages/user_page/model/record_problem.dart';
import 'package:weclimb_revive/presentation/providers/user_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/grade_item.dart';
import 'package:weclimb_revive/presentation/providers/gyms_provider.dart';

class RecordLogic {
  final Ref ref;

  RecordLogic({required this.ref});

  Future<String> getGymProfileUrl(String gymName) async {
    final gyms = await ref.read(gymsProvider.future);
    return gyms.firstWhere((gym) => gym.name == gymName).profileImageUrl ?? "";
  }

  Future<List<RecordProblem>> _createRecordProblems(
    List<BoulderProblem> problems,
  ) async {
    final groupedByDate = <DateTime, Map<String, List<BoulderProblem>>>{};

    for (var problem in problems) {
      final date = DateTime(
        problem.date.year,
        problem.date.month,
        problem.date.day,
      );

      groupedByDate.putIfAbsent(date, () => {});
      groupedByDate[date]!.putIfAbsent(problem.gymName, () => []);
      groupedByDate[date]![problem.gymName]!.add(problem);
    }

    final results = <RecordProblem>[];

    for (var dateEntry in groupedByDate.entries) {
      final date = dateEntry.key;
      final gymMap = dateEntry.value;

      for (var gymEntry in gymMap.entries) {
        final gymName = gymEntry.key;
        final problems = gymEntry.value;
        final gymProfileUrl = await getGymProfileUrl(gymName);

        results.add(
          RecordProblem(
            gymName: gymName,
            visit: 0,
            tryTimes: _calculateTryTimes(problems),
            done: _calculateCompleteCount(problems),
            date: date,
            gradeItems: _createGradeItems(problems),
            gymProfileUrl: gymProfileUrl,
            boulderProblems: problems,
          ),
        );
      }
    }

    results.sort((a, b) => b.date!.compareTo(a.date!));
    results.removeWhere((result) => result.gradeItems.isEmpty);
    return results;
  }

  int _calculateVisitCount(List<BoulderProblem> problems) {
    return problems
        .map((p) => DateTime(p.date.year, p.date.month, p.date.day))
        .toSet()
        .length;
  }

  int _calculateCompleteCount(List<BoulderProblem> problems) {
    return problems.where((p) => p.finish).length;
  }

  int _calculateTryTimes(List<BoulderProblem> problems) {
    var tryTimes = 0;
    problems.where((p) => p.tryTimes > 0).forEach((p) {
      tryTimes += p.tryTimes;
    });
    return tryTimes;
  }

  List<GradeItem> _createGradeItems(List<BoulderProblem> problems) {
    final gradeCount = <String, int>{};
    for (var problem in problems) {
      gradeCount[problem.grade] = (gradeCount[problem.grade] ?? 0) + 1;
    }
    return gradeCount.entries
        .map((e) => GradeItem(difficulty: e.key, count: e.value))
        .toList();
  }
}
