import 'package:weclimbRevive/domain/entity/attempt.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BoulderProblem {
  final String uid;
  final String gymName;
  final String grade;
  final String hold;
  final int tryTimes;
  final bool finish;
  final int? satisfaction;
  final Timestamp date;
  final List<Attempt> attempts; // 이전 호환성을 위해 유지

  BoulderProblem({
    required this.uid,
    required this.gymName,
    required this.grade,
    required this.hold,
    required this.tryTimes,
    required this.date,
    this.finish = false,
    this.satisfaction,
    this.attempts = const [],
  });

  // 이전 방식의 생성자에서 새로운 방식으로 변환하기 위한 factory 생성자
  factory BoulderProblem.fromOldFormat({
    required String id,
    required String name,
    required String difficulty,
    required String holdColor,
    required List<Attempt> attempts,
    required bool isCompleted,
    int? satisfaction,
  }) {
    return BoulderProblem(
      uid: id,
      gymName: name,
      grade: difficulty,
      hold: holdColor,
      tryTimes: attempts.length,
      date: Timestamp.fromDate(attempts.isNotEmpty ? attempts.first.createdAt : DateTime.now()),
      finish: isCompleted,
      satisfaction: satisfaction,
      attempts: attempts,
    );
  }

  // Firestore에서 데이터를 가져오기 위한 factory 생성자
  factory BoulderProblem.fromFirestore(Map<String, dynamic> data) {
    return BoulderProblem(
      uid: data['uid'] ?? '',
      gymName: data['gymName'] ?? '',
      grade: data['grade'] ?? '',
      hold: data['hold'] ?? '',
      tryTimes: data['tryTimes'] ?? 0,
      date: data['date'] ?? Timestamp.now(),
      finish: data['finish'] ?? false,
      satisfaction: data['satisfaction'],
    );
  }

  // Firestore에 저장하기 위한 Map으로 변환
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'gymName': gymName,
      'grade': grade,
      'hold': hold,
      'tryTimes': tryTimes,
      'date': date,
      'finish': finish,
      'satisfaction': satisfaction,
    };
  }

  DateTime get createdAt => date.toDate();

  BoulderProblem copyWith({
    String? uid,
    String? gymName,
    String? grade,
    String? hold,
    int? tryTimes,
    Timestamp? date,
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
