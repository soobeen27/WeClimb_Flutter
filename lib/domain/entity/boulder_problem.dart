// import 'package:weclimbRevive/domain/entities/attempt.dart';

// class BoulderProblem {
//   final String id;
//   final String name;
//   final String difficulty;
//   final String holdColor;
//   final List<Attempt> attempts;
//   final bool isCompleted;
//   final int? satisfaction;  // 만족도 별점 (1-5)

//   BoulderProblem({
//     required this.id,
//     required this.name,
//     required this.difficulty,
//     required this.holdColor,
//     List<Attempt>? attempts,
//     this.isCompleted = false,
//     this.satisfaction,
//   }) : attempts = attempts ?? [];

//   int get attemptsCount => attempts.length;
//   DateTime get createdAt => attempts.first.createdAt;

//   BoulderProblem copyWith({
//     String? id,
//     String? name,
//     String? difficulty,
//     String? holdColor,
//     List<Attempt>? attempts,
//     bool? isCompleted,
//     int? satisfaction,
//   }) {
//     return BoulderProblem(
//       id: id ?? this.id,
//       name: name ?? this.name,
//       difficulty: difficulty ?? this.difficulty,
//       holdColor: holdColor ?? this.holdColor,
//       attempts: attempts ?? this.attempts,
//       isCompleted: isCompleted ?? this.isCompleted,
//       satisfaction: satisfaction ?? this.satisfaction,
//     );
//   }
// }
