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
    // 1:1 비율인 경우 1.0, 16:9 비율인 경우 9/16 등으로 변환
    double ratioValue = 1.0;
    if (aspectRatio == '16:9') {
      ratioValue = 9 / 16;
    } else if (aspectRatio == '4:5') {
      ratioValue = 4 / 5;
    } else if (aspectRatio == '4:3') {
      ratioValue = 3 / 4;
    }
    
    return _videoProcessorRepository.cropVideoToAspectRatio(
      videoPath, 
      ratioValue, 
      alignment
    );
  }

  @override
  Future<String> cropThumbnailToAspectRatio(
    String thumbnailPath, 
    String aspectRatio, 
    Alignment alignment
  ) {
    // 1:1 비율인 경우 1.0, 16:9 비율인 경우 9/16 등으로 변환
    double ratioValue = 1.0;
    if (aspectRatio == '16:9') {
      ratioValue = 9 / 16;
    } else if (aspectRatio == '4:5') {
      ratioValue = 4 / 5;
    } else if (aspectRatio == '4:3') {
      ratioValue = 3 / 4;
    }
    
    return _videoProcessorRepository.cropThumbnailToAspectRatio(
      thumbnailPath, 
      ratioValue, 
      alignment
    );
  }
} 