import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'dart:async';
import 'package:weclimbRevive/presentation/providers/providers.dart';
import 'package:weclimbRevive/presentation/pages/problem_list_page/problem_list_screen.dart';
import 'package:weclimbRevive/presentation/pages/camera_page/camera_view_model.dart';
import 'package:weclimbRevive/core/constants/app_constants.dart';
import 'package:weclimbRevive/core/constants/color_constants.dart';
import 'package:weclimbRevive/presentation/pages/camera_page/widgets/filter_buttons.dart';
import 'package:weclimbRevive/presentation/pages/camera_page/widgets/camera_preview_widget.dart';
import 'package:weclimbRevive/presentation/pages/camera_page/widgets/dialogs.dart';
import 'package:weclimbRevive/presentation/pages/camera_page/widgets/bottom_sheets.dart';
import 'package:weclimbRevive/utils/format_utils.dart';
import 'package:weclimbRevive/domain/entity/climbing_gym.dart';
import 'package:weclimbRevive/presentation/pages/current_problem_videos_page/current_problem_videos_screen.dart';
import 'dart:developer' as developer;
import 'dart:io';

class CameraPage extends ConsumerStatefulWidget {
  final ClimbingGym? selectedGym;

  const CameraPage({
    super.key,
    this.selectedGym,
  });

  @override
  ConsumerState<CameraPage> createState() =>  CameraPageState();
}

class  CameraPageState extends ConsumerState<CameraPage> {
  // 촬영 시간 관련 변수
  int _recordingSeconds = 0;
  Timer? _recordingTimer;

