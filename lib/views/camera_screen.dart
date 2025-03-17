import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'dart:async';
import 'package:camera_practice/viewmodels/camera_view_model.dart';
import 'package:camera_practice/views/problem_list_screen.dart';
import 'package:camera_practice/constants/app_constants.dart';
import 'package:camera_practice/constants/color_constants.dart';
import 'package:camera_practice/widgets/filter_buttons.dart';
import 'package:camera_practice/widgets/camera_preview_widget.dart';
import 'package:camera_practice/widgets/dialogs.dart';
import 'package:camera_practice/utils/format_utils.dart';
import 'package:camera_practice/main.dart'; // Provider 정의 가져오기
import 'package:camera_practice/models/boulder_problem.dart';

// 앱에서 사용할 난이도와 홀드 색상 옵션
final List<String> difficultyOptions = [
  'B1',
  'B2',
  'B3',
  'B4',
  'B5',
  'B6',
  'B7',
  'B8',
  'B9',
];

final List<String> holdColorOptions = [
  '흰색',
  '검정',
  '빨강',
  '파랑',
  '초록',
  '노랑',
  '주황',
  '보라',
  '분홍',
  '민트',
  '기타',
];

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

  /// 녹화 타이머 시작
  void _startRecordingTimer() {
    _recordingSeconds = 0;
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (
      timer,
    ) {
      setState(() {
        _recordingSeconds++;
      });
    });
  }

  /// 녹화 타이머 중지
  void _stopRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _recordingSeconds = 0;
  }

  /// 녹화 시작
  Future<void> _startRecording() async {
    final viewModel = ref.read(cameraViewModelProvider.notifier);
    await viewModel.startRecording();
    _startRecordingTimer();
  }

  /// 녹화 중지
  Future<void> _stopRecording() async {
    final viewModel = ref.read(cameraViewModelProvider.notifier);
    await viewModel.stopRecording();
    _stopRecordingTimer();
    // 완등 여부 확인
    _showCompletionDialog();
  }

  /// 완등 여부 확인 다이얼로그
  void _showCompletionDialog() {
    final viewModel = ref.read(cameraViewModelProvider.notifier);
    final cameraState = ref.read(cameraViewModelProvider);

    if (cameraState.problems.isNotEmpty) {
      _showDialog(
        title: '완등하셨나요?',
        content: '이 문제를 완등 처리하시겠습니까?',
        confirmText: '네, 완등했어요',
        cancelText: '아니오, 계속 도전할게요',
        onConfirm: () async {
          bool result = await viewModel.markAsCompleted();
          if (result && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('완등 처리되었습니다!'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
      );
    }
  }

  /// 다이얼로그 표시 헬퍼 메서드
  void _showDialog({
    required String title,
    required String content,
    required String confirmText,
    required String cancelText,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(title),
            content: Text(content),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(cancelText),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onConfirm();
                },
                child: Text(confirmText),
              ),
            ],
          ),
    );
  }

  /// 설정이 필요하다는 다이얼로그 표시
  void _showSettingsRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('설정이 필요합니다'),
            content: const Text('난이도와 홀드 색상을 먼저 설정해주세요.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('확인'),
              ),
            ],
          ),
    );
  }

  /// 난이도 선택 다이얼로그
  void _showDifficultyDialog(
    BuildContext context,
    CameraViewModel viewModel,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('난이도 선택'),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: difficultyOptions.length,
                itemBuilder: (context, index) {
                  final difficulty = difficultyOptions[index];
                  return ListTile(
                    title: Text(difficulty),
                    onTap: () {
                      viewModel.setDifficulty(difficulty);
                      Navigator.of(context).pop();
                    },
                  );
                },
              ),
            ),
          ),
    );
  }

  /// 홀드 색상 선택 다이얼로그
  void _showHoldColorDialog(
    BuildContext context,
    CameraViewModel viewModel,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('홀드 색상 선택'),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: holdColorOptions.length,
                itemBuilder: (context, index) {
                  final color = holdColorOptions[index];
                  return ListTile(
                    leading: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: ColorConstants.getHoldColor(color),
                        shape: BoxShape.circle,
                      ),
                    ),
                    title: Text(color),
                    onTap: () {
                      viewModel.setHoldColor(color);
                      Navigator.of(context).pop();
                    },
                  );
                },
              ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(cameraViewModelProvider.notifier);
    final cameraState = ref.watch(cameraViewModelProvider);
    final isRecording = cameraState.isRecording;
    final problemCount = cameraState.problems.length;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GestureDetector(
          onTap: () {
            // 화면 탭 시 포커스 해제
            FocusScope.of(context).unfocus();
          },
          child: Stack(
            children: [
              // 카메라 미리보기
              CameraPreviewWidget(
                controller: viewModel.controller,
                initializeControllerFuture:
                    viewModel.initializeControllerFuture,
              ),

              // 상단 버튼들
              Positioned(
                top: 20,
                left: 0,
                right: 0,
                child: _buildTopBar(
                  context,
                  isRecording,
                  problemCount,
                ),
              ),

              // 필터 버튼들 - 녹화 중이 아닐 때만 표시
              if (!isRecording) ...[
                Positioned(
                  left: 20,
                  bottom: 150,
                  child: _buildFilterButtons(viewModel, cameraState),
                ),
              ],

              // 하단 버튼들
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: _buildBottomBar(isRecording),
              ),

              // 녹화 중 표시
              if (isRecording)
                Positioned(
                  top: 20,
                  right: 20,
                  child: _buildRecordingIndicator(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 상단 네비게이션 바
  Widget _buildTopBar(
    BuildContext context,
    bool isRecording,
    int problemCount,
  ) {
    return Container(
      height: 60,
      color: Colors.black.withAlpha(128),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            '카메라 화면',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '문제 수: $problemCount',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  /// 하단 버튼 바
  Widget _buildBottomBar(bool isRecording) {
    final cameraState = ref.watch(cameraViewModelProvider);
    final problems = cameraState.problems;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // 갤러리 버튼
        IconButton(
          icon: const Icon(
            Icons.photo_library,
            color: Colors.white,
            size: 30,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) =>
                        ProblemListScreen(problems: problems),
              ),
            );
          },
        ),

        // 녹화 버튼
        _buildCaptureButton(isRecording),

        // 빈 공간 (대칭을 위해)
        const SizedBox(width: 50),
      ],
    );
  }

  /// 녹화 버튼
  Widget _buildCaptureButton(bool isRecording) {
    return GestureDetector(
      onTap: () {
        final viewModel = ref.read(cameraViewModelProvider.notifier);
        if (isRecording) {
          _stopRecording();
        } else {
          // 기본값 체크
          if (viewModel.isUsingDefaultSettings) {
            _showSettingsRequiredDialog(context);
          } else {
            _startRecording();
          }
        }
      },
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          color: isRecording ? Colors.red : Colors.transparent,
        ),
        child: Center(
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isRecording ? Colors.red : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  /// 녹화 중 표시 위젯
  Widget _buildRecordingIndicator() {
    final formattedTime = FormatUtils.formatDuration(
      _recordingSeconds,
    );

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.fiber_manual_record,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                formattedTime,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 필터 버튼들
  Widget _buildFilterButtons(
    CameraViewModel viewModel,
    dynamic state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 난이도 버튼
        viewModel.currentDifficulty == AppConstants.defaultDifficulty
            ? FilterButton(
              text: '난이도',
              onTap: () => _showDifficultyDialog(context, viewModel),
              width: 160,
              fontSize: 16,
            )
            : ColorFilterButton(
              text: '난이도: ${viewModel.currentDifficulty}',
              color: Colors.white,
              onTap: () => _showDifficultyDialog(context, viewModel),
              width: 160,
              fontSize: 16,
            ),

        const SizedBox(height: 12),

        // 홀드 색상 버튼
        viewModel.currentHoldColor == AppConstants.defaultHoldColor
            ? FilterButton(
              text: '홀드',
              onTap: () => _showHoldColorDialog(context, viewModel),
              width: 160,
              fontSize: 16,
            )
            : ColorFilterButton(
              text: '홀드: ${viewModel.currentHoldColor}',
              color: ColorConstants.getHoldColor(
                viewModel.currentHoldColor,
              ),
              onTap: () => _showHoldColorDialog(context, viewModel),
              width: 160,
              fontSize: 16,
            ),
      ],
    );
  }
}
