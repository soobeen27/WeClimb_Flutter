import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/providers/providers.dart';
import 'package:weclimb_revive/presentation/providers/boulder_problem_provider.dart';
import 'package:weclimb_revive/presentation/pages/problem_list_page/problem_list_screen.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_view_model.dart';
import 'package:weclimb_revive/core/constants/app_constants.dart';
import 'package:weclimb_revive/core/constants/color_constants.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/widgets/filter_buttons.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/widgets/camera_preview_widget.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/widgets/dialogs.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/widgets/bottom_sheets.dart';
import 'package:weclimb_revive/utils/format_utils.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/presentation/pages/current_problem_videos_page/current_problem_videos_screen.dart';
import 'package:flutter/services.dart';
import 'dart:developer' as developer;
import 'package:weclimb_revive/presentation/pages/camera_page/widgets/top_bar.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/widgets/recording_timer.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/widgets/gallery_button.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/widgets/recording_buttons.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/widgets/capture_button.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/widgets/filter_button_stack.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/widgets/zoom_indicator.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/widgets/history_button.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/widgets/history_bottom_sheet.dart';

class CameraPage extends ConsumerStatefulWidget {
  final ClimbingGym? selectedGym;

  const CameraPage({
    super.key,
    this.selectedGym,
  });

  @override
  ConsumerState<CameraPage> createState() => CameraPageState();
}

class CameraPageState extends ConsumerState<CameraPage> with WidgetsBindingObserver {
  // 앱 상태 감지를 위한 시간 기록 변수
  DateTime? _lastPausedTime;

