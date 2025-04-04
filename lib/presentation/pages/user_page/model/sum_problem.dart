import 'package:weclimb_revive/presentation/pages/user_page/widgets/grade_item.dart';

class SumProblem {
  final String gymName;
  final int visit;
  final int done;
  final List<GradeItem> gradeItems;

  SumProblem({
    required this.gymName,
    required this.visit,
    required this.done,
    required this.gradeItems,
  });

  SumProblem copyWith({int? visit, int? done, List<GradeItem>? gradeItems}) {
    return SumProblem(
      gymName: gymName,
      visit: visit ?? this.visit,
      done: done ?? this.done,
      gradeItems: gradeItems ?? this.gradeItems,
    );
  }
}
