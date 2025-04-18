import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:uuid/uuid.dart';

class _CurrentRecordingState {
  final int recordCount;
  final String? uid;
  final String? gymName;
  final String grade;
  final String hold;
  final DateTime? date;
  final int? tryTimes;
  final bool? finish;
  final int? satisfaction;
  final bool isUpdate;
  final List<BoulderProblem> boulderProblem;

  _CurrentRecordingState({
    required this.recordCount,
    this.uid,
    this.gymName,
    this.grade = 'init',
    this.hold = 'init',
    this.date,
    this.tryTimes,
    this.finish,
    this.satisfaction,
    this.isUpdate = false,
    required this.boulderProblem,
  });

  _CurrentRecordingState copyWith({
    int? recordCount,
    String? uid,
    String? gymName,
    String? grade,
    String? hold,
    DateTime? date,
    int? tryTimes,
    bool? finish,
    int? satisfaction,
    bool? isUpdate,
    List<BoulderProblem>? boulderProblem,
  }) {
    return _CurrentRecordingState(
      recordCount: recordCount ?? this.recordCount,
      uid: uid ?? this.uid,
      gymName: gymName ?? this.gymName,
      grade: grade ?? this.grade,
      hold: hold ?? this.hold,
      date: date ?? this.date,
      tryTimes: tryTimes ?? this.tryTimes,
      finish: finish ?? this.finish,
      satisfaction: satisfaction ?? this.satisfaction,
      isUpdate: isUpdate ?? this.isUpdate,
      boulderProblem: boulderProblem ?? this.boulderProblem,
    );
  }
}

class _CurrentRecordingNotifier extends Notifier<_CurrentRecordingState> {
  @override
  _CurrentRecordingState build() {
    return _CurrentRecordingState(
      recordCount: 0,
      boulderProblem: [],
      tryTimes: 1,
      satisfaction: 5,
      date: DateTime.now(),
      isUpdate: false,
      grade: 'init',
      hold: 'init',
    );
  }

  void init() {
    state = _CurrentRecordingState(
      recordCount: 0,
      boulderProblem: [],
      tryTimes: 1,
      satisfaction: 5,
      date: DateTime.now(),
      isUpdate: false,
      grade: 'init',
      hold: 'init',
    );
  }

  void newRecord() {
    final currentState = state;
    if (currentState == null) {
      state = _CurrentRecordingState(
        recordCount: 1,
        isUpdate: false,
        boulderProblem: [],
        tryTimes: 1,
        grade: 'init',
        hold: 'init',
      );
    } else {
      finishCurrentRecord();
    }
  }

  void setUpdateProblem(bool isToday, BoulderProblem problem) {
    final currentState = state;
    state = currentState.copyWith(
      uid: problem.uid,
      gymName: problem.gymName,
      grade: problem.grade,
      hold: problem.hold,
      tryTimes: problem.tryTimes,
      finish: problem.finish,
      satisfaction: problem.finish ? problem.satisfaction : null,
      isUpdate: true,
    );
    if (isToday) {
      final currentProblems = state.boulderProblem;
      currentProblems.removeWhere((element) => element.uid == problem.uid);
      final currentRecordCount = state.recordCount;
      state = state.copyWith(
        boulderProblem: currentProblems,
        recordCount: currentRecordCount - 1,
      );
    }
  }

  void setGym(String gymName) {
    state = state.copyWith(gymName: gymName);
  }

  void setGrade(String grade) {
    state = state.copyWith(grade: grade);
  }

  void setHold(String hold) {
    state = state.copyWith(hold: hold);
  }

  void setDate(DateTime date) {
    state = state.copyWith(date: date);
  }

  void setTryTimes(int tryTimes) {
    state = state.copyWith(tryTimes: tryTimes);
  }

  void setFinish(bool finish) {
    state = state.copyWith(finish: finish);
  }

  void setSatisfaction(int satisfaction) {
    state = state.copyWith(satisfaction: satisfaction);
  }

  bool validateCurrentRecord() {
    final currentState = state;
    if (currentState.gymName == null ||
        currentState.grade == 'init' ||
        currentState.hold == 'init' ||
        currentState.tryTimes == null ||
        currentState.date == null ||
        currentState.finish == null) {
      return false;
    }
    if (currentState.finish == true && currentState.satisfaction == null) {
      return false;
    }
    return true;
  }

  void finishCurrentRecord() {
    final currentState = state;
    if (currentState == null) {
      state = _CurrentRecordingState(
        recordCount: 1,
        boulderProblem: [],
        tryTimes: 1,
        isUpdate: false,
        grade: 'init',
        hold: 'init',
      );
    } else {
      if (currentState.gymName == null ||
          currentState.grade == 'init' ||
          currentState.hold == 'init' ||
          currentState.tryTimes == null ||
          currentState.date == null ||
          currentState.finish == null ||
          currentState.satisfaction == null) {
        return;
      }
      final newBoulderProblem = BoulderProblem(
        uid: currentState.uid ?? Uuid().v4(),
        gymName: currentState.gymName!,
        grade: currentState.grade,
        hold: currentState.hold,
        tryTimes: currentState.tryTimes!,
        date: currentState.date!,
        finish: currentState.finish!,
        satisfaction: currentState.finish! ? currentState.satisfaction! : null,
      );
      state = currentState.copyWith(
        boulderProblem: [...currentState.boulderProblem, newBoulderProblem],
        grade: 'init',
        hold: 'init',
        tryTimes: 1,
        date: DateTime.now(),
        satisfaction: 5,
        recordCount: currentState.recordCount + 1,
        isUpdate: false,
      );

      // state = _CurrentRecordingState(
      //   recordCount: currentState.recordCount + 1,
      //   boulderProblem: [...currentState.boulderProblem, newBoulderProblem],
      //   grade: 'init',
      //   hold: 'init',
      //   tryTimes: 1,
      //   date: DateTime.now(),
      //   satisfaction: 0,
      //   isUpdate: false,
      // );
    }
  }
}

final currentRecordingProvider =
    NotifierProvider<_CurrentRecordingNotifier, _CurrentRecordingState>(
      () => _CurrentRecordingNotifier(),
    );
