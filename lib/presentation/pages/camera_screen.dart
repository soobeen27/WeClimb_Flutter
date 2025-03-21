import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'dart:async';
import 'package:weclimbRevive/presentation/viewmodels/camera_view_model.dart';
import 'package:weclimbRevive/presentation/pages/problem_list_screen.dart';
import 'package:weclimbRevive/core/constants/app_constants.dart';
import 'package:weclimbRevive/core/constants/color_constants.dart';
import 'package:weclimbRevive/presentation/widgets/filter_buttons.dart';
import 'package:weclimbRevive/presentation/widgets/camera_preview_widget.dart';
import 'package:weclimbRevive/presentation/widgets/dialogs.dart';
import 'package:weclimbRevive/utils/format_utils.dart';
import 'package:weclimbRevive/main.dart'; // cameraViewModelProvider를 가져오기 위해 추가

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> {
  // 촬영 시간 관련 변수
  int _recordingSeconds = 0;
  Timer? _recordingTimer;

  @override
  void initState() {
    super.initState();
    _setupSystemUI();
  }

  /// 시스템 UI 설정
  void _setupSystemUI() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
    );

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
    _stopRecordingTimer();
    super.dispose();
  }

  // 촬영 타이머 시작
  void _startRecordingTimer() {
    _recordingSeconds = 0;
    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (
      timer,
    ) {
      setState(() {
        _recordingSeconds++;
      });
    });
  }

  // 촬영 타이머 정지
  void _stopRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _recordingSeconds = 0;
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(cameraViewModelProvider);

    // 녹화 상태가 변경될 때 타이머 시작/정지
    if (viewModel.isRecording && _recordingTimer == null) {
      _startRecordingTimer();
    } else if (!viewModel.isRecording && _recordingTimer != null) {
      _stopRecordingTimer();
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder<void>(
        future: viewModel.initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return _buildCameraUI(context, viewModel);
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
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
    final topBarHeight = screenHeight * 0.08;
    final captureButtonBottom = screenHeight * 0.09;
    final statusTextBottom = screenHeight * 0.06;
    final captureButtonSize = screenWidth * 0.15;
    final galleryButtonSize = screenWidth * 0.1;
    final filterButtonWidth = screenWidth * 0.16;
    final smallFontSize = screenWidth * 0.033;
    final titleFontSize = screenWidth * 0.045;
    final timerFontSize = screenWidth * 0.035;

    return Stack(
      children: [
        // 카메라 미리보기
        CameraPreviewWidget(
          viewModel: viewModel,
          topPadding: topBarHeight,
          bottomPadding: statusTextBottom + (screenHeight * 0.01),
          titleFontSize: titleFontSize,
        ),

        // 상단 네비게이션 바 영역
        _buildTopBar(topBarHeight, screenHeight),

        // 촬영 시간 표시 (촬영 중일 때만 표시)
        if (viewModel.isRecording)
          _buildRecordingTimer(
            topBarHeight,
            screenHeight,
            screenWidth,
            timerFontSize,
          ),

        // 현재 문제 상태 표시
        _buildProblemInfoText(
          viewModel,
          statusTextBottom,
          smallFontSize,
        ),

        // 갤러리 버튼 (좌측 하단)
        _buildGalleryButton(
          viewModel,
          captureButtonBottom,
          screenHeight,
          screenWidth,
          galleryButtonSize,
        ),

        // 촬영 버튼 (하단 중앙)
        _buildCaptureButton(
          viewModel,
          captureButtonBottom,
          captureButtonSize,
          screenWidth,
        ),

        // 필터 버튼 (우측 하단)
        if (!viewModel.isRecording)
          _buildFilterButtons(
            viewModel,
            captureButtonBottom,
            screenWidth,
            filterButtonWidth,
            smallFontSize,
          ),
      ],
    );
  }

  /// 상단 네비게이션 바
  Widget _buildTopBar(double topBarHeight, double screenHeight) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: topBarHeight,
      child: Container(
        color: Colors.black.withAlpha(128),
        padding: EdgeInsets.only(top: screenHeight * 0.02),
        alignment: Alignment.center,
      ),
    );
  }

  /// 녹화 타이머 표시
  Widget _buildRecordingTimer(
    double topBarHeight,
    double screenHeight,
    double screenWidth,
    double timerFontSize,
  ) {
    return Positioned(
      top: topBarHeight + (screenHeight * 0.02),
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          width: screenWidth * 0.15,
          height: screenHeight * 0.03,
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(screenWidth * 0.01),
          ),
          alignment: Alignment.center,
          child: Text(
            FormatUtils.formatDuration(_recordingSeconds),
            style: TextStyle(
              color: Colors.white,
              fontSize: timerFontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  /// 문제 정보 텍스트
  Widget _buildProblemInfoText(
    CameraViewModel viewModel,
    double statusTextBottom,
    double smallFontSize,
  ) {
    return Positioned(
      bottom: statusTextBottom,
      left: 0,
      right: 0,
      child: Center(
        child: Text(
          viewModel.problems.isNotEmpty
              ? viewModel.shouldCreateNewProblem
                  ? '다음 촬영은 새로운 문제로 생성됩니다.'
                  : '현재 ${viewModel.problems.first.isCompleted ? "[완등]" : "[연습중]"} 문제: ${FormatUtils.getProblemInfo(viewModel.problems.first)} (시도 ${viewModel.problems.first.attempts.length}회)'
              : '새 문제 촬영 준비',
          style: TextStyle(
            color: Colors.white,
            fontSize: smallFontSize,
            fontWeight: FontWeight.bold,
            shadows: const [
              Shadow(
                blurRadius: 3.0,
                color: Colors.black,
                offset: Offset(1.0, 1.0),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 갤러리 버튼
  Widget _buildGalleryButton(
    CameraViewModel viewModel,
    double captureButtonBottom,
    double screenHeight,
    double screenWidth,
    double galleryButtonSize,
  ) {
    return Positioned(
      bottom: captureButtonBottom + (screenHeight * 0.01),
      left: screenWidth * 0.05,
      child: GestureDetector(
        onTap: () => _showVideoList(context, viewModel),
        child: Container(
          width: galleryButtonSize,
          height: galleryButtonSize,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(screenWidth * 0.02),
          ),
          child: Icon(
            Icons.photo_library,
            size: galleryButtonSize * 0.6,
          ),
        ),
      ),
    );
  }

  /// 촬영 버튼
  Widget _buildCaptureButton(
    CameraViewModel viewModel,
    double captureButtonBottom,
    double captureButtonSize,
    double screenWidth,
  ) {
    return Positioned(
      bottom: captureButtonBottom,
      left: (screenWidth - captureButtonSize) / 2,
      child: GestureDetector(
        onTap: () {
          if (viewModel.isRecording) {
            viewModel.stopRecording();
          } else {
            // 기본값 체크
            if (viewModel.isUsingDefaultSettings) {
              _showSettingsRequiredDialog(context);
            } else {
              viewModel.startRecording();
            }
          }
        },
        child: Container(
          width: captureButtonSize,
          height: captureButtonSize,
          decoration: BoxDecoration(
            color: viewModel.isRecording ? Colors.red : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.black,
              width: screenWidth * 0.01,
            ),
          ),
        ),
      ),
    );
  }

  /// 필터 버튼들
  Widget _buildFilterButtons(
    CameraViewModel viewModel,
    double captureButtonBottom,
    double screenWidth,
    double filterButtonWidth,
    double smallFontSize,
  ) {
    return Positioned(
      bottom: captureButtonBottom,
      right: screenWidth * 0.04,
      child: Column(
        children: [
          // 난이도 버튼
          viewModel.currentDifficulty ==
                  AppConstants.defaultDifficulty
              ? FilterButton(
                text: '난이도',
                onTap:
                    () => _showDifficultyDialog(context, viewModel),
                width: filterButtonWidth,
                fontSize: smallFontSize,
              )
              : ColorFilterButton(
                text: viewModel.currentDifficulty,
                color: ColorConstants.getDifficultyColor(
                  viewModel.currentDifficulty,
                ),
                onTap:
                    () => _showDifficultyDialog(context, viewModel),
                width: filterButtonWidth,
                fontSize: smallFontSize,
              ),

          // 홀드 버튼
          viewModel.currentHoldColor == AppConstants.defaultHoldColor
              ? FilterButton(
                text: '홀드',
                onTap: () => _showHoldColorDialog(context, viewModel),
                width: filterButtonWidth,
                fontSize: smallFontSize,
              )
              : ColorFilterButton(
                text: viewModel.currentHoldColor,
                color: ColorConstants.getHoldColor(
                  viewModel.currentHoldColor,
                ),
                onTap: () => _showHoldColorDialog(context, viewModel),
                width: filterButtonWidth,
                fontSize: smallFontSize,
              ),

          // 완등 버튼
          FilterButton(
            text: '완등',
            onTap:
                (viewModel.problems.isEmpty ||
                        viewModel.shouldCreateNewProblem)
                    ? null
                    : () =>
                        _handleCompletedProblem(context, viewModel),
            isEnabled:
                viewModel.problems.isNotEmpty &&
                !viewModel.shouldCreateNewProblem,
            width: filterButtonWidth,
            fontSize: smallFontSize,
          ),

          // NEW 버튼
          FilterButton(
            text: 'New',
            onTap:
                (viewModel.problems.isEmpty ||
                        viewModel.shouldCreateNewProblem)
                    ? null
                    : () => _handleNewProblem(context, viewModel),
            isEnabled:
                viewModel.problems.isNotEmpty &&
                !viewModel.shouldCreateNewProblem,
            width: filterButtonWidth,
            fontSize: smallFontSize,
          ),
        ],
      ),
    );
  }

  // 난이도 선택 다이얼로그
  void _showDifficultyDialog(
    BuildContext context,
    CameraViewModel viewModel,
  ) {
    // 문제가 있고 새 문제로 설정되지 않은 경우 안내 메시지 표시
    if (viewModel.problems.isNotEmpty &&
        !viewModel.shouldCreateNewProblem) {
      _showNewProblemRequiredDialog(context);
      return;
    }

    showColorSelectionDialog(
      context: context,
      title: '난이도 선택',
      colorOptions: ColorConstants.difficultyColors,
      onColorSelected: viewModel.setDifficulty,
    );
  }

  // 홀드 색상 선택 다이얼로그
  void _showHoldColorDialog(
    BuildContext context,
    CameraViewModel viewModel,
  ) {
    // 문제가 있고 새 문제로 설정되지 않은 경우 안내 메시지 표시
    if (viewModel.problems.isNotEmpty &&
        !viewModel.shouldCreateNewProblem) {
      _showNewProblemRequiredDialog(context);
      return;
    }

    showColorSelectionDialog(
      context: context,
      title: '홀드 색상 선택',
      colorOptions: ColorConstants.holdColors,
      onColorSelected: viewModel.setHoldColor,
    );
  }

  // 완등 처리
  void _handleCompletedProblem(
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

    if (!viewModel.hasPermission) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('갤러리 접근 권한이 없습니다. 설정에서 권한을 허용해주세요.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final success = await viewModel.markAsCompleted();

    // await 이후에 BuildContext 사용을 피하기 위해 mounted 체크
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('문제를 완등 처리했습니다. 다음 촬영은 새 문제로 생성됩니다.'),
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('완등 처리에 실패했습니다.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // 새 문제 생성
  void _handleNewProblem(
    BuildContext context,
    CameraViewModel viewModel,
  ) {
    if (viewModel.problems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('촬영된 영상이 없습니다.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // 새 문제 생성 처리
    viewModel.createProblemWithAllAttempts();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('현재 문제는 유지되며, 다음 촬영은 새 문제로 생성됩니다.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // 비디오 목록 보기
  void _showVideoList(
    BuildContext context,
    CameraViewModel viewModel,
  ) {
    // 카메라 일시정지
    viewModel.pauseCamera();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) =>
                ProblemListScreen(problems: viewModel.problems),
      ),
    ).then((_) {
      // 화면으로 돌아오면 카메라 재개
      viewModel.resumeCamera();
    });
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

  // 새 문제 생성 필요 다이얼로그
  void _showNewProblemRequiredDialog(BuildContext context) {
    showAlertDialog(
      context: context,
      title: AppConstants.newProblemRequiredTitle,
      message: AppConstants.newProblemRequiredMessage,
      buttonText: AppConstants.confirmButtonText,
    );
  }
}
