import 'package:flutter/material.dart';

/// 앱 전체에서 사용되는 상수들
class AppConstants {
  // 파일 이름
  static const String sessionsFileName = 'climbing_sessions.json';

  // 메시지
  static const String sessionSavedMessage = '등반 기록이 파일에 저장되었습니다';
  static const String sessionSaveFailedMessage = '등반 기록 저장에 실패했습니다';
  static const String allProblemsResetMessage = '모든 문제가 초기화되었습니다';
  static const String noSessionsMessage = '등반 기록이 없습니다';
  static const String sessionsWillAppearMessage =
      '등반을 완료하면 여기에 기록이 표시됩니다';
  static const String allSessionsDeletedMessage = '모든 등반 기록이 삭제되었습니다';
  static const String sessionLoadErrorMessage =
      '등반 기록을 불러오는 중 오류가 발생했습니다';
  static const String sessionDeleteErrorMessage =
      '기록 삭제 중 오류가 발생했습니다';
  static const String resetErrorMessage = '초기화 중 오류가 발생했습니다';
  static const String settingsRequiredMessage =
      '난이도와 홀드색 모두 설정해야 촬영이 가능합니다';
  static const String exitClimbingTitle = '등반 종료';
  static const String exitClimbingMessage = '등반을 종료하시겠습니까?';
  static const String newProblemRequiredMessage =
      '완등 또는 NEW 버튼을 눌러 새로운 문제를 설정해주세요';
  static const String newProblemRequiredTitle = '새 문제 생성 필요';
  static const String cleanupDialogTitle = '영상 정리';
  static const String cleanupDialogContent =
      '완등된 문제는 최신 시도만 유지하고, 미완등 문제는 모두 삭제합니다.';

  // 기본값
  static const String defaultDifficulty = '난이도';
  static const String defaultHoldColor = '홀드색';
  static const String defaultAspectRatio = '16:9';

  // 카메라 비율 관련
  static const List<String> aspectRatios = ['16:9', '4:3', '1:1'];
  static const Map<String, double> aspectRatioValues = {
    '16:9': 9 / 16, // 세로 모드에서는 반대로 설정
    '4:3': 3 / 4,
    '1:1': 1 / 1,
  };

  // 제목
  static const String climbingHistoryTitle = '등반 기록';
  static const String climbingSummaryTitle = '등반 요약';
  static const String problemListTitle = '볼더링 문제 목록';
  static const String deleteConfirmTitle = '기록 삭제';
  static const String finishWorkoutTitle = '운동 마무리';
  static const String todaysSummaryTitle = '오늘의 등반 요약';
  static const String videoCleanupResultTitle = '영상 정리 결과';
  static const String settingsRequiredTitle = '설정 필요';

  // 버튼 텍스트
  static const String refreshTooltip = '새로고침';
  static const String deleteTooltip = '모든 기록 삭제';
  static const String historyTooltip = '등반 기록';
  static const String confirmButtonText = '확인';
  static const String cancelButtonText = '취소';
  static const String deleteButtonText = '삭제';
  static const String yesButtonText = '네';
  static const String noButtonText = '아니오';
  static const String finishClimbingText = '등반 완료';
  static const String cancelText = '취소';
  static const String confirmText = '확인';

  // 숫자 상수
  static const double defaultPadding = 16.0;
  static const double largePadding = 20.0;
  static const double smallPadding = 8.0;
  static const double tinyPadding = 4.0;
  static const double defaultIconSize = 24.0;
  static const double largeIconSize = 28.0;
  static const double hugeIconSize = 64.0;
  static const double defaultBorderRadius = 10.0;
  static const double largeBorderRadius = 16.0;
  static const double buttonBorderRadius = 30.0;
  static const int snackBarDurationSeconds = 2;
  static const int maxSessionsToStore = 50;

  // 시간 관련
  static const String hourMinuteFormat = 'H시간 m분';
  static const String minuteOnlyFormat = 'm분';
  static const String dateTimeFormat = 'yyyy년 MM월 dd일 HH:mm';

  // 색상
  static const Color successColor = Colors.green;
  static const Color errorColor = Colors.red;
  static const Color primaryTextColor = Colors.black87;
  static const Color secondaryTextColor = Colors.grey;

  // 스타일
  static const TextStyle titleStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle subtitleStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle bodyTextStyle = TextStyle(fontSize: 16);

  static const TextStyle labelTextStyle = TextStyle(
    color: Colors.grey,
  );

  static const TextStyle valueTextStyle = TextStyle(
    fontWeight: FontWeight.w500,
  );

  static const TextStyle smallTextStyle = TextStyle(
    fontSize: 12,
    color: Color(0xFF9E9E9E), // Colors.grey[600]
  );

  static const TextStyle buttonTextStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );
}

class SnackBarConfig {
  static SnackBar create({
    required String content,
    Duration? duration,
  }) {
    return SnackBar(
      content: Text(content),
      duration: duration ?? const Duration(seconds: 2),
    );
  }
}
