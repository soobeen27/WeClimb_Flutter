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
    final currentProblems = state.value ?? [];
    final updateProblems = <BoulderProblem>[];
    final newProblems = <BoulderProblem>[];

    for (var problem in problems) {
      if (currentProblems.any((p) => p.uid == problem.uid)) {
        final existingProblem = currentProblems.firstWhere(
          (p) => p.uid == problem.uid,
        );
        final updatedProblem = problem.copyWith(
          tryTimes: problem.tryTimes + existingProblem.tryTimes,
        );
        updateProblems.add(updatedProblem);
        continue;
      } else {
        newProblems.add(problem);
      }
    }

    if (updateProblems.isNotEmpty) {
      await ref
          .watch(updateBoulderProblemUsecaseProvider)
          .execute(userUID, updateProblems);
    }

    if (newProblems.isNotEmpty) {
      await ref
          .watch(createBoulderProblemsUsecaseProvider)
          .execute(userUID, newProblems);
    }

    final updatedProblems = List<BoulderProblem>.from(currentProblems);

    for (var problem in updateProblems) {
      final index = updatedProblems.indexWhere((p) => p.uid == problem.uid);
      if (index != -1) {
        updatedProblems[index] = problem;
      }
    }

    updatedProblems.addAll(newProblems);
    updatedProblems.sort((a, b) => b.date.compareTo(a.date));
    state = AsyncData<List<BoulderProblem>>(updatedProblems);
  }

  Future<void> deleteBoulderProblem(String uid) async {
    await ref.watch(deleteBoulderProblemUsecaseProvider).execute(uid);
    final currentProblems = state.value ?? [];
    final updatedProblems = currentProblems.where((p) => p.uid != uid).toList();
    updatedProblems.sort((a, b) => b.date.compareTo(a.date));
    state = AsyncData<List<BoulderProblem>>(updatedProblems);
  }
}

final boulderProblemProvider =
    AsyncNotifierProvider<_BoulderProblemNotifier, List<BoulderProblem>>(
      _BoulderProblemNotifier.new,
    );
