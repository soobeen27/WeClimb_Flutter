import 'package:flutter/material.dart';
import 'package:weclimb_revive/core/constants/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'dart:developer' as developer;

/// 앱에서 사용되는 색상 관련 상수
class ColorConstants {
  // 기본 색상 맵
  static const Map<String, Color> baseColors = {
    '흰': Colors.white,
    '하양': Colors.white,
    '빨': Colors.red,
    '빨강': Colors.red,
    '주': Colors.orange,
    '주황': Colors.orange,
    '노': Colors.yellow,
    '노랑': Colors.yellow,
    '연': Color(0xFF90EE90), // 연두색
    '연두': Color(0xFF90EE90),
    '초': Color(0xFF008000), // 진한 초록색
    '초록': Color(0xFF008000),
    '하': Color(0xFF3385FF), // 하늘색/파랑색 통일
    '하늘': Color(0xFF3385FF),
    '파': Color(0xFF3385FF),
    '파랑': Color(0xFF3385FF),
    '보': Colors.purple,
    '보라': Colors.purple,
    '핑': Color(0xFFFF69B4), // 핑크색
    '핑크': Color(0xFFFF69B4),
    '회': Colors.grey,
    '회색': Colors.grey,
    '검': Colors.black,
    '검정': Colors.black,
    '남': Color(0xFF000080), // 남색
    '남색': Color(0xFF000080),
    '갈': Color(0xFF8B4513), // 갈색
    '갈색': Color(0xFF8B4513),
    '기타': Colors.transparent,
  };

  // 난이도 색상 맵 (baseColors에서 짧은 이름 버전만 사용)
  static const Map<String, Color> difficultyColors = {
    '흰': Colors.white,
    '빨': Colors.red,
    '주': Colors.orange,
    '노': Colors.yellow,
    '연': Color(0xFF90EE90),
    '초': Color(0xFF008000),
    '하': Color(0xFF3385FF),
    '파': Color(0xFF3385FF),
    '보': Colors.purple,
    '핑': Color(0xFFFF69B4),
    '회': Colors.grey,
    '검': Colors.black,
    '남': Color(0xFF000080),
    '갈': Color(0xFF8B4513),
  };

  // 홀드 색상 맵 (baseColors에서 긴 이름 버전만 사용)
  static const Map<String, Color> holdColors = {
    '하양': Colors.white,
    '빨강': Colors.red,
    '주황': Colors.orange,
    '노랑': Colors.yellow,
    '초록': Color(0xFF008000),
    '민트': Color(0xFF28D0ED),
    '파랑': Color(0xFF3385FF),
    '보라': Colors.purple,
    '핑크': Color(0xFFFF69B4),
    '회색': Colors.grey,
    '검정': Colors.black,
    '기타': Colors.transparent,
  };

  // 난이도 컬러칩 SVG 경로 맵
  static const Map<String, String> difficultyChipAssets = {
    // 일반 난이도
    '흰': 'assets/chips/ColorsImage/colorWhite.svg',
    '빨': 'assets/chips/ColorsImage/colorRed.svg',
    '주': 'assets/chips/ColorsImage/colorOrange.svg',
    '노': 'assets/chips/ColorsImage/colorYellow.svg',
    '연': 'assets/chips/ColorsImage/colorLightGreen.svg',
    '초': 'assets/chips/ColorsImage/colorGreen.svg',
    '하': 'assets/chips/ColorsImage/colorBlue.svg',
    '파': 'assets/chips/ColorsImage/colorBlue.svg',
    '보': 'assets/chips/ColorsImage/colorPurple.svg',
    '핑': 'assets/chips/ColorsImage/colorPink.svg',
    '회': 'assets/chips/ColorsImage/colorGray.svg',
    '검': 'assets/chips/ColorsImage/colorBlack.svg',
    '남': 'assets/chips/ColorsImage/colorNavy.svg',
    '갈': 'assets/chips/ColorsImage/colorBrown.svg',

    // 에픽클라임 특수 난이도
    '노검': 'assets/chips/ColorsImage/DarkYellow.svg',
    '초검': 'assets/chips/ColorsImage/DarkGreen.svg',
    '파검': 'assets/chips/ColorsImage/DarkBlue.svg',
    '빨검': 'assets/chips/ColorsImage/DarkRed.svg',

    // 훅클라이밍 별 난이도
    '별': 'assets/chips/GradesImage/star.svg',

    // 더클라임 B 홍대점 난이도
    'B1': 'assets/chips/GradesImage/B1.svg',
    'B2': 'assets/chips/GradesImage/B2.svg',
    'B3': 'assets/chips/GradesImage/B3.svg',
    'B4': 'assets/chips/GradesImage/B4.svg',
    'B5': 'assets/chips/GradesImage/B5.svg',
    'B6': 'assets/chips/GradesImage/B6.svg',
    'B7': 'assets/chips/GradesImage/B7.svg',
    'B8': 'assets/chips/GradesImage/B8.svg',
    'B9': 'assets/chips/GradesImage/B9.svg',

    '기타': 'assets/chips/ColorsImage/etc.svg', // 기타는 ETC 칩 사용
  };

