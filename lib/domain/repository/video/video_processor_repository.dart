import 'package:flutter/material.dart' show Alignment;

abstract class VideoProcessorRepository {
  /// 비디오를 주어진 비율로 자릅니다.
  Future<String> cropVideoToAspectRatio(String videoPath, dynamic aspectRatio, Alignment alignment);

  /// 썸네일을 주어진 비율로 자릅니다.
  Future<String> cropThumbnailToAspectRatio(String thumbnailPath, dynamic aspectRatio, Alignment alignment);
} 