  @override
  void initState() {
    super.initState();
    
    // 앱 생명주기 관찰자 등록
    WidgetsBinding.instance.addObserver(this);
    
    _setupSystemUI();
    
    // 위젯 트리 빌드 완료 후 초기화 실행
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      
      // Future로 래핑하여 Widget Tree 빌드와 분리
      Future(() {
        if (!mounted) return;
        
        final viewModel = ref.read(cameraViewModelProvider);
        if (widget.selectedGym != null) {
          viewModel.selectGym(widget.selectedGym!);
        }
        
        // 초기화 시작
        viewModel.initialize().catchError((error) {
          if (mounted) {
            _showErrorDialog(error.toString());
          }
        });
      });
    });
  }
  
  // 앱 생명주기 상태 변경 감지
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final viewModel = ref.read(cameraViewModelProvider);
    
    switch (state) {
      case AppLifecycleState.paused:
        // 앱이 백그라운드로 갈 때 시간 기록
        _lastPausedTime = DateTime.now();
        viewModel.pauseCamera();
        print('앱 상태: 일시정지됨');
        break;
        
      case AppLifecycleState.resumed:
        // 앱이 다시 포그라운드로 돌아올 때
        if (_lastPausedTime != null) {
          final pauseDuration = DateTime.now().difference(_lastPausedTime!);
          print('백그라운드 유지 시간: ${pauseDuration.inSeconds}초');
          
          // 3분(180초) 이상 백그라운드에 있었으면 카메라 재초기화
          if (pauseDuration.inSeconds > 180) {
            print('장시간 비활성화 감지: 카메라 재초기화 시작');
            viewModel.reinitializeCamera();
          } else {
            viewModel.resumeCamera();
          }
        }
        break;
        
      case AppLifecycleState.inactive:
        // 앱이 비활성 상태일 때 (예: 전화가 왔을 때)
        print('앱 상태: 비활성화됨');
        break;
        
      case AppLifecycleState.detached:
        // 앱이 완전히 종료될 때
        print('앱 상태: 분리됨');
        break;
        
      default:
        break;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // 시스템 메모리 압박 상황에서 이미지 캐시 정리
    PaintingBinding.instance.imageCache.maximumSize = 50;
    PaintingBinding.instance.imageCache.maximumSizeBytes = 50 * 1024 * 1024; // 50MB로 제한
  }

  /// 시스템 UI 설정
  void _setupSystemUI() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
      overlays: [],
    );

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  @override
  void dispose() {
    // 앱 생명주기 관찰자 제거
    WidgetsBinding.instance.removeObserver(this);
    
    // 시스템 UI 원복
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: SystemUiOverlay.values,
    );
    
    // 방향 제한 해제
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cameraViewModel = ref.watch(cameraViewModelProvider);

    // 녹화 상태 변경 감지 및 타이머 처리를 ViewModel에 위임
    cameraViewModel.checkRecordingStatus();

    return WillPopScope(
      onWillPop: () async {
        if (cameraViewModel.isRecording) {
          return false;  // 녹화 중에는 뒤로가기 비활성화
        }
        
        // 다이얼로그를 표시하고 사용자 선택을 기다림
        bool shouldPop = false;
        await showDialog(
          context: context,
          builder: (BuildContext dialogContext) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '운동을 종료할까요?',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '지금까지의 기록을 저장하고 종료합니다.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[800],
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              Navigator.of(dialogContext).pop(); // 다이얼로그 닫기
                            },
                            child: Container(
                              height: 56,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[400]!),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  '계속하기',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              shouldPop = true;
                              Navigator.of(dialogContext).pop();
                              final problems = cameraViewModel.problems;
                              if (problems.isNotEmpty) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProblemListScreen(
                                      problems: problems,
                                      navigateToHomeAfterComplete: true,
                                    ),
                                  ),
                                );
                              } else {
                                Navigator.of(context).pushNamedAndRemoveUntil('/homepage', (route) => false);
                              }
                            },
                            child: Container(
                              height: 56,
                              decoration: BoxDecoration(
                                color: Color(0xFF8726E3),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  '종료하기',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
        
        return shouldPop;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: cameraViewModel.isInitialized
            ? _buildCameraUI(context, cameraViewModel)
            : Container(
                color: Colors.black,
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        color: Colors.white,
                      ),
                      SizedBox(height: 16),
                      Text(
                        '카메라 초기화 중...',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildCameraUI(
    BuildContext context,
    CameraViewModel viewModel,
  ) {
    // 화면 크기 정보
    final size = MediaQuery.of(context).size;
    final screenHeight = size.height;
    final screenWidth = size.width;

    // UI 요소 크기 계산
    final topBarHeight = screenHeight * 0.08;  // 네비게이션 바 높이를 8%로 복원
    final safeAreaTopPadding = MediaQuery.of(context).padding.top;
    final cameraTopPadding = topBarHeight + safeAreaTopPadding;  // safe area를 고려한 카메라 미리보기 시작 위치
    final captureButtonBottom = screenHeight * 0.09;
    final captureButtonSize = screenWidth * 0.15;
    final galleryButtonSize = screenWidth * 0.11;
    final filterButtonWidth = screenWidth * 0.16;
    final smallFontSize = screenWidth * 0.033;
    final titleFontSize = screenWidth * 0.045;
    final timerFontSize = screenWidth * 0.035;

    return Stack(
      children: [
        // 카메라 미리보기
        CameraPreviewWidget(
          viewModel: viewModel,
          topPadding: cameraTopPadding,
          bottomPadding: captureButtonBottom + (screenHeight * 0.02),
          titleFontSize: titleFontSize,
        ),

        // 상단 네비게이션 바 영역
        CameraTopBar(
          topBarHeight: topBarHeight,
          screenHeight: screenHeight,
          onExitPressed: () => _showExitDialog(context, viewModel),
          onNewProblemPressed: () => _handleNewProblem(context, viewModel),
          onAspectRatioPressed: () {},
        ),

        // 촬영 시간 표시 (촬영 중일 때만 표시)
        if (viewModel.isRecording)
          RecordingTimer(
            topBarHeight: topBarHeight,
            screenHeight: screenHeight,
            screenWidth: screenWidth,
            timerFontSize: timerFontSize,
            recordingSeconds: viewModel.recordingSeconds,
          ),

        // 갤러리 버튼 (좌측 하단)
        if (!viewModel.isRecording)
          GalleryButton(
            captureButtonBottom: captureButtonBottom,
            screenHeight: screenHeight,
            screenWidth: screenWidth,
            galleryButtonSize: galleryButtonSize,
            onGalleryPressed: () => _handleGalleryButtonPressed(context, viewModel),
            onProblemSelected: (problem) => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CurrentProblemVideosScreen(
                  problem: problem,
                ),
              ),
            ),
          ),

        // 촬영 버튼 또는 녹화 중 버튼들
        if (viewModel.isRecording)
          RecordingButtons(
            captureButtonBottom: captureButtonBottom,
            screenHeight: screenHeight,
            screenWidth: screenWidth,
            buttonSize: captureButtonSize,
            onRecordingComplete: () => _handleRecordingComplete(context, viewModel),
          )
        else
          CaptureButton(
            captureButtonBottom: captureButtonBottom,
            captureButtonSize: captureButtonSize,
            screenWidth: screenWidth,
            onSettingsRequired: () => _showSettingsRequiredDialog(context),
          ),

        // 필터 버튼 (우측 하단)
        if (!viewModel.isRecording)
          FilterButtonStack(
            captureButtonBottom: captureButtonBottom,
            screenWidth: screenWidth,
            filterButtonWidth: filterButtonWidth,
            smallFontSize: smallFontSize,
            onDifficultyPressed: () => _showDifficultyDialog(context, viewModel),
            onHoldColorPressed: () => _showHoldColorDialog(context, viewModel),
            onNewProblemPressed: () => _handleNewProblem(context, viewModel),
          ),

        // 줌 인디케이터 (촬영 버튼 위)
        if (!viewModel.isRecording)
          ZoomIndicator(
            captureButtonBottom: captureButtonBottom,
            screenWidth: screenWidth,
          ),

        // 히스토리 버튼 (좌측 하단)
        if (!viewModel.isRecording && viewModel.shouldCreateNewProblem)
          Positioned(
            right: 24,
            bottom: captureButtonBottom + (captureButtonSize - galleryButtonSize) / 2,
            child: Consumer(
              builder: (context, ref, _) {
                // selectedGym은 providers.dart에서 정의된 프로바이더 사용
                final selectedGym = viewModel.selectedGym;
                
                // boulderProblemProvider의 데이터 접근
                return ref.watch(boulderProblemProvider).when(
                  data: (problems) {
                    if (selectedGym != null && problems.isNotEmpty) {
                      // 한달 이내의 패스된 문제들 필터링
                      final oneMonthAgo = DateTime.now().subtract(const Duration(days: 30));
                      final passProblems = problems.where((p) => 
                        !p.finish && // 패스된 문제 (finish=false)
                        p.date.isAfter(oneMonthAgo) && // 한달 이내
                        p.gymName == selectedGym.name // 현재 선택된 암장
                      ).toList();

                      // 패스된 문제가 있을 경우만 히스토리 버튼 표시
                      if (passProblems.isNotEmpty) {
                        return HistoryButton(
                          captureButtonBottom: captureButtonBottom,
                          screenHeight: screenHeight,
                          screenWidth: screenWidth,
                          buttonSize: galleryButtonSize,
                          onHistoryPressed: () => _showHistoryBottomSheet(context, selectedGym),
                        );
                      }
                    }
                    // 패스된 문제가 없으면 공백 표시
                    return const SizedBox.shrink();
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                );
              },
            ),
          ),
      ],
    );
  }

  /// 재시도 처리
  Future<void> _handleRetry(BuildContext context, CameraViewModel viewModel) async {
    await viewModel.stopRecording();
    // TODO: 마지막 촬영 영상 삭제 로직 추가
  }

  // 녹화 완료 처리
  void _handleRecordingComplete(BuildContext context, CameraViewModel viewModel) async {
    try {
      // 녹화 중지 - 이제 백그라운드에서 처리됨
    await viewModel.stopRecording();
    
    if (!mounted) return;

      // 지연 없이 바로 다음 화면으로 전환
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
        isDismissible: false,
        enableDrag: false,
      builder: (context) => CompletionBottomSheet(
        problem: viewModel.problems.first,
        onNextRecord: (satisfaction) async {
          // 비동기 작업 전에 스낵바 먼저 표시
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('문제가 완료 처리되었습니다.'),
              duration: Duration(seconds: 2),
            ),
          );
          
          // 만족도를 입력한 후 문제 완료 처리
          final success = await viewModel.markAsCompleted(satisfaction: satisfaction);
          if (!mounted) return;
          
          if (success) {
            setState(() {});
          } else {
            // 실패한 경우에만 스낵바 표시
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('문제 완료 처리에 실패했습니다.'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
        onFinishWorkout: (satisfaction) async {
          // 만족도를 입력한 후 문제 완료 처리
          final success = await viewModel.markAsCompleted(satisfaction: satisfaction);
          if (!mounted) return;
          
          if (success) {
            // 문제목록 화면으로 이동하고 등반 완료 후 홈 화면으로 이동하도록 설정
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProblemListScreen(
                  problems: viewModel.problems,
                  navigateToHomeAfterComplete: true,
                ),
              ),
            );
          } else {
            // 실패한 경우에만 스낵바 표시
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('문제 완료 처리에 실패했습니다.'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
      ),
    );
    } catch (e) {
      print('녹화 완료 처리 오류: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('녹화 완료 처리 중 오류가 발생했습니다.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  /// 난이도 선택 다이얼로그 표시
  Future<void> _showDifficultyDialog(BuildContext context, CameraViewModel viewModel) async {
    if (viewModel.selectedGym == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 암장을 선택해주세요.')),
      );
      return;
    }

    // 현재 문제의 시도 수가 1 이상인 경우 토스트 메시지 표시
    if (!viewModel.shouldCreateNewProblem && 
        viewModel.currentProblem != null && 
        viewModel.currentProblem!.attempts.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('해당 문제를 넘기고 싶다면 \'패스\'를 눌러주세요'),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    final difficulty = await showColorSelectionDialog(
      context,
      title: '난이도 선택',
      selectedGym: viewModel.selectedGym,
    );

    if (difficulty != null) {
      viewModel.setDifficulty(difficulty);
    }
  }

  /// 홀드 색상 선택 다이얼로그 표시
  Future<void> _showHoldColorDialog(BuildContext context, CameraViewModel viewModel) async {
    // 현재 문제의 시도 수가 1 이상인 경우 토스트 메시지 표시
    if (!viewModel.shouldCreateNewProblem && 
        viewModel.currentProblem != null && 
        viewModel.currentProblem!.attempts.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('해당 문제를 넘기고 싶다면 \'패스\'를 눌러주세요'),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    final holdColor = await showColorSelectionDialog(
      context,
      title: '홀드 색상 선택',
      selectedGym: viewModel.selectedGym,
    );

    if (holdColor != null) {
      viewModel.setHoldColor(holdColor);
    }
  }

  // 새 문제 생성
  void _handleNewProblem(
    BuildContext context,
    CameraViewModel viewModel,
  ) async {
    if (viewModel.problems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('촬영된 영상이 없습니다.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // 패스 확인 다이얼로그 표시
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
      child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 제목
                Text(
                  '해당 문제는 패스할까요?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                // 부제목
                Text(
                  '패스해도 나중에 다시 시도할 수 있어요!',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 12),
                // 버튼 영역
                Row(
          children: [
                    // 좀만 더 하기 버튼
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).pop(); // 다이얼로그 닫기
                        },
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[400]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '좀만 더 하기',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    // 새로운 문제 풀기 버튼
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          Navigator.of(context).pop(); // 다이얼로그 닫기

                          // 비동기 작업 전에 스낵바 먼저 표시
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('현재 문제는 패스 처리되었으며, 다음 촬영은 새 문제로 생성됩니다.'),
                              duration: Duration(seconds: 2),
                            ),
                          );

                          // 패스 처리
                          final success = await viewModel.markAsPassed();
                          if (!mounted) return;

                          if (success) {
                            // 썸네일 초기화를 위해 setState 호출
                            setState(() {});
                            // 성공 스낵바는 이미 표시되었으므로 제거
                          } else {
                            // 실패한 경우에만 스낵바 표시
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('패스 처리에 실패했습니다.'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            color: Color(0xFF8726E3), // 보라색 배경
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '새로운 문제 풀기',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleGalleryButtonPressed(BuildContext context, CameraViewModel viewModel) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      builder: (context) => ProblemListBottomSheet(
        problems: viewModel.problems,
        onClose: () => Navigator.pop(context),
        selectedGym: viewModel.selectedGym!,
        onRetryProblem: (problem) {
          viewModel.retryProblem(problem);
        },
      ),
    );
  }

  // 설정 필요 다이얼로그
  void _showSettingsRequiredDialog(BuildContext context) {
    showAlertDialog(
      context: context,
      title: AppConstants.settingsRequiredTitle,
      message: AppConstants.settingsRequiredMessage,
      buttonText: AppConstants.confirmButtonText,
    );
  }

  // 오류 다이얼로그 표시
  void _showErrorDialog(String message) {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
        title: const Text('카메라 초기화 오류'),
        content: Text(message),
                      actions: [
                        TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // 카메라 화면도 닫기
            },
            child: const Text('뒤로가기'),
                        ),
                        TextButton(
                          onPressed: () {
              Navigator.of(context).pop();
              
              // 초기화 재시도
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                
                // Future로 래핑하여 Widget Tree 빌드와 분리
                Future(() {
                  final viewModel = ref.read(cameraViewModelProvider);
                  viewModel.initialize().catchError((error) {
                    if (mounted) {
                      _showErrorDialog(error.toString());
                    }
                  });
                });
              });
            },
            child: const Text('다시 시도'),
          ),
        ],
      ),
    );
  }

  // 상단 X 버튼 클릭 시 다이얼로그
  void _showExitDialog(BuildContext context, CameraViewModel viewModel) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 제목
                Text(
                  '운동을 종료할까요?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                // 부제목
                Text(
                  '지금까지의 기록을 저장하고 종료합니다.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 12),
                // 버튼 영역
                Row(
                  children: [
                    // 계속하기 버튼
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).pop(); // 다이얼로그 닫기
                        },
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[400]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '계속하기',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    // 종료하기 버튼
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          
                          // ViewModel을 통해 세션 종료 처리
                          viewModel.finishSession(ref: ref);
                          
                          final problems = viewModel.problems;
                            if (problems.isNotEmpty) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProblemListScreen(
                                    problems: problems,
                                    navigateToHomeAfterComplete: true,
                                  ),
                                ),
                              );
                            } else {
                            Navigator.of(context).pushNamedAndRemoveUntil('/homepage', (route) => false);
                          }
                        },
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            color: Color(0xFF8726E3), // 보라색 배경
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '종료하기',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
            ),
          ],
        ),
      ),
        );
      },
    );
  }

  void _showHistoryBottomSheet(BuildContext context, ClimbingGym selectedGym) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      builder: (context) => HistoryBottomSheet(
        selectedGym: selectedGym,
        onClose: () => Navigator.pop(context),
        onRetryProblem: (problem) {
          ref.read(cameraViewModelProvider).retryProblem(problem);
        },
      ),
    );
  }
}

