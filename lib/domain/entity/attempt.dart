class Attempt {
  final String id;
  final String videoPath;
  final String? thumbnailPath;
  final DateTime createdAt;
  final String? assetId;

  Attempt({
    required this.id,
    required this.videoPath,
    this.thumbnailPath,
    required this.createdAt,
    this.assetId,
  });

  Attempt copyWith({
    String? id,
    String? videoPath,
    String? thumbnailPath,
    DateTime? createdAt,
    String? assetId,
  }) {
    return Attempt(
      id: id ?? this.id,
      videoPath: videoPath ?? this.videoPath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      createdAt: createdAt ?? this.createdAt,
      assetId: assetId ?? this.assetId,
    );
  }
}
