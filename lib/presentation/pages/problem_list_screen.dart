import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimbRevive/domain/entities/boulder_problem.dart';
import 'package:weclimbRevive/presentation/viewmodels/problem_list_view_model.dart';
import 'package:weclimbRevive/presentation/viewmodels/camera_view_model.dart';
import 'package:weclimbRevive/presentation/pages/video_preview_screen.dart';
import 'package:weclimbRevive/presentation/pages/problem_detail_screen.dart';
import 'package:weclimbRevive/presentation/pages/climbing_summary_screen.dart';
import 'package:weclimbRevive/presentation/pages/climbing_history_screen.dart';
import 'package:weclimbRevive/core/constants/app_constants.dart';
import 'package:weclimbRevive/core/constants/color_constants.dart';
import 'package:weclimbRevive/main.dart';

class ProblemListScreen extends ConsumerWidget {
  final List<BoulderProblem> problems;

  const ProblemListScreen({super.key, required this.problems});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Riverpod을 사용하여 viewModel 생성
    final viewModel = ref.watch(
      problemListViewModelProvider(problems),
    );

    return _ProblemListView(viewModel: viewModel);
  }
}

class _ProblemListView extends ConsumerWidget {
  final ProblemListViewModel viewModel;

  const _ProblemListView({required this.viewModel});

