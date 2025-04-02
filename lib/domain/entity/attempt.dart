import 'package:cloud_firestore/cloud_firestore.dart';

class Attempt {
  final String id;
  final String videoPath;
  final String? thumbnailPath;
  final DateTime createdAt;
  final bool? isSuccess;
  final String? assetId;
  final String? croppedVideoPath;
  final bool isProcessing;
  final bool isCropped;
  final String originalAspectRatio;

  Attempt({
    required this.id,
    required this.videoPath,
    this.thumbnailPath,
    required this.createdAt,
    this.isSuccess,
    this.assetId,
    this.croppedVideoPath,
    this.isProcessing = false,
    this.isCropped = false,
    required this.originalAspectRatio,
  });

  Attempt copyWith({
    String? id,
    String? videoPath,
    String? thumbnailPath,
    DateTime? createdAt,
    bool? isSuccess,
    String? assetId,
    String? croppedVideoPath,
    bool? isProcessing,
    bool? isCropped,
    String? originalAspectRatio,
  }) {
    return Attempt(
      id: id ?? this.id,
      videoPath: videoPath ?? this.videoPath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      createdAt: createdAt ?? this.createdAt,
      isSuccess: isSuccess ?? this.isSuccess,
      assetId: assetId ?? this.assetId,
      croppedVideoPath: croppedVideoPath ?? this.croppedVideoPath,
      isProcessing: isProcessing ?? this.isProcessing,
      isCropped: isCropped ?? this.isCropped,
      originalAspectRatio: originalAspectRatio ?? this.originalAspectRatio,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'videoPath': videoPath,
      'thumbnailPath': thumbnailPath,
      'createdAt': Timestamp.fromDate(createdAt),
      'isSuccess': isSuccess,
      'assetId': assetId,
      'croppedVideoPath': croppedVideoPath,
      'isProcessing': isProcessing,
      'isCropped': isCropped,
      'originalAspectRatio': originalAspectRatio,
    };
  }

  factory Attempt.fromMap(Map<String, dynamic> map) {
    return Attempt(
      id: map['id'] as String,
      videoPath: map['videoPath'] as String,
      thumbnailPath: map['thumbnailPath'] as String?,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      isSuccess: map['isSuccess'] as bool?,
      assetId: map['assetId'] as String?,
      croppedVideoPath: map['croppedVideoPath'] as String?,
      isProcessing: map['isProcessing'] as bool? ?? false,
      isCropped: map['isCropped'] as bool? ?? false,
      originalAspectRatio: map['originalAspectRatio'] as String? ?? '16:9',
    );
  }
}
