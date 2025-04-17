import 'dart:core';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:weclimb_revive/presentation/providers/user_provider.dart';

class _BoulderProblemNotifier extends AsyncNotifier<List<BoulderProblem>> {
  @override
  Future<List<BoulderProblem>> build() async {
    final userUID = ref.watch(userProvider).value?.uid;
    if (userUID == null) {
      return [];
    }
    final problems = await ref
        .watch(getBoulderProblemsUsecaseProvider)
        .execute(userUID);
    problems.sort((a, b) => b.date.compareTo(a.date));
    return problems;
  }

  Future<void> createBoulderProblem(BoulderProblem problem) async {
    final userUID = ref.watch(userProvider).value?.uid;
    if (userUID == null) {
      return;
    }
    await ref
        .watch(createBoulderProblemUsecaseProvider)
        .execute(userUID, problem);

    final currentProblems = state.value ?? [];
    final newProblems = List<BoulderProblem>.from([
      ...currentProblems,
      problem,
    ]);
    newProblems.sort((a, b) => b.date.compareTo(a.date));
    state = AsyncData<List<BoulderProblem>>(newProblems);
  }

  Future<void> createBoulderProblems(List<BoulderProblem> problems) async {
    final userUID = ref.watch(userProvider).value?.uid;
    if (userUID == null) {
      return;
    }
    await ref
        .watch(createBoulderProblemsUsecaseProvider)
        .execute(userUID, problems);

    final currentProblems = state.value ?? [];
    final newProblems = List<BoulderProblem>.from([
      ...currentProblems,
      ...problems,
    ]);
    newProblems.sort((a, b) => b.date.compareTo(a.date));
    state = AsyncData<List<BoulderProblem>>(newProblems);
  }

  Future<void> updateBoulderProblem(BoulderProblem problem) async {
    final userUID = ref.watch(userProvider).value?.uid;
    if (userUID == null) {
      return;
    }
    await ref
        .watch(updateBoulderProblemUsecaseProvider)
        .execute(userUID, problem);

    final currentProblems = state.value ?? [];
    final newProblems = List<BoulderProblem>.from(
      currentProblems.map((item) => item.uid == problem.uid ? problem : item),
    );
    newProblems.sort((a, b) => b.date.compareTo(a.date));
    state = AsyncData<List<BoulderProblem>>(newProblems);
  }
}

final boulderProblemProvider =
    AsyncNotifierProvider<_BoulderProblemNotifier, List<BoulderProblem>>(
      _BoulderProblemNotifier.new,
    );