  // 난이도 색상 가져오기
  Color _getDifficultyColor(String difficulty) {
    final Map<String, Color> difficultyColors = {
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
    return difficultyColors[difficulty] ?? Colors.grey;
  }

  // 홀드 색상 가져오기
  Color _getHoldColor(String holdColor) {
    return ColorConstants.getHoldColor(holdColor);
  }

  // 텍스트 가독성을 위한 대비색 반환
  Color _getContrastColor(Color backgroundColor) {
    return backgroundColor.computeLuminance() > 0.5
        ? Colors.black
        : Colors.white;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 화면 크기 정보 가져오기
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;

    // 동적 크기 계산
    final leadingSize = screenWidth * 0.1; // 리스트 아이템 선두 아이콘 크기
    final holdIndicatorSize = screenWidth * 0.03; // 홀드 색상 표시 원형 크기
    final iconSize = screenWidth * 0.06; // 아이콘 크기
    final smallSpacing = screenWidth * 0.02; // 작은 간격
    final buttonHeight = screenHeight * 0.06; // 버튼 높이
    final buttonWidth = screenWidth * 0.5; // 버튼 너비
    final buttonMargin = screenHeight * 0.02; // 버튼 마진

    // 폰트 크기
    final titleFontSize = screenWidth * 0.045;
    final subtitleFontSize = screenWidth * 0.035;
    final buttonFontSize = screenWidth * 0.04;

    // 간격용 위젯
    final smallSizedBox = SizedBox(width: smallSpacing);
    final emptySizedBox = SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppConstants.problemListTitle,
          style: TextStyle(fontSize: titleFontSize),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.history, size: iconSize * 0.9),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ClimbingHistoryScreen(),
                ),
              );
            },
            tooltip: AppConstants.historyTooltip,
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: viewModel.problems.length,
        cacheExtent: 500, // 캐시 범위 제한
        addAutomaticKeepAlives: false, // 자동 유지 비활성화 (메모리 최적화)
        itemBuilder: (context, index) {
          final problem = viewModel.problems[index];
          if (problem.attempts.isEmpty)
            return emptySizedBox; // 시도가 없는 문제는 표시하지 않음

          final latestAttempt = problem.attempts.first;

          return ListTile(
            contentPadding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.04,
              vertical: screenHeight * 0.01,
            ),
            leading: Container(
              width: leadingSize,
              height: leadingSize,
              decoration: BoxDecoration(
                color: _getDifficultyColor(problem.difficulty),
                shape: BoxShape.circle,
                border:
                    _getDifficultyColor(problem.difficulty) ==
                            Colors.white
                        ? Border.all(color: Colors.black, width: 1)
                        : null,
              ),
              child: Center(
                child: Text(
                  problem.difficulty,
                  style: TextStyle(
                    color: _getContrastColor(
                      _getDifficultyColor(problem.difficulty),
                    ),
                    fontWeight: FontWeight.bold,
                    fontSize: subtitleFontSize,
                  ),
                ),
              ),
            ),
            title: Text(
              problem.name,
              style: TextStyle(fontSize: subtitleFontSize * 1.1),
            ),
            subtitle: Row(
              children: [
                Text(
                  '시도 횟수: ${problem.attemptsCount}',
                  style: TextStyle(fontSize: subtitleFontSize * 0.9),
                ),
                smallSizedBox,
                Container(
                  width: holdIndicatorSize,
                  height: holdIndicatorSize,
                  decoration: BoxDecoration(
                    color: _getHoldColor(problem.holdColor),
                    shape: BoxShape.circle,
                    border:
                        _getHoldColor(problem.holdColor) ==
                                Colors.white
                            ? Border.all(
                              color: Colors.black,
                              width: 1,
                            )
                            : null,
                  ),
                ),
                smallSizedBox,
                Text(
                  problem.holdColor,
                  style: TextStyle(fontSize: subtitleFontSize * 0.9),
                ),
                smallSizedBox,
                Text(
                  '| ${problem.createdAt.toString().split(' ')[0]}',
                  style: TextStyle(fontSize: subtitleFontSize * 0.9),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  problem.isCompleted
                      ? Icons.check_circle
                      : Icons.check_circle_outline,
                  color:
                      problem.isCompleted
                          ? AppConstants.successColor
                          : AppConstants.secondaryTextColor,
                  size: iconSize,
                ),
                smallSizedBox,
                IconButton(
                  icon: Icon(
                    Icons.play_circle_filled,
                    size: iconSize,
                  ),
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => VideoPreviewScreen(
                              videoPath: latestAttempt.videoPath,
                            ),
                      ),
                    );
                  },
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) =>
                          ProblemDetailScreen(problem: problem),
                ),
              );
            },
          );
        },
      ),
      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        width: buttonWidth,
        height: buttonHeight,
        margin: EdgeInsets.only(bottom: buttonMargin),
        child: ElevatedButton.icon(
          icon: Icon(Icons.check_circle, size: iconSize),
          label: Text(
            AppConstants.finishClimbingText,
            style: TextStyle(
              fontSize: buttonFontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppConstants.successColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.08),
            ),
            splashFactory: NoSplash.splashFactory,
            shadowColor: Colors.transparent,
          ),
          onPressed:
              () => _showFinishWorkoutDialog(context, viewModel, ref),
        ),
      ),
    );
  }

  void _showFinishWorkoutDialog(
    BuildContext context,
    ProblemListViewModel viewModel,
    WidgetRef ref,
  ) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;
    final dialogFontSize = screenWidth * 0.04;

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final videosToDeleteCount = viewModel.videosToDeleteCount;

    // 문제 목록이 비어있는 경우 바로 종료 확인 대화상자를 표시
    if (viewModel.problems.isEmpty) {
      showDialog(
        context: context,
        builder:
            (dialogContext) => AlertDialog(
              title: Text(
                AppConstants.exitClimbingTitle,
                style: TextStyle(fontSize: dialogFontSize * 1.2),
              ),
              content: Text(
                AppConstants.exitClimbingMessage,
                style: TextStyle(fontSize: dialogFontSize),
              ),
              actions: [
                TextButton(
                  child: Text(
                    AppConstants.noButtonText,
                    style: TextStyle(fontSize: dialogFontSize),
                  ),
                  onPressed: () => Navigator.pop(dialogContext),
                ),
                TextButton(
                  child: Text(
                    AppConstants.yesButtonText,
                    style: TextStyle(fontSize: dialogFontSize),
                  ),
                  onPressed: () {
                    Navigator.pop(dialogContext);

                    try {
                      // Riverpod을 사용하여 CameraViewModel 접근
                      final cameraViewModel = ref.read(
                        cameraViewModelProvider,
                      );

                      // 카메라 ViewModel 초기화
                      cameraViewModel.clearAllProblems();
                      cameraViewModel.clearUnassignedAttempts();

                      // 난이도와 홀드 색상 초기화 추가
                      cameraViewModel.resetSettings();

                      // 초기화 성공 메시지 표시
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppConstants.allProblemsResetMessage,
                            style: TextStyle(
                              fontSize: dialogFontSize * 0.9,
                            ),
                          ),
                          duration: Duration(
                            seconds:
                                AppConstants.snackBarDurationSeconds,
                          ),
                          backgroundColor: AppConstants.successColor,
                        ),
                      );
                    } catch (e) {
                      print('초기화 중 오류: $e');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${AppConstants.resetErrorMessage}: $e',
                            style: TextStyle(
                              fontSize: dialogFontSize * 0.9,
                            ),
                          ),
                          backgroundColor: AppConstants.errorColor,
                        ),
                      );
                    }

                    // 카메라 화면으로 돌아가기
                    Navigator.of(
                      context,
                    ).popUntil((route) => route.isFirst);
                  },
                ),
              ],
            ),
      );
      return;
    }

    // 문제가 있는 경우 기존 로직 실행
    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(
              AppConstants.finishWorkoutTitle,
              style: TextStyle(fontSize: dialogFontSize * 1.2),
            ),
            content: Text(
              '운동을 마무리하시겠습니까?\n'
              '완등된 문제는 최신 시도만 유지되고, 미완등 문제는 모두 삭제됩니다.\n'
              '총 $videosToDeleteCount개의 영상이 삭제됩니다.\n\n'
              '등반 기록은 파일로 저장됩니다.',
              style: TextStyle(fontSize: dialogFontSize),
            ),
            actions: [
              TextButton(
                child: Text(
                  AppConstants.noButtonText,
                  style: TextStyle(fontSize: dialogFontSize),
                ),
                onPressed: () => Navigator.pop(dialogContext),
              ),
              TextButton(
                child: Text(
                  AppConstants.yesButtonText,
                  style: TextStyle(fontSize: dialogFontSize),
                ),
                onPressed: () async {
                  Navigator.pop(dialogContext);

                  // 영상 삭제 처리 전에 원본 문제 목록 복사
                  final List<BoulderProblem> originalProblems =
                      List.from(viewModel.problems);

                  // 영상 삭제 처리
                  final deletedCount =
                      await viewModel.cleanupVideos();

                  // 등반 요약 페이지로 이동
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (context) => ClimbingSummaryScreen(
                            problems: originalProblems,
                            deletedVideosCount: deletedCount,
                            onFinish: () {
                              // 카메라 화면으로 돌아갈 때 메모리 초기화
                              print('카메라 화면으로 돌아가기 - 초기화 시작');

                              try {
                                // Riverpod을 사용하여 CameraViewModel 접근
                                final cameraViewModel = ref.read(
                                  cameraViewModelProvider,
                                );

                                // 카메라 ViewModel 초기화 - 문제 목록과 미할당 시도 목록 비우기
                                print(
                                  '문제 목록 초기화 전 개수: ${cameraViewModel.problems.length}',
                                );
                                print(
                                  '미할당 시도 초기화 전 개수: ${cameraViewModel.unassignedAttempts.length}',
                                );

                                cameraViewModel.clearAllProblems();
                                cameraViewModel
                                    .clearUnassignedAttempts();

                                // 난이도와 홀드 색상 초기화 추가
                                cameraViewModel.resetSettings();

                                // 초기화 성공 메시지 표시
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      AppConstants
                                          .allProblemsResetMessage,
                                      style: TextStyle(
                                        fontSize:
                                            dialogFontSize * 0.9,
                                      ),
                                    ),
                                    duration: Duration(
                                      seconds:
                                          AppConstants
                                              .snackBarDurationSeconds,
                                    ),
                                    backgroundColor:
                                        AppConstants.successColor,
                                  ),
                                );

                                print('초기화 완료, 카메라 화면으로 이동');
                              } catch (e) {
                                print('초기화 중 오류: $e');
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${AppConstants.resetErrorMessage}: $e',
                                      style: TextStyle(
                                        fontSize:
                                            dialogFontSize * 0.9,
                                      ),
                                    ),
                                    backgroundColor:
                                        AppConstants.errorColor,
                                  ),
                                );
                              }

                              // 카메라 화면으로 돌아가기
                              Navigator.of(
                                context,
                              ).popUntil((route) => route.isFirst);
                            },
                          ),
                    ),
                  );
                },
              ),
            ],
          ),
    );
  }

  // 영상 정리 확인 다이얼로그
  void _showCleanupDialog(
    BuildContext context,
    ProblemListViewModel viewModel,
    WidgetRef ref,
  ) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final dialogFontSize = screenWidth * 0.04;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            AppConstants.cleanupDialogTitle,
            style: TextStyle(
              fontSize: dialogFontSize * 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.cleanupDialogContent,
                style: TextStyle(fontSize: dialogFontSize),
              ),
              const SizedBox(height: 16),
              Text(
                '삭제할 영상: ${viewModel.videosToDeleteCount}개',
                style: TextStyle(
                  fontSize: dialogFontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                AppConstants.cancelText,
                style: TextStyle(
                  fontSize: dialogFontSize,
                  color: Colors.grey,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                // 확인 누르면 영상 정리 후 요약 화면으로 이동
                Navigator.of(context).pop();

                // 로딩 표시
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (BuildContext context) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  },
                );

                await viewModel.cleanupVideos();

                // 로딩 다이얼로그 닫기
                Navigator.of(context).pop();

                // 클라이밍 요약 화면으로 이동
                _navigateToSummary(context, viewModel, ref);
              },
              child: Text(
                AppConstants.confirmText,
                style: TextStyle(
                  fontSize: dialogFontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // 클라이밍 요약 화면으로 이동
  void _navigateToSummary(
    BuildContext context,
    ProblemListViewModel listViewModel,
    WidgetRef ref,
  ) {
    // 완등된 문제만 필터링
    final completedProblems = listViewModel.completedProblems;

    if (completedProblems.isEmpty) {
      // 완등한 문제가 없으면 메시지 출력
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('완등한 문제가 없습니다.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // 클라이밍 세션 초기화
    final cameraViewModel = ref.read(cameraViewModelProvider);
    cameraViewModel.resetSettings();
    cameraViewModel.setCreateNewProblemFlag(true);

    // 요약 화면으로 이동
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (context) => ClimbingSummaryScreen(
              problems: completedProblems,
              deletedVideosCount: 0, // 기본값 설정
              onFinish: () {
                // 카메라 화면으로 돌아가기
                Navigator.of(
                  context,
                ).popUntil((route) => route.isFirst);
              },
            ),
      ),
    );
  }
}
