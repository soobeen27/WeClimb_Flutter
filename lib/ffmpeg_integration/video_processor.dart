import 'package:flutter/material.dart' show Alignment;

// 비디오 처리 결과 (성공 또는 실패와 메시지 포함)
class VideoProcessingResult {
  final bool isSuccess;
  final String? outputPath;
  final String? errorMessage;

  VideoProcessingResult.success(this.outputPath)
      : isSuccess = true,
        errorMessage = null;

  VideoProcessingResult.failure(this.errorMessage)
      : isSuccess = false,
        outputPath = null;
}

// 비디오 처리 인터페이스
abstract class VideoProcessor {
  /// 주어진 경로의 비디오를 지정된 화면 비율로 크롭합니다.
  ///
  /// [videoPath] 원본 비디오 파일 경로
  /// [aspectRatio] 목표 화면 비율 (예: '1:1', '4:5', '16:9')
  /// [alignment] 크롭 기준 정렬 (예: Alignment.center)
  /// [outputDir] 출력 파일이 저장될 디렉토리 경로
  ///
  /// 반환값: 처리 결과를 담은 [VideoProcessingResult]
  Future<VideoProcessingResult> cropVideoToAspectRatio({
    required String videoPath,
    required String aspectRatio,
    required Alignment alignment,
    required String outputDir,
    // 필요시 추가 옵션 (품질, 코덱 등)
    int? quality,
    String? videoCodec,
    String? audioCodec,
  });

  // TODO: 필요한 다른 비디오 처리 함수 정의 (예: 압축, 형식 변환 등)
} 