  @override
  void initState() {
    super.initState();
    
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
    // 타이머 해제
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _recordingSeconds = 0;
    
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

  // 촬영 타이머 시작
  void _startRecordingTimer() {
    _recordingSeconds = 0;
    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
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
    final cameraViewModel = ref.watch(cameraViewModelProvider);

    // 녹화 상태가 변경될 때 타이머 시작/정지
    if (cameraViewModel.isRecording && _recordingTimer == null) {
      _startRecordingTimer();
    } else if (!cameraViewModel.isRecording && _recordingTimer != null) {
      _stopRecordingTimer();
    }

    return WillPopScope(
      onWillPop: () async {
        if (cameraViewModel.isRecording) {
          return false;  // 녹화 중에는 뒤로가기 비활성화
        }
        // 녹화 중이 아닐 때는 종료 다이얼로그 표시
        _showExitDialog(context, cameraViewModel);
        return false;  // 다이얼로그를 표시하고 뒤로가기는 막음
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

    // 현재 문제의 시도가 있는지 확인
    final bool hasAttempts = !viewModel.shouldCreateNewProblem && 
        viewModel.currentProblem != null && 
        viewModel.currentProblem!.attempts.isNotEmpty;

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
        _buildTopBar(topBarHeight, screenHeight),

        // 촬영 시간 표시 (촬영 중일 때만 표시)
        if (viewModel.isRecording)
          _buildRecordingTimer(
            topBarHeight,
            screenHeight,
            screenWidth,
            timerFontSize,
          ),

        // 갤러리 버튼 (좌측 하단)
        if (!viewModel.isRecording)
          _buildGalleryButton(
            viewModel,
            captureButtonBottom,
            screenHeight,
            screenWidth,
            galleryButtonSize,
          ),

        // 촬영 버튼 또는 녹화 중 버튼들
        if (viewModel.isRecording)
          _buildRecordingButtons(
            viewModel,
            captureButtonBottom,
            screenHeight,
            screenWidth,
            captureButtonSize,
          )
        else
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
    final viewModel = ref.read(cameraViewModelProvider);
    final bool hasAttempts = !viewModel.shouldCreateNewProblem && 
        viewModel.currentProblem != null && 
        viewModel.currentProblem!.attempts.isNotEmpty;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: topBarHeight + MediaQuery.of(context).padding.top,
      child: Container(
        color: Colors.transparent,
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top,
        ),
        alignment: Alignment.center,
        child: Stack(
          children: [
            // X 버튼 또는 뒤로가기 버튼 (좌측 상단)
            if (!viewModel.isRecording)  // 녹화 중이 아닐 때만 표시
              Positioned(
                left: 16,
                top: screenHeight * 0.025,
                child: IconButton(
                  icon: !hasAttempts 
                    ? const Icon(Icons.close, color: Colors.white)
                    : const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    if (hasAttempts) {
                      _handleNewProblem(context, viewModel);
                    } else {
                      _showExitDialog(context, viewModel);
                    }
                  },
                ),
              ),

            // 카메라 비율 변경 버튼 (상단 중앙)
            if (!viewModel.isRecording) // 녹화 중이 아닐 때만 표시
              Positioned(
                top: screenHeight * 0.025,
                left: 0,
                right: 0,
                child: Center(
                  child: InkWell(
                    onTap: () {
                      _showAspectRatioOptions(context, viewModel);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.aspect_ratio,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            viewModel.currentAspectRatio,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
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

  /// 갤러리 버튼
  Widget _buildGalleryButton(
    CameraViewModel viewModel,
    double captureButtonBottom,
    double screenHeight,
    double screenWidth,
    double galleryButtonSize,
  ) {
    // 현재 문제의 시도가 있는지 확인
    final bool hasAttempts = !viewModel.shouldCreateNewProblem && 
        viewModel.currentProblem != null && 
        viewModel.currentProblem!.attempts.isNotEmpty;

    return Positioned(
      bottom: captureButtonBottom + (screenHeight * 0.01),
      left: screenWidth * 0.05,
      child: GestureDetector(
        onTap: () {
          if (hasAttempts) {
            // 현재 문제의 영상 목록 페이지로 이동
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CurrentProblemVideosScreen(
                  problem: viewModel.currentProblem!,
                ),
              ),
            );
          } else {
            _handleGalleryButtonPressed(context, viewModel);
          }
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // 기본 갤러리 버튼
            Container(
              width: galleryButtonSize,
              height: galleryButtonSize,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
                image: hasAttempts && viewModel.currentProblem != null ? DecorationImage(
                  image: viewModel.currentProblem!.attempts.last.thumbnailPath != null
                    ? FileImage(File(viewModel.currentProblem!.attempts.last.thumbnailPath!))
                    : FileImage(File(viewModel.currentProblem!.attempts.last.videoPath)),
                  fit: BoxFit.cover,
                ) : null,
              ),
              child: hasAttempts ? null : Icon(
                Icons.photo_library,
                size: galleryButtonSize * 0.6,
              ),
            ),
            // 시도 횟수를 문제 시도 중일 때만 표시
            if (hasAttempts)
              Positioned(
                top: -10,
                right: -8,
                child: Container(
                  width: galleryButtonSize * 0.55,
                  height: galleryButtonSize * 0.55,
                  decoration: BoxDecoration(
                    color: Color(0xFF8726E3),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 3.0,
                        spreadRadius: 1.0,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${viewModel.currentProblem!.attempts.length}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: galleryButtonSize * 0.28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 녹화 중 버튼들 (완등/재시도)
  Widget _buildRecordingButtons(
    CameraViewModel viewModel,
    double captureButtonBottom,
    double screenHeight,
    double screenWidth,
    double buttonSize,
  ) {
    return Positioned(
      bottom: captureButtonBottom,
      left: 0,
      right: 0,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 녹화종료 버튼 (중앙)
          Positioned(
            child: GestureDetector(
              onTap: () => viewModel.stopRecording(),
              child: Container(
                width: buttonSize,
                height: buttonSize,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.black,
                    width: screenWidth * 0.005,
                  ),
                ),
              ),
            ),
          ),

          // 완등 버튼 (오른쪽)
          Positioned(
            right: screenWidth * 0.1,
            child: GestureDetector(
              onTap: () => _handleRecordingComplete(context, viewModel),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.06,
                  vertical: screenHeight * 0.01,
                ),
                decoration: BoxDecoration(
                  color: Color(0xFF4CD964), // 밝은 녹색
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Transform.translate(
                        offset: Offset(0, 1), // Y축으로 2px 아래
                        child: Text(
                          '완등',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white,
                        size: 16,
                      ),
                    ],
                  ),
                ),
            ),
          ),
        ],
      ),
    );
  }

  /// 재시도 처리
  Future<void> _handleRetry(BuildContext context, CameraViewModel viewModel) async {
    await viewModel.stopRecording();
    // TODO: 마지막 촬영 영상 삭제 로직 추가
  }

  // 녹화 완료 처리
  void _handleRecordingComplete(BuildContext context, CameraViewModel viewModel) async {
    // 먼저 녹화 중지
    await viewModel.stopRecording();
    
    if (!mounted) return;

    // 완등 바텀시트 표시
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,  // 외부 터치로 닫히지 않도록 설정
      enableDrag: false,     // 드래그로도 닫히지 않도록 설정
      builder: (context) => CompletionBottomSheet(
        problem: viewModel.problems.first,
        onNextRecord: (satisfaction) async {
          // 만족도를 입력한 후 문제 완료 처리
          final success = await viewModel.markAsCompleted(satisfaction: satisfaction);
          if (!mounted) return;
          
          if (success) {
            // 썸네일 초기화를 위해 setState 호출
            setState(() {});
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('문제가 완료 처리되었습니다.'),
                duration: Duration(seconds: 2),
              ),
            );
          } else {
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
            // 썸네일 초기화를 위해 setState 호출
            setState(() {});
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
    // 현재 문제의 시도가 있는지 확인
    final bool hasAttempts = !viewModel.shouldCreateNewProblem && 
        viewModel.currentProblem != null && 
        viewModel.currentProblem!.attempts.isNotEmpty;

    final screenHeight = MediaQuery.of(context).size.height;

    return Stack(
      children: [
        if (!hasAttempts)
          Positioned(
            bottom: captureButtonBottom + (screenHeight * 0.2),
            right: screenWidth * 0.04,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // 난이도 버튼
                FilterButton(
                  text: viewModel.currentDifficulty == AppConstants.defaultDifficulty ? '난이도' : '',
                  onTap: () => _showDifficultyDialog(context, viewModel),
                  width: filterButtonWidth,
                  fontSize: smallFontSize,
                  colorChipAsset: viewModel.currentDifficulty == AppConstants.defaultDifficulty 
                    ? null 
                    : ColorConstants.getDifficultyChipAsset(viewModel.currentDifficulty),
                ),

                // 홀드 버튼
                FilterButton(
                  text: viewModel.currentHoldColor == AppConstants.defaultHoldColor ? '홀드' : '',
                  onTap: () => _showHoldColorDialog(context, viewModel),
                  width: filterButtonWidth,
                  fontSize: smallFontSize,
                  colorChipAsset: viewModel.currentHoldColor == AppConstants.defaultHoldColor 
                    ? null 
                    : ColorConstants.getHoldChipAsset(viewModel.currentHoldColor),
                ),
              ],
            ),
          ),
        if (!viewModel.shouldCreateNewProblem && hasAttempts)
          Positioned(
            bottom: captureButtonBottom + (screenHeight * 0.01),
            right: screenWidth * 0.04,
            child: GestureDetector(
              onTap: () => _handleNewProblem(context, viewModel),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Color(0xFF8726E3),
                    width: 1,
                  ),
                ),
                child: Text(
                  '다른문제풀기',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // 에픽클라임 특수 난이도의 테두리 색상 가져오기
  Color _getDifficultyBorderColor(String difficulty) {
    switch (difficulty) {
      case '노검':
        return Colors.yellow;
      case '초검':
        return Color(0xFF008000);
      case '파검':
        return Color(0xFF4FB3E8);
      case '빨검':
        return Colors.red;
      default:
        return Colors.grey;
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
        viewModel.currentProblem!.attempts.length > 0) {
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
        viewModel.currentProblem!.attempts.length > 0) {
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
                          
                          // 패스 처리
                          final success = await viewModel.markAsPassed();
                          if (!mounted) return;

                          if (success) {
                            // 썸네일 초기화를 위해 setState 호출
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('현재 문제는 패스 처리되었으며, 다음 촬영은 새 문제로 생성됩니다.'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          } else {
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

  bool _canChangeSettings(CameraViewModel viewModel) {
    return viewModel.problems.isEmpty || viewModel.shouldCreateNewProblem;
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
                            Navigator.of(context).popUntil((route) => route.isFirst);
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

  // 카메라 비율 옵션 표시
  void _showAspectRatioOptions(BuildContext context, CameraViewModel viewModel) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '화면 비율 선택',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...viewModel.availableAspectRatios.map((ratio) {
              final isSelected = viewModel.currentAspectRatio == ratio;
              return ListTile(
                title: Text(
                  ratio,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? const Color(0xFF8726E3) : Colors.black,
                  ),
                ),
                leading: isSelected
                    ? const Icon(
                        Icons.check_circle,
                        color: Color(0xFF8726E3),
                      )
                    : const Icon(
                        Icons.circle_outlined,
                        color: Colors.grey,
                      ),
                onTap: () async {
                  // 화면 닫기
                  Navigator.pop(context);
                  
                  // 비율 변경
                  try {
                    await viewModel.setAspectRatio(ratio);
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('비율 변경 중 오류가 발생했습니다: $e'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  }
                },
              );
            }).toList(),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('취소'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


