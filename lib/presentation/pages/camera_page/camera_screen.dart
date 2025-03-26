// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:camera/camera.dart';
// import 'dart:async';
// import 'package:weclimbRevive/presentation/providers/providers.dart';
// import 'package:weclimbRevive/presentation/viewmodels/camera_view_model.dart';
// import 'package:weclimbRevive/presentation/pages/problem_list_screen.dart';
// import 'package:weclimbRevive/core/constants/app_constants.dart';
// import 'package:weclimbRevive/core/constants/color_constants.dart';
// import 'package:weclimbRevive/presentation/widgets/filter_buttons.dart';
// import 'package:weclimbRevive/presentation/widgets/camera_preview_widget.dart';
// import 'package:weclimbRevive/presentation/widgets/dialogs.dart';
// import 'package:weclimbRevive/presentation/widgets/bottom_sheets.dart';
// import 'package:weclimbRevive/utils/format_utils.dart';
// import 'package:weclimbRevive/domain/entities/climbing_gym.dart';
// import 'package:provider/provider.dart';
// import 'dart:developer' as developer;

// class CameraScreen extends ConsumerStatefulWidget {
//   final ClimbingGym selectedGym;

//   const CameraScreen({
//     super.key,
//     required this.selectedGym,
//   });

//   @override
//   ConsumerState<CameraScreen> createState() => _CameraScreenState();
// }

// class _CameraScreenState extends ConsumerState<CameraScreen> {
//   // 촬영 시간 관련 변수
//   int _recordingSeconds = 0;
//   Timer? _recordingTimer;

//   @override
//   void initState() {
//     super.initState();
//     print('CameraScreen - 선택된 암장: ${widget.selectedGym?.name}');
//     print('CameraScreen - 암장 난이도 정보: ${widget.selectedGym?.grades}');
    
//     _setupSystemUI();
//     // 빌드 사이클 이후에 카메라 초기화 및 선택된 암장 설정
//     Future.microtask(() {
//       final viewModel = ref.read(cameraViewModelProvider.notifier);
//       viewModel.initialize();
//       if (widget.selectedGym != null) {
//         print('CameraScreen - ViewModel에 암장 정보 설정');
//         viewModel.selectGym(widget.selectedGym!);
//       }
//     });
//   }

//   /// 시스템 UI 설정
//   void _setupSystemUI() {
//     SystemChrome.setEnabledSystemUIMode(
//       SystemUiMode.immersiveSticky,
//       overlays: [],
//     );

//     SystemChrome.setPreferredOrientations([
//       DeviceOrientation.portraitUp,
//     ]);

//     SystemChrome.setSystemUIOverlayStyle(
//       const SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: Brightness.light,
//         statusBarBrightness: Brightness.dark,
//         systemNavigationBarColor: Colors.transparent,
//         systemNavigationBarIconBrightness: Brightness.light,
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     // 시스템 UI 복원
//     SystemChrome.setEnabledSystemUIMode(
//       SystemUiMode.edgeToEdge,
//       overlays: SystemUiOverlay.values,
//     );
//     SystemChrome.setPreferredOrientations(DeviceOrientation.values);
//     _stopRecordingTimer();
//     super.dispose();
//   }

//   // 촬영 타이머 시작
//   void _startRecordingTimer() {
//     _recordingSeconds = 0;
//     _recordingTimer?.cancel();
//     _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       setState(() {
//         _recordingSeconds++;
//       });
//     });
//   }

//   // 촬영 타이머 정지
//   void _stopRecordingTimer() {
//     _recordingTimer?.cancel();
//     _recordingTimer = null;
//     _recordingSeconds = 0;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final cameraViewModel = ref.watch(cameraViewModelProvider);

//     // 녹화 상태가 변경될 때 타이머 시작/정지
//     if (cameraViewModel.isRecording && _recordingTimer == null) {
//       _startRecordingTimer();
//     } else if (!cameraViewModel.isRecording && _recordingTimer != null) {
//       _stopRecordingTimer();
//     }

