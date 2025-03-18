class Attempt {
  final String id;
  final String videoPath;
  final String? thumbnailPath;
  final DateTime createdAt;
  final int? durationSeconds;

  Attempt({
    required this.id,
    required this.videoPath,
    this.thumbnailPath,
    required this.createdAt,
    this.durationSeconds,
  });

  Attempt copyWith({
    String? id,
    String? videoPath,
    String? thumbnailPath,
    DateTime? createdAt,
    int? durationSeconds,
  }) {
    return Attempt(
      id: id ?? this.id,
      videoPath: videoPath ?? this.videoPath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      createdAt: createdAt ?? this.createdAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
    );
  }
}
