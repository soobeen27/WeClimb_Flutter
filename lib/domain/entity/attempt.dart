class Attempt {
  final String id;
  final String videoPath;
  final String? thumbnailPath;
  final DateTime createdAt;

  Attempt({
    required this.id,
    required this.videoPath,
    this.thumbnailPath,
    required this.createdAt,
  });

  Attempt copyWith({
    String? id,
    String? videoPath,
    String? thumbnailPath,
    DateTime? createdAt,
  }) {
    return Attempt(
      id: id ?? this.id,
      videoPath: videoPath ?? this.videoPath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
