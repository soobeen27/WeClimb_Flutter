import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/presentation/pages/user_page/model/sum_problem.dart';
import 'package:weclimb_revive/presentation/providers/user_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/sum_list_item.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/grade_item.dart';

class UserState {
  final List<SumProblem> sumProblems;
  final List<BoulderProblem> recordProblems;
  final List<BoulderProblem> passProblems;
  final User? user;

  UserState({
    required this.sumProblems,
    required this.recordProblems,
    required this.passProblems,
    required this.user,
  });

  UserState copyWith({
    List<SumProblem>? sumProblems,
    List<BoulderProblem>? recordProblems,
    List<BoulderProblem>? passProblems,
    User? user,
  }) {
    return UserState(
      sumProblems: sumProblems ?? this.sumProblems,
      recordProblems: recordProblems ?? this.recordProblems,
      passProblems: passProblems ?? this.passProblems,
      user: user ?? this.user,
    );
  }
}

class UserViewModel extends AutoDisposeAsyncNotifier<UserState> {
  late User user;

  @override
  Future<UserState> build() async {
    final userData = await ref.read(userProvider.future);
    print(userData);
    final initialState = UserState(
      sumProblems: [],
      recordProblems: [],
      passProblems: [],
      user: userData,
    );

    // 초기 상태 설정 후 바로 sumProblems 업데이트
    final problems = userData.recordedProblems ?? [];
    final now = DateTime.now();
    final dateProblems =
        problems
            .where(
              (problem) =>
                  problem.date.year == now.year &&
                  problem.date.month == now.month,
            )
            .toList();

    final groupedByGym = _groupProblemsByGym(dateProblems);
    final sumProblems = _createSumProblems(groupedByGym);

    return initialState.copyWith(sumProblems: sumProblems);
  }

  void updateSumProblems(DateTime selectedDate) {
    if (state.value == null || state.value?.user == null) return;

    final problems = state.value!.user!.recordedProblems ?? [];
    final dateProblems =
        problems
            .where(
              (problem) =>
                  problem.date.year == selectedDate.year &&
                  problem.date.month == selectedDate.month,
            )
            .toList();

    final groupedByGym = _groupProblemsByGym(dateProblems);
    final sumProblems = _createSumProblems(groupedByGym);

    print(sumProblems);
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

  List<SumProblem> _createSumProblems(
    Map<String, List<BoulderProblem>> groupedProblems,
  ) {
    return groupedProblems.entries.map((entry) {
      final gymName = entry.key;
      final problems = entry.value;

      return SumProblem(
        gymName: gymName,
        visit: _calculateVisitCount(problems),
        done: _calculateCompleteCount(problems),
        gradeItems:
            _createGradeItems(problems).entries
                .map((e) => GradeItem(difficulty: e.key, count: e.value))
                .toList(),
      );
    }).toList();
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

  Map<String, int> _createGradeItems(List<BoulderProblem> problems) {
    final gradeCount = <String, int>{};
    for (var problem in problems) {
      gradeCount[problem.grade] = (gradeCount[problem.grade] ?? 0) + 1;
    }
    return gradeCount;
  }
}

final userViewModelProvider =
    AutoDisposeAsyncNotifierProvider<UserViewModel, UserState>(
      () => UserViewModel(),
    );
