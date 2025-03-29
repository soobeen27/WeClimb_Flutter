import 'package:flutter/material.dart' show Alignment;
import 'package:weclimbRevive/data/data_source/video/video_processor_datasource.dart';
import 'package:weclimbRevive/domain/repository/video/video_processor_repository.dart';

class VideoProcessorRepositoryImpl implements VideoProcessorRepository {
  final VideoProcessorDataSource _dataSource;

  VideoProcessorRepositoryImpl(this._dataSource);

  @override
  Future<String> cropVideoToAspectRatio(String videoPath, dynamic aspectRatio, Alignment alignment) {
    return _dataSource.cropVideoToAspectRatio(videoPath, aspectRatio, alignment);
  }

  @override
  Future<String> cropThumbnailToAspectRatio(String thumbnailPath, dynamic aspectRatio, Alignment alignment) {
    return _dataSource.cropThumbnailToAspectRatio(thumbnailPath, aspectRatio, alignment);
  }
} 