import 'package:flutter/material.dart' show Alignment;
// import 'package:weclimb_revive/data/data_source/video/video_processor_datasource.dart'; // 이전 타입 주석 처리
import 'package:weclimb_revive/ffmpeg_integration/video_processor.dart'; // 새로운 인터페이스 import
import 'package:weclimb_revive/domain/repository/video/video_processor_repository.dart';
import 'package:path_provider/path_provider.dart'; // path_provider 추가
import 'dart:io'; // Directory 추가

class VideoProcessorRepositoryImpl implements VideoProcessorRepository {
  // 필드 타입을 새로운 VideoProcessor 인터페이스로 변경
  final VideoProcessor _processor;

  // 생성자 파라미터 타입을 VideoProcessor로 변경
  VideoProcessorRepositoryImpl(this._processor);

  @override
  Future<String> cropVideoToAspectRatio(String videoPath, dynamic aspectRatio, Alignment alignment) async {
    // aspectRatio 타입을 String으로 변환 (VideoProcessor 인터페이스가 String을 받음)
    String ratioString;
    if (aspectRatio is double) {
      if (aspectRatio == 1.0) {
        ratioString = '1:1';
      } else if (aspectRatio == (4.0/5.0)) {
        ratioString = '4:5';
      } else {
        ratioString = '16:9'; // 기본값 또는 다른 처리
      }
    } else if (aspectRatio is String) {
      ratioString = aspectRatio;
    } else {
      ratioString = '16:9'; // 기본값 또는 에러 처리
    }

    // 임시 디렉토리 경로 가져오기
    final Directory tempDir = await getTemporaryDirectory();
    final String outputDir = tempDir.path;

    // VideoProcessor의 메서드 호출
    final VideoProcessingResult result = await _processor.cropVideoToAspectRatio(
      videoPath: videoPath,
      aspectRatio: ratioString,
      alignment: alignment,
      outputDir: outputDir, // 임시 디렉토리 경로 전달
    );

    // VideoProcessorRepository 인터페이스는 String을 반환해야 하므로 결과 변환
    if (result.isSuccess && result.outputPath != null) {
      return result.outputPath!; // 성공 시 결과 경로 반환
    } else {
      // 실패 시 에러 처리 또는 기본 경로 반환 (기존 방식 참고)
      print('Video processing failed: ${result.errorMessage ?? 'Unknown error'}');
      // throw Exception(result.errorMessage ?? 'Video processing failed');
      return videoPath; // 실패 시 원본 경로 반환 (기존 로직과 동일하게)
    }
  }

  @override
  Future<String> cropThumbnailToAspectRatio(String thumbnailPath, dynamic aspectRatio, Alignment alignment) {
    // TODO: FFmpegVideoProcessor에 썸네일 크롭 기능 구현 필요
    print('cropThumbnailToAspectRatio is not implemented in FFmpegVideoProcessor yet.');
    return Future.value(thumbnailPath); // 임시로 원본 경로 반환
  }

  @override
  Future<String?> generateThumbnail({
    required String videoPath,
    required String outputDir,
    required int timeMs,
    // 크롭 정보 추가
    required double cropX,
    required double cropY,
    required double cropWidth,
    required double cropHeight,
    required String originalAspectRatio,
  }) async {
    // 주입받은 VideoProcessor 구현체의 generateThumbnail 호출
    return await _processor.generateThumbnail(
      videoPath: videoPath,
      outputDir: outputDir,
      timeMs: timeMs,
      // 크롭 정보 전달
      cropX: cropX,
      cropY: cropY,
      cropWidth: cropWidth,
      cropHeight: cropHeight,
      originalAspectRatio: originalAspectRatio,
    );
  }
} 