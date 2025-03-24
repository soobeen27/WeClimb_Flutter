class ClimbRecord {
  final String uid;         // 문서 ID 겸 사용자 ID
  final String gymName;     // 암장 이름
  final DateTime date;      // 기록 날짜
  final int tryTimes;       // 시도 횟수
  final String grade;       // 난이도
  final String hold;        // 홀드 색
  final int? satisfaction;  // 만족도 (옵셔널)
  final bool finish;        // 완등 여부

  const ClimbRecord({
    required this.uid,
    required this.gymName,
    required this.date,
    required this.tryTimes,
    required this.grade,
    required this.hold,
    this.satisfaction,
    required this.finish,
  });

  // 객체 복사본 생성 (불변성 유지)
  ClimbRecord copyWith({
    String? uid,
    String? gymName,
    DateTime? date,
    int? tryTimes,
    String? grade,
    String? hold,
    int? satisfaction,
    bool? finish,
  }) {
    return ClimbRecord(
      uid: uid ?? this.uid,
      gymName: gymName ?? this.gymName,
      date: date ?? this.date,
      tryTimes: tryTimes ?? this.tryTimes,
      grade: grade ?? this.grade,
      hold: hold ?? this.hold,
      satisfaction: satisfaction ?? this.satisfaction,
      finish: finish ?? this.finish,
    );
  }

  @override
  String toString() {
    return 'ClimbRecord(uid: $uid, gymName: $gymName, date: $date, '
           'tryTimes: $tryTimes, grade: $grade, hold: $hold, '
           'satisfaction: $satisfaction, finish: $finish)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ClimbRecord &&
           other.uid == uid &&
           other.gymName == gymName &&
           other.date == date &&
           other.tryTimes == tryTimes &&
           other.grade == grade &&
           other.hold == hold &&
           other.satisfaction == satisfaction &&
           other.finish == finish;
  }

  @override
  int get hashCode {
    return Object.hash(
      uid,
      gymName,
      date,
      tryTimes,
      grade,
      hold,
      satisfaction,
      finish,
    );
  }
}