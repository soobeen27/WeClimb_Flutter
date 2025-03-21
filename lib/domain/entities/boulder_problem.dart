import 'package:weclimbRevive/domain/entities/attempt.dart';

class BoulderProblem {
  final String id;
  final String name;
  final String difficulty;
  final String holdColor;
  final List<Attempt> attempts;
  final bool isCompleted;

  BoulderProblem({
    required this.id,
    required this.name,
    required this.difficulty,
    required this.holdColor,
    List<Attempt>? attempts,
    this.isCompleted = false,
  }) : attempts = attempts ?? [];

  int get attemptsCount => attempts.length;
  DateTime get createdAt => attempts.first.createdAt;

  BoulderProblem copyWith({
    String? id,
    String? name,
    String? difficulty,
    String? holdColor,
    List<Attempt>? attempts,
    bool? isCompleted,
  }) {
    return BoulderProblem(
      id: id ?? this.id,
      name: name ?? this.name,
      difficulty: difficulty ?? this.difficulty,
      holdColor: holdColor ?? this.holdColor,
      attempts: attempts ?? this.attempts,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