  // 홀드 컬러칩 SVG 경로 맵
  static const Map<String, String> holdChipAssets = {
    '하양': 'assets/chips/ColorsImage/colorWhite.svg',
    '빨강': 'assets/chips/ColorsImage/colorRed.svg',
    '주황': 'assets/chips/ColorsImage/colorOrange.svg',
    '노랑': 'assets/chips/ColorsImage/colorYellow.svg',
    '초록': 'assets/chips/ColorsImage/colorGreen.svg',
    '민트': 'assets/chips/ColorsImage/colorMint.svg',
    '파랑': 'assets/chips/ColorsImage/colorBlue.svg',
    '보라': 'assets/chips/ColorsImage/colorPurple.svg',
    '핑크': 'assets/chips/ColorsImage/colorPink.svg',
    '회색': 'assets/chips/ColorsImage/colorGray.svg',
    '검정': 'assets/chips/ColorsImage/colorBlack.svg',
    '기타': 'assets/chips/ColorsImage/etc.svg', // 기타는 ETC 칩 사용
  };

  static const Map<String, String> chipAssets = {
    '흰': 'assets/chips/ColorsImage/colorWhite.svg',
    '빨': 'assets/chips/ColorsImage/colorRed.svg',
    '주': 'assets/chips/ColorsImage/colorOrange.svg',
    '노': 'assets/chips/ColorsImage/colorYellow.svg',
    '연': 'assets/chips/ColorsImage/colorLightGreen.svg',
    '초': 'assets/chips/ColorsImage/colorGreen.svg',
    '하': 'assets/chips/ColorsImage/colorBlue.svg',
    '파': 'assets/chips/ColorsImage/colorBlue.svg',
    '보': 'assets/chips/ColorsImage/colorPurple.svg',
    '핑': 'assets/chips/ColorsImage/colorPink.svg',
    '회': 'assets/chips/ColorsImage/colorGray.svg',
    '검': 'assets/chips/ColorsImage/colorBlack.svg',
    '남': 'assets/chips/ColorsImage/colorNavy.svg',
    '갈': 'assets/chips/ColorsImage/colorBrown.svg',

    // 에픽클라임 특수 난이도
    '노검': 'assets/chips/ColorsImage/DarkYellow.svg',
    '초검': 'assets/chips/ColorsImage/DarkGreen.svg',
    '파검': 'assets/chips/ColorsImage/DarkBlue.svg',
    '빨검': 'assets/chips/ColorsImage/DarkRed.svg',

    // 훅클라이밍 별 난이도
    '별': 'assets/chips/GradesImage/star.svg',

    // 더클라임 B 홍대점 난이도
    'B1': 'assets/chips/GradesImage/gradeB1.svg',
    'B2': 'assets/chips/GradesImage/gradeB2.svg',
    'B3': 'assets/chips/GradesImage/gradeB3.svg',
    'B4': 'assets/chips/GradesImage/gradeB4.svg',
    'B5': 'assets/chips/GradesImage/gradeB5.svg',
    'B6': 'assets/chips/GradesImage/gradeB6.svg',
    'B7': 'assets/chips/GradesImage/gradeB7.svg',
    'B8': 'assets/chips/GradesImage/gradeB8.svg',
    'B9': 'assets/chips/GradesImage/gradeB9.svg',
    '하양': 'assets/chips/ColorsImage/colorWhite.svg',
    '빨강': 'assets/chips/ColorsImage/colorRed.svg',
    '주황': 'assets/chips/ColorsImage/colorOrange.svg',
    '노랑': 'assets/chips/ColorsImage/colorYellow.svg',
    '초록': 'assets/chips/ColorsImage/colorGreen.svg',
    '민트': 'assets/chips/ColorsImage/colorMint.svg',
    '파랑': 'assets/chips/ColorsImage/colorBlue.svg',
    '보라': 'assets/chips/ColorsImage/colorPurple.svg',
    '핑크': 'assets/chips/ColorsImage/colorPink.svg',
    '회색': 'assets/chips/ColorsImage/colorGray.svg',
    '검정': 'assets/chips/ColorsImage/colorBlack.svg',
    '기타': 'assets/chips/ColorsImage/etc.svg',
  };

