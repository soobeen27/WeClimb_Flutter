import 'package:flutter/material.dart' show Alignment;

abstract class VideoProcessorRepository {
  /// 비디오를 주어진 비율로 자릅니다.
  Future<String> cropVideoToAspectRatio(String videoPath, dynamic aspectRatio, Alignment alignment);

  /// 썸네일을 주어진 비율로 자릅니다.
  Future<String> cropThumbnailToAspectRatio(String thumbnailPath, dynamic aspectRatio, Alignment alignment);
  
  /// 지정된 시간에 비디오 썸네일을 생성합니다.
  Future<String?> generateThumbnail({
    required String videoPath,
    required String outputDir,
    required int timeMs,
    required double cropX,
    required double cropY,
    required double cropWidth,
    required double cropHeight,
    required String originalAspectRatio,
  });
} 