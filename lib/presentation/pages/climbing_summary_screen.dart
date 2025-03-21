import 'package:flutter/material.dart';
import 'package:weclimbRevive/domain/entities/boulder_problem.dart';
import 'package:weclimbRevive/domain/entities/climbing_session.dart';
import 'package:weclimbRevive/data/datasources/session_storage_service.dart';
import 'package:weclimbRevive/core/constants/app_constants.dart';

class ClimbingSummaryScreen extends StatefulWidget {
  final List<BoulderProblem> problems;
  final int deletedVideosCount;
  final VoidCallback onFinish;

  const ClimbingSummaryScreen({
    super.key,
    required this.problems,
    required this.deletedVideosCount,
    required this.onFinish,
  });

  @override
  State<ClimbingSummaryScreen> createState() =>
      _ClimbingSummaryScreenState();
}

class _ClimbingSummaryScreenState
    extends State<ClimbingSummaryScreen> {
  late String climbingDuration;
  late int totalProblems;
  late int completedProblems;
  late int totalAttempts;

  @override
  void initState() {
    super.initState();

    // 등반 요약 정보 계산
    totalProblems = widget.problems.length;
    completedProblems =
        widget.problems.where((p) => p.isCompleted).length;

    // 총 시도 횟수 계산
    totalAttempts = 0;
    for (final problem in widget.problems) {
      totalAttempts += problem.attempts.length;
    }

    // 총 등반 시간 계산
    DateTime? oldestCreatedAt;
    for (final problem in widget.problems) {
      if (problem.attempts.isNotEmpty) {
        final problemCreatedAt = problem.createdAt;
        if (oldestCreatedAt == null ||
            problemCreatedAt.isBefore(oldestCreatedAt)) {
          oldestCreatedAt = problemCreatedAt;
        }
      }
    }

    climbingDuration = '정보 없음';
    if (oldestCreatedAt != null) {
      final now = DateTime.now();
      final duration = now.difference(oldestCreatedAt);

      int hours = duration.inHours;
      int minutes = duration.inMinutes % 60;

      if (hours > 0) {
        climbingDuration = '$hours시간 $minutes분';
      } else {
        climbingDuration = '$minutes분';
      }
    }

    // 등반 기록 저장
    _saveClimbingSession(
      context: context,
      totalProblems: totalProblems,
      completedProblems: completedProblems,
      totalAttempts: totalAttempts,
      duration: climbingDuration,
      deletedVideos: widget.deletedVideosCount,
      startTime: oldestCreatedAt ?? DateTime.now(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 화면 크기 정보 가져오기
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;

    // 동적 크기 계산
    final largePadding = screenWidth * 0.06; // 큰 패딩
    final padding = screenWidth * 0.04; // 기본 패딩
    final smallPadding = screenWidth * 0.02; // 작은 패딩
    final iconSize = screenWidth * 0.07; // 아이콘 크기
    final buttonHeight = screenHeight * 0.07; // 버튼 높이
    final borderRadius = screenWidth * 0.04; // 테두리 둥글기

    // 폰트 크기
    final titleFontSize = screenWidth * 0.055;
    final subtitleFontSize = screenWidth * 0.045;
    final bodyFontSize = screenWidth * 0.04;
    final buttonFontSize = screenWidth * 0.045;

    // 간격용 위젯
    final divider = Divider(height: padding);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppConstants.climbingSummaryTitle,
          style: TextStyle(fontSize: titleFontSize),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: EdgeInsets.all(largePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppConstants.todaysSummaryTitle,
              style: TextStyle(
                fontSize: titleFontSize,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: screenHeight * 0.03),

            // 등반 요약 카드
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              child: Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  children: [
                    _buildSummaryItem(
                      icon: Icons.access_time,
                      title: '총 등반 시간',
                      value: climbingDuration,
                      fontSize: bodyFontSize,
                      iconSize: iconSize,
                    ),
                    divider,
                    _buildSummaryItem(
                      icon: Icons.format_list_numbered,
                      title: '시도한 문제 개수',
                      value: '$totalProblems 문제',
                      fontSize: bodyFontSize,
                      iconSize: iconSize,
                    ),
                    divider,
                    _buildSummaryItem(
                      icon: Icons.check_circle,
                      title: '완등한 문제 개수',
                      value: '$completedProblems 문제',
                      valueColor: AppConstants.successColor,
                      fontSize: bodyFontSize,
                      iconSize: iconSize,
                    ),
                    divider,
                    _buildSummaryItem(
                      icon: Icons.replay,
                      title: '총 시도 횟수',
                      value: '$totalAttempts 회',
                      fontSize: bodyFontSize,
                      iconSize: iconSize,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: screenHeight * 0.03),

            // 영상 정리 정보
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              child: Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.videoCleanupResultTitle,
                      style: TextStyle(
                        fontSize: subtitleFontSize,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: smallPadding),
                    Text(
                      '총 ${widget.deletedVideosCount}개의 영상이 정리되었습니다.',
                      style: TextStyle(
                        fontSize: bodyFontSize,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: smallPadding),
                    Text(
                      '완등된 문제 $completedProblems개의 영상이 갤러리에 유지됩니다.',
                      style: TextStyle(
                        fontSize: bodyFontSize,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            // 확인 버튼
            SizedBox(
              width: double.infinity,
              height: buttonHeight,
              child: ElevatedButton(
                onPressed: widget.onFinish,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.successColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      borderRadius * 0.75,
                    ),
                  ),
                ),
                child: Text(
                  AppConstants.confirmButtonText,
                  style: TextStyle(
                    fontSize: buttonFontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            // 화면 하단에 여백 추가
            SizedBox(height: screenHeight * 0.04),
          ],
        ),
      ),
    );
  }

  // 세션 저장 메서드
  Future<void> _saveClimbingSession({
    required BuildContext context,
    required int totalProblems,
    required int completedProblems,
    required int totalAttempts,
    required String duration,
    required int deletedVideos,
    required DateTime startTime,
  }) async {
    try {
      print('등반 세션 저장 시작: $totalProblems 문제, $completedProblems 완등');

      final session = ClimbingSession(
        date: DateTime.now(),
        duration: duration,
        totalProblems: totalProblems,
        completedProblems: completedProblems,
        totalAttempts: totalAttempts,
        deletedVideos: deletedVideos,
      );

      final sessionStorage = SessionStorageService();
      print('세션 저장 서비스 생성됨, 저장 시작...');
      final result = await sessionStorage.saveSession(session);
      print('세션 저장 결과: $result');

      if (result) {
        if (mounted) {
          // 저장 성공 메시지 표시
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppConstants.sessionSavedMessage,
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width * 0.04,
                ),
              ),
              duration: Duration(
                seconds: AppConstants.snackBarDurationSeconds,
              ),
              backgroundColor: AppConstants.successColor,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppConstants.sessionSaveFailedMessage,
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width * 0.04,
                ),
              ),
              backgroundColor: AppConstants.errorColor,
            ),
          );
        }
      }
    } catch (e) {
      print('세션 저장 오류: $e');

      if (mounted) {
        // 저장 실패 메시지 표시
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '등반 기록 저장 중 오류가 발생했습니다: $e',
              style: TextStyle(
                fontSize: MediaQuery.of(context).size.width * 0.04,
              ),
            ),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String title,
    required String value,
    Color? valueColor,
    required double fontSize,
    required double iconSize,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: fontSize * 0.5),
      child: Row(
        children: [
          Icon(icon, size: iconSize, color: Colors.blue),
          SizedBox(width: fontSize),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: fontSize * 1.1,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
