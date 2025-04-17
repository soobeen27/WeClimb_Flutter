import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/presentation/pages/user_page/model/record_problem.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/grade_item.dart';
import 'package:weclimb_revive/presentation/providers/gyms_provider.dart';
import 'package:weclimb_revive/presentation/providers/user_provider.dart';
import 'package:weclimb_revive/presentation/providers/boulder_problem_provider.dart';

class UserState {
  final User? user;
  final List<RecordProblem> sumProblems;
  final List<RecordProblem> recordProblems;
  final List<RecordProblem> passProblems;

  UserState({
    required this.user,
    required this.sumProblems,
    required this.recordProblems,
    required this.passProblems,
  });

  UserState copyWith({
    User? user,
    List<RecordProblem>? sumProblems,
    List<RecordProblem>? recordProblems,
    List<RecordProblem>? passProblems,
  }) {
    return UserState(
      user: user ?? this.user,
      sumProblems: sumProblems ?? this.sumProblems,
      recordProblems: recordProblems ?? this.recordProblems,
      passProblems: passProblems ?? this.passProblems,
    );
  }
}

class UserViewModel extends AutoDisposeAsyncNotifier<UserState> {
  late User user;

  @override
  Future<UserState> build() async {
    final userData = await ref.read(userProvider.future);
    
    final initialState = UserState(
      sumProblems: [],
      recordProblems: [],
      passProblems: [],
      user: userData,
    );

    state = AsyncData(initialState);

    final problems = await ref.read(boulderProblemProvider.future);
    final now = DateTime.now();
    final dateProblems =
        problems
            .where(
              (problem) =>
                  problem.date.year == now.year &&
                  problem.date.month == now.month &&
                  problem.finish == true,
            )
            .toList();

    final finishedProblems =
        problems.where((problem) => problem.finish).toList();
    final unfinishedProblems =
        problems.where((problem) => !problem.finish).toList();

    final groupedByGym = _groupProblemsByGym(dateProblems);
    final sumProblems = await _createSumProblems(groupedByGym);
    final recordProblems = await _createRecordProblems(finishedProblems);
    final passProblems = await _createRecordProblems(unfinishedProblems);

    return initialState.copyWith(
      sumProblems: sumProblems,
      recordProblems: recordProblems,
      passProblems: passProblems,
    );
  }

  void updateSumProblems(DateTime selectedDate) async {
    if (state.value == null || state.value?.user == null) return;

    final problems = await ref.read(boulderProblemProvider.future);
    final dateProblems =
        problems
            .where(
              (problem) =>
                  problem.date.year == selectedDate.year &&
                  problem.date.month == selectedDate.month,
            )
            .toList();

    final groupedByGym = _groupProblemsByGym(dateProblems);
    final sumProblems = await _createSumProblems(groupedByGym);
    sumProblems.removeWhere((result) => result.gradeItems.isEmpty);
    state = AsyncData(state.value!.copyWith(sumProblems: sumProblems));
  }

  Map<String, List<BoulderProblem>> _groupProblemsByGym(
    List<BoulderProblem> problems,
  ) {
    final grouped = <String, List<BoulderProblem>>{};
    for (var problem in problems) {
      if (!grouped.containsKey(problem.gymName)) {
        grouped[problem.gymName] = [];
      }
      grouped[problem.gymName]!.add(problem);
    }
    return grouped;
  }

  Future<List<RecordProblem>> _createSumProblems(
    Map<String, List<BoulderProblem>> groupedProblems,
  ) async {
    final results = <RecordProblem>[];
    for (var entry in groupedProblems.entries) {
      final gymName = entry.key;
      final problems = entry.value;
      final gymProfileUrl = await _getGymProfileUrl(gymName);

      results.add(
        RecordProblem(
          gymName: gymName,
          visit: _calculateVisitCount(problems),
          tryTimes: 0,
          done: _calculateCompleteCount(problems),
          date: null,
          gradeItems: _createGradeItems(problems),
          boulderProblems: problems,
          gym: await _getGym(gymName),
          // gymProfileUrl: gymProfileUrl,
        ),
      );
    }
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
        final gymProfileUrl = await _getGymProfileUrl(gymName);

        results.add(
          RecordProblem(
            gymName: gymName,
            visit: 0,
            tryTimes: _calculateTryTimes(problems),
            done: _calculateCompleteCount(problems),
            date: date,
            gradeItems: _createGradeItems(problems),
            gym: await _getGym(gymName),
            // gymProfileUrl: gymProfileUrl,
            boulderProblems: problems,
          ),
        );
      }
    }

    results.sort((a, b) => b.date!.compareTo(a.date!));
    results.removeWhere((result) => result.gradeItems.isEmpty);
    return results;
  }

  Future<String> _getGymProfileUrl(String gymName) async {
    final gyms = await ref.read(gymsProvider.future);
    return gyms.firstWhere((gym) => gym.name == gymName).profileImageUrl ?? "";
  }

  Future<ClimbingGym> _getGym(String gymName) async {
    final gyms = await ref.read(gymsProvider.future);
    return gyms.firstWhere((gym) => gym.name == gymName);
  }
}

final userViewModelProvider =
    AutoDisposeAsyncNotifierProvider<UserViewModel, UserState>(
      () => UserViewModel(),
    );
