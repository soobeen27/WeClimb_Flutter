import 'package:weclimbRevive/core/constants/app_constants.dart';
import 'package:weclimbRevive/domain/entities/boulder_problem.dart';

/// 포맷 관련 유틸리티 함수들
class FormatUtils {
  /// 촬영 시간을 mm:ss 형식으로 변환
  static String formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  /// 문제 정보를 문자열로 반환
  static String getProblemInfo(BoulderProblem problem) {
    String diffText = problem.difficulty;
    String holdText = problem.holdColor;

    if (problem.difficulty != AppConstants.defaultDifficulty) {
      diffText = '난이도 ${problem.difficulty}';
    } else {
      diffText = '기본 난이도';
    }

    if (problem.holdColor != AppConstants.defaultHoldColor) {
      holdText = '홀드 ${problem.holdColor}';
    } else {
      holdText = '기본 홀드';
    }

    return '$diffText / $holdText';
  }
}