//     return WillPopScope(
//       onWillPop: () async {
//         if (!mounted) return true;
        
//         // 녹화 중이면 뒤로가기 막기
//         if (cameraViewModel.isRecording) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('녹화 중에는 뒤로갈 수 없습니다.'),
//               duration: Duration(seconds: 2),
//             ),
//           );
//           return false;
//         }

//         // 등반 마무리 확인 다이얼로그 표시
//         final result = await showDialog<bool>(
//           context: context,
//           builder: (context) => AlertDialog(
//             title: const Text('등반 마무리'),
//             content: const Text('등반을 마무리하시겠습니까?'),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.of(context).pop(false),
//                 child: const Text('취소'),
//               ),
//               TextButton(
//                 onPressed: () => Navigator.of(context).pop(true),
//                 child: const Text('확인'),
//               ),
//             ],
//           ),
//         );

//         return result ?? false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.black,
//         body: cameraViewModel.isInitialized
//             ? _buildCameraUI(context, cameraViewModel)
//             : const Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     CircularProgressIndicator(
//                       color: Colors.white,
//                     ),
//                     SizedBox(height: 16),
//                     Text(
//                       '카메라 초기화 중...',
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   ],
//                 ),
//               ),
//       ),
//     );
//   }

//   Widget _buildCameraUI(
//     BuildContext context,
//     CameraViewModel viewModel,
//   ) {
//     // 화면 크기 정보
//     final size = MediaQuery.of(context).size;
//     final screenHeight = size.height;
//     final screenWidth = size.width;

//     // UI 요소 크기 계산
//     final topBarHeight = screenHeight * 0.08;  // 네비게이션 바 높이를 8%로 복원
//     final safeAreaTopPadding = MediaQuery.of(context).padding.top;
//     final cameraTopPadding = topBarHeight + safeAreaTopPadding;  // safe area를 고려한 카메라 미리보기 시작 위치
//     final captureButtonBottom = screenHeight * 0.09;
//     final captureButtonSize = screenWidth * 0.15;
//     final galleryButtonSize = screenWidth * 0.1;
//     final filterButtonWidth = screenWidth * 0.16;
//     final smallFontSize = screenWidth * 0.033;
//     final titleFontSize = screenWidth * 0.045;
//     final timerFontSize = screenWidth * 0.035;

//     return Stack(
//       children: [
//         // 카메라 미리보기
//         CameraPreviewWidget(
//           viewModel: viewModel,
//           topPadding: cameraTopPadding,
//           bottomPadding: captureButtonBottom + (screenHeight * 0.02),
//           titleFontSize: titleFontSize,
//         ),

//         // 상단 네비게이션 바 영역
//         _buildTopBar(topBarHeight, screenHeight),

//         // 촬영 시간 표시 (촬영 중일 때만 표시)
//         if (viewModel.isRecording)
//           _buildRecordingTimer(
//             topBarHeight,
//             screenHeight,
//             screenWidth,
//             timerFontSize,
//           ),

//         // 갤러리 버튼 (좌측 하단)
//         if (!viewModel.isRecording)
//           _buildGalleryButton(
//             viewModel,
//             captureButtonBottom,
//             screenHeight,
//             screenWidth,
//             galleryButtonSize,
//           ),

//         // 촬영 버튼 또는 녹화 중 버튼들
//         if (viewModel.isRecording)
//           _buildRecordingButtons(
//             viewModel,
//             captureButtonBottom,
//             screenHeight,
//             screenWidth,
//             captureButtonSize,
//           )
//         else
//           _buildCaptureButton(
//             viewModel,
//             captureButtonBottom,
//             captureButtonSize,
//             screenWidth,
//           ),

//         // 필터 버튼 (우측 하단)
//         if (!viewModel.isRecording)
//           _buildFilterButtons(
//             viewModel,
//             captureButtonBottom,
//             screenWidth,
//             filterButtonWidth,
//             smallFontSize,
//           ),
//       ],
//     );
//   }