  /// 텍스트 가독성을 위한 대비색 반환
  static Color getContrastColor(Color color) {
    if (color == Colors.transparent) return Colors.white;
    double luminance = color.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }

  /// 난이도 코드에 해당하는 색상 반환
  static Color getDifficultyColor(String difficulty) {
    // 더클라임 B 홍대점 난이도 처리
    String upperDifficulty = difficulty.toUpperCase();
    if (upperDifficulty.startsWith('B') && upperDifficulty.length == 2) {
      try {
        int level = int.parse(upperDifficulty.substring(1));
        if (level >= 1 && level <= 9) {
          // B1-B9까지 회색에서 검은색으로 점진적으로 진해지도록 설정
          double opacity = 0.3 + (level - 1) * 0.08; // B1: 0.3, B9: 0.94
          return Color.fromRGBO(0, 0, 0, opacity);
        }
      } catch (e) {
        return Colors.grey;
      }
    }
    return difficultyColors[difficulty] ?? Colors.grey;
  }

  /// 홀드 색상 코드에 해당하는 색상 반환
  static Color getHoldColor(String holdColor) {
    return holdColors[holdColor] ?? Colors.grey;
  }

  /// 모든 색상 맵에서 색상 찾기
  static Color getColorFromString(String colorName) {
    return baseColors[colorName] ?? Colors.grey;
  }

  /// 난이도에 해당하는 컬러칩 SVG 경로 반환
  static String? getDifficultyChipAsset(String difficulty) {
    if (difficulty == AppConstants.defaultDifficulty) return null;

    // 더클라임 B 홍대점 난이도인 경우 대문자로 변환
    String upperDifficulty = difficulty.toUpperCase();
    if (kDebugMode) {
      developer.log(
        'getDifficultyChipAsset - difficulty: $difficulty, upperDifficulty: $upperDifficulty',
        name: 'ColorConstants',
      );
    }

    // '별' 난이도 처리
    if (difficulty == '별') {
      String starAssetPath = 'assets/chips/GradesImage/star.svg';
      if (kDebugMode) {
        developer.log(
          'getDifficultyChipAsset - 별 난이도 에셋: $starAssetPath',
          name: 'ColorConstants',
        );
      }
      return starAssetPath;
    }

    // B 시리즈 난이도 처리 (B1-B9)
    if (upperDifficulty.startsWith('B') && upperDifficulty.length == 2) {
      // 직접 파일 경로 생성 - 맵 사용하지 않음
      String assetPath = 'assets/chips/GradesImage/$upperDifficulty.svg';
      if (kDebugMode) {
        developer.log(
          'getDifficultyChipAsset - B 난이도 에셋: $assetPath',
          name: 'ColorConstants',
        );
      }
      return assetPath;
    }

    final asset = difficultyChipAssets[difficulty];
    if (kDebugMode) {
      developer.log(
        'getDifficultyChipAsset - 일반 난이도 에셋: $asset',
        name: 'ColorConstants',
      );
    }
    return asset;
  }

  /// 홀드 색상에 해당하는 컬러칩 SVG 경로 반환
  static String? getHoldChipAsset(String holdColor) {
    if (holdColor == AppConstants.defaultHoldColor) return null;

    // '기타' 홀드색 처리
    if (holdColor == '기타') {
      String etcAssetPath = 'assets/chips/ColorsImage/etc.svg';
      if (kDebugMode) {
        developer.log(
          'getHoldChipAsset - 기타 홀드색 에셋: $etcAssetPath',
          name: 'ColorConstants',
        );
      }
      return etcAssetPath;
    }

    return holdChipAssets[holdColor];
  }
}
