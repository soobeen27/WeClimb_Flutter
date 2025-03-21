import 'package:weclimbRevive/domain/entities/boulder_problem.dart';

class ClimbingSession {
  final DateTime date;
  final String duration;
  final int totalProblems;
  final int completedProblems;
  final int totalAttempts;
  final int deletedVideos;

  const ClimbingSession({
    required this.date,
    required this.duration,
    required this.totalProblems,
    required this.completedProblems,
    required this.totalAttempts,
    required this.deletedVideos,
  });

  // JSON 변환을 위한 팩토리 메서드
  factory ClimbingSession.fromJson(Map<String, dynamic> json) {
    return ClimbingSession(
      date: DateTime.parse(json['date']),
      duration: json['duration'],
      totalProblems: json['totalProblems'],
      completedProblems: json['completedProblems'],
      totalAttempts: json['totalAttempts'],
      deletedVideos: json['deletedVideos'],
    );
  }

  // JSON으로 변환하는 메서드
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'duration': duration,
      'totalProblems': totalProblems,
      'completedProblems': completedProblems,
      'totalAttempts': totalAttempts,
      'deletedVideos': deletedVideos,
    };
  }

  // 등반 문제 목록으로부터 세션 객체 생성
  static ClimbingSession fromProblems({
    required List<BoulderProblem> problems,
    required int deletedVideos,
    required DateTime startTime,
  }) {
    final completedProblems =
        problems.where((p) => p.isCompleted).length;

    int totalAttempts = 0;
    for (final problem in problems) {
      totalAttempts += problem.attempts.length;
    }

    final now = DateTime.now();
    final difference = now.difference(startTime);

    String durationStr;
    int hours = difference.inHours;
    int minutes = difference.inMinutes % 60;

    if (hours > 0) {
      durationStr = '$hours시간 $minutes분';
    } else {
      durationStr = '$minutes분';
    }

    return ClimbingSession(
      date: DateTime.now(),
      duration: durationStr,
      totalProblems: problems.length,
      completedProblems: completedProblems,
      totalAttempts: totalAttempts,
      deletedVideos: deletedVideos,
    );
  }
}
