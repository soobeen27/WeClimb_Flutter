import 'package:weclimb_revive/domain/entity/attempt.dart';

class BoulderProblem {
  final String uid;
  final String gymName;
  final String grade;
  final String hold;
  final int tryTimes;
  final bool finish;
  final int? satisfaction;
  final DateTime date;
  final List<Attempt> attempts; // 이전 호환성을 위해 유지

  const BoulderProblem({
    required this.uid,
    required this.gymName,
    required this.grade,
    required this.hold,
    required this.tryTimes,
    required this.date,
    required this.finish,
    this.satisfaction,
    this.attempts = const [],
  });

  BoulderProblem copyWith({
    String? uid,
    String? gymName,
    String? grade,
    String? hold,
    int? tryTimes,
    DateTime? date,
    bool? finish,
    int? satisfaction,
    List<Attempt>? attempts,
  }) {
    return BoulderProblem(
      uid: uid ?? this.uid,
      gymName: gymName ?? this.gymName,
      grade: grade ?? this.grade,
      hold: hold ?? this.hold,
      tryTimes: tryTimes ?? this.tryTimes,
      date: date ?? this.date,
      finish: finish ?? this.finish,
      satisfaction: satisfaction ?? this.satisfaction,
      attempts: attempts ?? this.attempts,
    );
  }
}
