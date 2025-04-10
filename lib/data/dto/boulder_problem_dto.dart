import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

/// BoulderProblem 엔티티와 Firestore 데이터 간의 변환을 담당하는 DTO 클래스
class BoulderProblemDTO {
  /// Firestore 데이터를 BoulderProblem 엔티티로 변환
  static BoulderProblem fromFirestore(Map<String, dynamic> data) {
    return BoulderProblem(
      uid: data['uid'] ?? '',
      gymName: data['gymName'] ?? '',
      grade: data['grade'] ?? '',
      hold: data['hold'] ?? '',
      tryTimes: data['tryTimes'] ?? 0,
      date: data['date'] != null 
          ? (data['date'] as Timestamp).toDate() 
          : DateTime.now(),
      finish: data['finish'] ?? false,
      satisfaction: data['satisfaction'],
    );
  }

  /// BoulderProblem 엔티티를 Firestore 데이터로 변환
  static Map<String, dynamic> toFirestore(BoulderProblem problem) {
    return {
      'uid': problem.uid,
      'gymName': problem.gymName,
      'grade': problem.grade,
      'hold': problem.hold,
      'tryTimes': problem.tryTimes,
      'date': Timestamp.fromDate(problem.date),
      'finish': problem.finish,
      'satisfaction': problem.satisfaction,
    };
  }
} 