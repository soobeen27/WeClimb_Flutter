import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/grade_item.dart';

class RecordProblem {
  final String gymName;
  // final String gymProfileUrl;
  final int? visit;
  final int? tryTimes;
  final int? done;
  final DateTime? date;
  final List<GradeItem> gradeItems;
  final List<BoulderProblem> boulderProblems;
  final ClimbingGym gym;

  RecordProblem({
    required this.gymName,
    // required this.gymProfileUrl,
    required this.visit,
    required this.tryTimes,
    required this.done,
    required this.date,
    required this.gradeItems,
    required this.boulderProblems,
    required this.gym,
  });

  RecordProblem copyWith({
    int? visit,
    int? done,
    List<GradeItem>? gradeItems,
    List<BoulderProblem>? boulderProblems,
    ClimbingGym? gym,
  }) {
    return RecordProblem(
      gymName: gymName,
      // gymProfileUrl: gymProfileUrl,
      visit: visit ?? this.visit,
      tryTimes: tryTimes ?? this.tryTimes,
      done: done ?? this.done,
      date: date ?? this.date,
      gradeItems: gradeItems ?? this.gradeItems,
      boulderProblems: boulderProblems ?? this.boulderProblems,
      gym: gym ?? this.gym,
    );
  }
}
