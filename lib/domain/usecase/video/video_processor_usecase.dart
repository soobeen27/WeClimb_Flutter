import 'package:flutter/material.dart' show Alignment;
import 'package:weclimb_revive/domain/repository/video/video_processor_repository.dart';

abstract class VideoProcessorUsecase {
  /// 비디오를 주어진 비율로 자릅니다.
  Future<String> cropVideoToAspectRatio(
    String videoPath, 
    String aspectRatio,
    Alignment alignment
  );

  /// 썸네일을 주어진 비율로 자릅니다.
  Future<String> cropThumbnailToAspectRatio(
    String thumbnailPath, 
    String aspectRatio,
    Alignment alignment
  );
  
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

class VideoProcessorUsecaseImpl implements VideoProcessorUsecase {
  final VideoProcessorRepository _videoProcessorRepository;

  VideoProcessorUsecaseImpl(this._videoProcessorRepository);

  @override
  Future<String> cropVideoToAspectRatio(
    String videoPath, 
    String aspectRatio,
    Alignment alignment
  ) {
    return _videoProcessorRepository.cropVideoToAspectRatio(videoPath, aspectRatio, alignment);
  }

  @override
  Future<String> cropThumbnailToAspectRatio(
    String thumbnailPath, 
    String aspectRatio,
    Alignment alignment
  ) {
    return _videoProcessorRepository.cropThumbnailToAspectRatio(thumbnailPath, aspectRatio, alignment);
  }
  
  @override
  Future<String?> generateThumbnail({
    required String videoPath,
    required String outputDir,
    required int timeMs,
    required double cropX,
    required double cropY,
    required double cropWidth,
    required double cropHeight,
    required String originalAspectRatio,
  }) {
    return _videoProcessorRepository.generateThumbnail(
      videoPath: videoPath,
      outputDir: outputDir,
      timeMs: timeMs,
      cropX: cropX,
      cropY: cropY,
      cropWidth: cropWidth,
      cropHeight: cropHeight,
      originalAspectRatio: originalAspectRatio,
    );
  }
} 