//   /// 상단 네비게이션 바
//   Widget _buildTopBar(double topBarHeight, double screenHeight) {
//     return Positioned(
//       top: 0,
//       left: 0,
//       right: 0,
//       height: topBarHeight + MediaQuery.of(context).padding.top,
//       child: Container(
//         color: Colors.transparent,
//         padding: EdgeInsets.only(
//           top: MediaQuery.of(context).padding.top,
//         ),
//         alignment: Alignment.center,
//         child: Stack(
//           children: [
//             // X 버튼 (좌측 상단)
//             Positioned(
//               left: 16,
//               top: screenHeight * 0.025,
//               child: IconButton(
//                 icon: const Icon(Icons.close, color: Colors.white),
//                 onPressed: () {
//                   showDialog(
//                     context: context,
//                     builder: (context) => AlertDialog(
//                       title: const Text('운동 종료'),
//                       content: const Text('기록을 종료하시겠습니까?'),
//                       actions: [
//                         TextButton(
//                           onPressed: () => Navigator.pop(context),
//                           child: const Text('취소'),
//                         ),
//                         TextButton(
//                           onPressed: () {
//                             Navigator.pop(context); // 다이얼로그 닫기
//                             final problems = ref.read(cameraViewModelProvider).problems;
//                             if (problems.isNotEmpty) {
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => ProblemListScreen(
//                                     problems: problems,
//                                     navigateToHomeAfterComplete: true,
//                                   ),
//                                 ),
//                               );
//                             } else {
//                               Navigator.of(context).popUntil((route) => route.isFirst);
//                             }
//                           },
//                           child: const Text('확인'),
//                         ),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   /// 녹화 타이머 표시
//   Widget _buildRecordingTimer(
//     double topBarHeight,
//     double screenHeight,
//     double screenWidth,
//     double timerFontSize,
//   ) {
//     return Positioned(
//       top: topBarHeight + (screenHeight * 0.02),
//       left: 0,
//       right: 0,
//       child: Center(
//         child: Container(
//           width: screenWidth * 0.15,
//           height: screenHeight * 0.03,
//           decoration: BoxDecoration(
//             color: Colors.red,
//             borderRadius: BorderRadius.circular(screenWidth * 0.01),
//           ),
//           alignment: Alignment.center,
//           child: Text(
//             FormatUtils.formatDuration(_recordingSeconds),
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: timerFontSize,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   /// 갤러리 버튼
//   Widget _buildGalleryButton(
//     CameraViewModel viewModel,
//     double captureButtonBottom,
//     double screenHeight,
//     double screenWidth,
//     double galleryButtonSize,
//   ) {
//     return Positioned(
//       bottom: captureButtonBottom + (screenHeight * 0.01),
//       left: screenWidth * 0.05,
//       child: GestureDetector(
//         onTap: () => _handleGalleryButtonPressed(context, viewModel),
//         child: Container(
//           width: galleryButtonSize,
//           height: galleryButtonSize,
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(screenWidth * 0.02),
//           ),
//           child: Icon(
//             Icons.photo_library,
//             size: galleryButtonSize * 0.6,
//           ),
//         ),
//       ),
//     );
//   }

//   /// 녹화 중 버튼들 (완등/재시도)
//   Widget _buildRecordingButtons(
//     CameraViewModel viewModel,
//     double captureButtonBottom,
//     double screenHeight,
//     double screenWidth,
//     double buttonSize,
//   ) {
//     return Positioned(
//       bottom: captureButtonBottom,
//       left: 0,
//       right: 0,
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           // 완등 버튼
//           GestureDetector(
//             onTap: () => _handleRecordingComplete(context, viewModel),
//             child: Container(
//               width: buttonSize,
//               height: buttonSize,
//               margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.08),
//               decoration: BoxDecoration(
//                 color: Colors.green,
//                 shape: BoxShape.circle,
//                 border: Border.all(
//                   color: Colors.white,
//                   width: screenWidth * 0.005,
//                 ),
//               ),
//               child: Center(
//                 child: Text(
//                   '완등',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 14,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ),
//           ),

//           // 재시도 버튼
//           GestureDetector(
//             onTap: () => viewModel.stopRecording(),
//             child: Container(
//               width: buttonSize,
//               height: buttonSize,
//               margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.08),
//               decoration: BoxDecoration(
//                 color: Colors.grey[300],
//                 shape: BoxShape.circle,
//                 border: Border.all(
//                   color: Colors.white,
//                   width: screenWidth * 0.005,
//                 ),
//               ),
//               child: Center(
//                 child: Text(
//                   '재시도',
//                   style: TextStyle(
//                     color: Colors.black,
//                     fontSize: 14,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   /// 재시도 처리
//   Future<void> _handleRetry(BuildContext context, CameraViewModel viewModel) async {
//     await viewModel.stopRecording();
//     // TODO: 마지막 촬영 영상 삭제 로직 추가
//   }

//   // 녹화 완료 처리
//   void _handleRecordingComplete(BuildContext context, CameraViewModel viewModel) async {
//     // 먼저 녹화 중지
//     await viewModel.stopRecording();
    
//     if (!mounted) return;

//     // 완등 바텀시트 표시
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       isDismissible: false,  // 외부 터치로 닫히지 않도록 설정
//       enableDrag: false,     // 드래그로도 닫히지 않도록 설정
//       builder: (context) => CompletionBottomSheet(
//         problem: viewModel.problems.first,
//         onNextRecord: (satisfaction) async {
//           // 만족도를 입력한 후 문제 완료 처리
//           final success = await viewModel.markAsCompleted(satisfaction: satisfaction);
//           if (!mounted) return;
          
//           if (success) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(
//                 content: Text('문제가 완료 처리되었습니다.'),
//                 duration: Duration(seconds: 2),
//               ),
//             );
//           } else {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(
//                 content: Text('문제 완료 처리에 실패했습니다.'),
//                 duration: Duration(seconds: 2),
//               ),
//             );
//           }
//         },
//         onFinishWorkout: (satisfaction) async {
//           // 만족도를 입력한 후 문제 완료 처리
//           final success = await viewModel.markAsCompleted(satisfaction: satisfaction);
//           if (!mounted) return;
          
//           if (success) {
//             // 문제목록 화면으로 이동하고 등반 완료 후 홈 화면으로 이동하도록 설정
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => ProblemListScreen(
//                   problems: viewModel.problems,
//                   navigateToHomeAfterComplete: true,
//                 ),
//               ),
//             );
//           } else {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(
//                 content: Text('문제 완료 처리에 실패했습니다.'),
//                 duration: Duration(seconds: 2),
//               ),
//             );
//           }
//         },
//       ),
//     );
//   }

//   /// 촬영 버튼
//   Widget _buildCaptureButton(
//     CameraViewModel viewModel,
//     double captureButtonBottom,
//     double captureButtonSize,
//     double screenWidth,
//   ) {
//     return Positioned(
//       bottom: captureButtonBottom,
//       left: (screenWidth - captureButtonSize) / 2,
//       child: GestureDetector(
//         onTap: () {
//           if (viewModel.isRecording) {
//             viewModel.stopRecording();
//           } else {
//             // 기본값 체크
//             if (viewModel.isUsingDefaultSettings) {
//               _showSettingsRequiredDialog(context);
//             } else {
//               viewModel.startRecording();
//             }
//           }
//         },
//         child: Container(
//           width: captureButtonSize,
//           height: captureButtonSize,
//           decoration: BoxDecoration(
//             color: viewModel.isRecording ? Colors.red : Colors.white,
//             shape: BoxShape.circle,
//             border: Border.all(
//               color: Colors.black,
//               width: screenWidth * 0.01,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   /// 필터 버튼들
//   Widget _buildFilterButtons(
//     CameraViewModel viewModel,
//     double captureButtonBottom,
//     double screenWidth,
//     double filterButtonWidth,
//     double smallFontSize,
//   ) {
//     return Positioned(
//       bottom: captureButtonBottom,
//       right: screenWidth * 0.04,
//       child: Column(
//         children: [
//           // 난이도 버튼
//           FilterButton(
//             text: viewModel.currentDifficulty == AppConstants.defaultDifficulty ? '난이도' : '',
//             onTap: () {
//               _showDifficultyDialog(context, viewModel);
//             },
//             width: filterButtonWidth,
//             fontSize: smallFontSize,
//             colorChipAsset: viewModel.currentDifficulty == AppConstants.defaultDifficulty 
//               ? null 
//               : ColorConstants.getDifficultyChipAsset(viewModel.currentDifficulty),
//           ),

//           // 홀드 버튼
//           FilterButton(
//             text: viewModel.currentHoldColor == AppConstants.defaultHoldColor ? '홀드' : '',
//             onTap: () {
//               _showHoldColorDialog(context, viewModel);
//             },
//             width: filterButtonWidth,
//             fontSize: smallFontSize,
//             colorChipAsset: viewModel.currentHoldColor == AppConstants.defaultHoldColor 
//               ? null 
//               : (() {
//                   final asset = ColorConstants.getHoldChipAsset(viewModel.currentHoldColor);
//                   return asset;
//                 })(),
//           ),

//           // 패스 버튼 (기존 New 버튼)
//           FilterButton(
//             text: '패스',
//             onTap: (viewModel.problems.isEmpty || viewModel.shouldCreateNewProblem)
//                 ? null
//                 : () => _handleNewProblem(context, viewModel),
//             isEnabled: viewModel.problems.isNotEmpty && !viewModel.shouldCreateNewProblem,
//             width: filterButtonWidth,
//             fontSize: smallFontSize,
//           ),
//         ],
//       ),
//     );
//   }

//   // 에픽클라임 특수 난이도의 테두리 색상 가져오기
//   Color _getDifficultyBorderColor(String difficulty) {
//     switch (difficulty) {
//       case '노검':
//         return Colors.yellow;
//       case '초검':
//         return Color(0xFF008000);
//       case '파검':
//         return Color(0xFF4FB3E8);
//       case '빨검':
//         return Colors.red;
//       default:
//         return Colors.grey;
//     }
//   }

//   /// 난이도 선택 다이얼로그 표시
//   Future<void> _showDifficultyDialog(BuildContext context, CameraViewModel viewModel) async {
//     if (viewModel.selectedGym == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('먼저 암장을 선택해주세요.')),
//       );
//       return;
//     }

//     // 현재 문제의 시도 수가 1 이상인 경우 토스트 메시지 표시
//     if (!viewModel.shouldCreateNewProblem && 
//         viewModel.currentProblem != null && 
//         viewModel.currentProblem!.attempts.length > 0) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('해당 문제를 넘기고 싶다면 \'패스\'를 눌러주세요'),
//           duration: Duration(seconds: 3),
//         ),
//       );
//       return;
//     }

//     final difficulty = await showColorSelectionDialog(
//       context,
//       title: '난이도 선택',
//       selectedGym: viewModel.selectedGym,
//     );

//     if (difficulty != null) {
//       viewModel.setDifficulty(difficulty);
//     }
//   }

//   /// 홀드 색상 선택 다이얼로그 표시
//   Future<void> _showHoldColorDialog(BuildContext context, CameraViewModel viewModel) async {
//     // 현재 문제의 시도 수가 1 이상인 경우 토스트 메시지 표시
//     if (!viewModel.shouldCreateNewProblem && 
//         viewModel.currentProblem != null && 
//         viewModel.currentProblem!.attempts.length > 0) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('해당 문제를 넘기고 싶다면 \'패스\'를 눌러주세요'),
//           duration: Duration(seconds: 3),
//         ),
//       );
//       return;
//     }

//     final holdColor = await showColorSelectionDialog(
//       context,
//       title: '홀드 색상 선택',
//       selectedGym: viewModel.selectedGym,
//     );

//     if (holdColor != null) {
//       viewModel.setHoldColor(holdColor);
//     }
//   }

//   // 완등 처리
//   void _handleCompletedProblem(
//     BuildContext context,
//     CameraViewModel viewModel,
//   ) async {
//     if (viewModel.problems.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('촬영된 영상이 없습니다.'),
//           duration: Duration(seconds: 2),
//         ),
//       );
//       return;
//     }

//     if (!viewModel.hasPermission) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('갤러리 접근 권한이 없습니다. 설정에서 권한을 허용해주세요.'),
//           duration: Duration(seconds: 2),
//         ),
//       );
//       return;
//     }

//     final success = await viewModel.markAsCompleted();

//     // await 이후에 BuildContext 사용을 피하기 위해 mounted 체크
//     if (!mounted) return;

//     if (success) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('문제를 완등 처리했습니다. 다음 촬영은 새 문제로 생성됩니다.'),
//           duration: Duration(seconds: 2),
//         ),
//       );
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('완등 처리에 실패했습니다.'),
//           duration: Duration(seconds: 2),
//         ),
//       );
//     }
//   }

//   // 새 문제 생성
//   void _handleNewProblem(
//     BuildContext context,
//     CameraViewModel viewModel,
//   ) async {
//     if (viewModel.problems.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('촬영된 영상이 없습니다.'),
//           duration: Duration(seconds: 2),
//         ),
//       );
//       return;
//     }

//     // 패스 처리
//     final success = await viewModel.markAsPassed();
//     if (!mounted) return;

//     if (success) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('현재 문제는 패스 처리되었으며, 다음 촬영은 새 문제로 생성됩니다.'),
//           duration: Duration(seconds: 2),
//         ),
//       );
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('패스 처리에 실패했습니다.'),
//           duration: Duration(seconds: 2),
//         ),
//       );
//     }
//   }

//   // 비디오 목록 보기
//   void _showVideoList(
//     BuildContext context,
//     CameraViewModel viewModel,
//   ) {
//     // 카메라 일시정지
//     viewModel.pauseCamera();

//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder:
//             (context) =>
//                 ProblemListScreen(problems: viewModel.problems),
//       ),
//     ).then((_) {
//       // 화면으로 돌아오면 카메라 재개
//       viewModel.resumeCamera();
//     });
//   }

//   // 설정 필요 다이얼로그
//   void _showSettingsRequiredDialog(BuildContext context) {
//     showAlertDialog(
//       context: context,
//       title: AppConstants.settingsRequiredTitle,
//       message: AppConstants.settingsRequiredMessage,
//       buttonText: AppConstants.confirmButtonText,
//     );
//   }

//   // 새 문제 생성 필요 다이얼로그
//   void _showNewProblemRequiredDialog(BuildContext context) {
//     showAlertDialog(
//       context: context,
//       title: AppConstants.newProblemRequiredTitle,
//       message: AppConstants.newProblemRequiredMessage,
//       buttonText: AppConstants.confirmButtonText,
//     );
//   }

//   bool _canChangeSettings(CameraViewModel viewModel) {
//     return viewModel.problems.isEmpty || viewModel.shouldCreateNewProblem;
//   }

//   void _handleGalleryButtonPressed(BuildContext context, CameraViewModel viewModel) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       isDismissible: true,
//       enableDrag: true,
//       builder: (context) => ProblemListBottomSheet(
//         problems: viewModel.problems,
//         onClose: () => Navigator.pop(context),
//         selectedGym: viewModel.selectedGym!,
//       ),
//     );
//   }
// }


