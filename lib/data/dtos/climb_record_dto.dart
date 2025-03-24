import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimbRevive/domain/entities/climb_record.dart';

class ClimbRecordDto {
  final String uid;         // 문서 ID 겸 사용자 ID
  final String gymName;     // 암장 이름
  final Timestamp date;     // 기록 날짜
  final int tryTimes;       // 시도 횟수
  final String grade;       // 난이도
  final String hold;        // 홀드 색
  final int? satisfaction;  // 만족도 (옵셔널)
  final bool finish;        // 완등 여부

  const ClimbRecordDto({
    required this.uid,
    required this.gymName,
    required this.date,
    required this.tryTimes,
    required this.grade,
    required this.hold,
    this.satisfaction,
    required this.finish,
  });

  // Firestore 문서에서 DTO 생성
  factory ClimbRecordDto.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final satisfactionValue = data['satisfaction'];
    
    return ClimbRecordDto(
      uid: doc.id,  // 문서 ID를 uid로 사용
      gymName: data['gymName'] as String,
      date: data['date'] as Timestamp,
      tryTimes: data['tryTimes'] as int,
      grade: data['grade'] as String,
      hold: data['hold'] as String,
      satisfaction: satisfactionValue != null ? satisfactionValue as int : null,
      finish: data['finish'] as bool,
    );
  }

  // DTO를 Firestore 문서 데이터로 변환
  Map<String, dynamic> toFirestore() {
    final data = {
      'gymName': gymName,
      'date': date,
      'tryTimes': tryTimes,
      'grade': grade,
      'hold': hold,
      'finish': finish,
    };
    
    // satisfaction이 있는 경우에만 추가
    if (satisfaction != null) {
      data['satisfaction'] = satisfaction as int;
    }
    
    return data;
  }

  // DTO를 도메인 엔티티로 변환
  ClimbRecord toEntity() {
    return ClimbRecord(
      uid: uid,
      gymName: gymName,
      date: date.toDate(),
      tryTimes: tryTimes,
      grade: grade,
      hold: hold,
      satisfaction: satisfaction,
      finish: finish,
    );
  }

  // 도메인 엔티티에서 DTO 생성
  factory ClimbRecordDto.fromEntity(ClimbRecord entity) {
    return ClimbRecordDto(
      uid: entity.uid,
      gymName: entity.gymName,
      date: Timestamp.fromDate(entity.date),
      tryTimes: entity.tryTimes,
      grade: entity.grade,
      hold: entity.hold,
      satisfaction: entity.satisfaction,
      finish: entity.finish,
    );
  }
} 