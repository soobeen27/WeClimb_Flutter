import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Alignment;

abstract class VideoProcessorDataSource {
  /// 비디오를 주어진 비율로 자릅니다.
  /// 
  /// [videoPath]: 원본 비디오 경로
  /// [aspectRatio]: 원하는 비율(1:1, 16:9 등) - String 또는 double 타입 가능
  /// [alignment]: 크롭 정렬 위치(중앙에서 위쪽으로 -0.3 등)
  /// 
  /// 반환값: 크롭된 비디오 경로
  Future<String> cropVideoToAspectRatio(String videoPath, dynamic aspectRatio, Alignment alignment);

  /// 썸네일을 주어진 비율로 자릅니다.
  /// 
  /// [thumbnailPath]: 원본 썸네일 경로
  /// [aspectRatio]: 원하는 비율(1:1, 16:9 등) - String 또는 double 타입 가능
  /// [alignment]: 크롭 정렬 위치
  /// 
  /// 반환값: 크롭된 썸네일 경로
  Future<String> cropThumbnailToAspectRatio(String thumbnailPath, dynamic aspectRatio, Alignment alignment);
} 