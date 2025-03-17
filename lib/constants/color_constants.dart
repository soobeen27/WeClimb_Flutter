import 'package:flutter/material.dart';

/// 앱에서 사용되는 색상 관련 상수
class ColorConstants {
  // 난이도 색상 맵
  static const Map<String, Color> difficultyColors = {
    '빨': Colors.red,
    '주': Colors.orange,
    '노': Colors.yellow,
    '초': Colors.green,
    '파': Colors.blue,
    '남': Colors.indigo,
    '보': Colors.purple,
    '검': Colors.black,
    '흰': Colors.white,
  };

  // 홀드 색상 맵 (난이도와 동일하지만 확장성을 위해 분리)
  static const Map<String, Color> holdColors = {
    '빨': Colors.red,
    '주': Colors.orange,
    '노': Colors.yellow,
    '초': Colors.green,
    '파': Colors.blue,
    '보': Colors.purple,
    '검': Colors.black,
    '흰': Colors.white,
  };

  /// 텍스트 가독성을 위한 대비색 반환
  static Color getContrastColor(Color backgroundColor) {
    return backgroundColor.computeLuminance() > 0.5
        ? Colors.black
        : Colors.white;
  }

  /// 난이도 코드에 해당하는 색상 반환
  static Color getDifficultyColor(String difficulty) {
    return difficultyColors[difficulty] ?? Colors.grey;
  }

  /// 홀드 색상 코드에 해당하는 색상 반환
  static Color getHoldColor(String holdColor) {
    return holdColors[holdColor] ?? Colors.grey;
  }
}
