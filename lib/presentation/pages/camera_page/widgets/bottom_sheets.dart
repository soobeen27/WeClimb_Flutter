// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:weclimbRevive/core/constants/color_constants.dart';
// import 'package:weclimbRevive/domain/entities/boulder_problem.dart';
// import 'package:weclimbRevive/domain/entities/climbing_gym.dart';
// import 'package:weclimbRevive/presentation/pages/video_preview_screen.dart';
// import 'package:weclimbRevive/presentation/pages/problem_list_screen.dart';
// import 'package:weclimbRevive/presentation/widgets/problem_info_row.dart';
// import 'package:intl/intl.dart';
// import 'dart:io';
// import 'dart:async';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class CompletionBottomSheet extends StatefulWidget {
//   final BoulderProblem problem;
//   final Function(int) onNextRecord;
//   final Function(int) onFinishWorkout;

//   const CompletionBottomSheet({
//     Key? key,
//     required this.problem,
//     required this.onNextRecord,
//     required this.onFinishWorkout,
//   }) : super(key: key);

//   @override
//   State<CompletionBottomSheet> createState() => _CompletionBottomSheetState();
// }

// class _CompletionBottomSheetState extends State<CompletionBottomSheet> {
//   int _selectedSatisfaction = 0;

//   String _getSatisfactionText() {
//     switch (_selectedSatisfaction) {
//       case 1:
//         return 'uhm...';
//       case 2:
//         return '그냥 저냥 괜찮아요';
//       case 3:
//         return '재밌게 즐겼어요!';
//       case 4:
//         return '완전 맘에 들어요!';
//       case 5:
//         return '이런 문제만 맨날 풀고싶어요';
//       default:
//         return '해당 문제는 어떠셨어요?';
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final difficultyChipAsset = ColorConstants.getDifficultyChipAsset(widget.problem.difficulty);
//     final holdChipAsset = ColorConstants.getHoldChipAsset(widget.problem.holdColor);

//     return Container(
//       constraints: BoxConstraints(
//         maxHeight: MediaQuery.of(context).size.height * 0.85,
//       ),
//       width: double.infinity,
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       child: SingleChildScrollView(
//         padding: const EdgeInsets.only(bottom: 32),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // 드래그 핸들
//             Container(
//               width: 40,
//               height: 4,
//               margin: const EdgeInsets.symmetric(vertical: 8),
//               decoration: BoxDecoration(
//                 color: Colors.grey[300],
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),

//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // 완등 텍스트
//                   const Align(
//                     alignment: Alignment.centerRight,
//                     child: Text(
//                       '완등',
//                       style: TextStyle(
//                         fontSize: 14,
//                         color: Colors.grey,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 12),

//                   // 문제 정보 컨테이너
//                   Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       border: Border.all(
//                         color: Colors.grey[300]!,
//                         width: 1,
//                       ),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // 날짜
//                         Text(
//                           DateFormat('yyyy.MM.dd').format(DateTime.now()),
//                           style: const TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                         const SizedBox(height: 16),

//                         // 시도, 난이도, 홀드색
//                         ProblemAttemptRow(
//                           attempts: widget.problem.attempts.length,
//                           width: 48,
//                           height: 24,
//                         ),
//                         const SizedBox(height: 12),
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             // 난이도
//                             ProblemInfoRow(
//                               label: '난이도',
//                               svgAsset: difficultyChipAsset ?? 'assets/chips/GradesImage/gradeB1.svg',
//                               svgWidth: 16,
//                               svgHeight: 16,
//                             ),
//                             const SizedBox(height: 12),
                            
//                             // 홀드색
//                             ProblemInfoRow(
//                               label: '홀드색',
//                               svgAsset: holdChipAsset ?? 'assets/chips/ColorsImage/colorWhite.svg',
//                               svgWidth: 16,
//                               svgHeight: 16,
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 20),

//                   // 만족도 컨테이너
//                   Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       border: Border.all(
//                         color: Colors.grey[300]!,
//                         width: 1,
//                       ),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text(
//                           '만족도',
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         const SizedBox(height: 12),
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: List.generate(5, (index) {
//                             return GestureDetector(
//                               onTap: () {
//                                 setState(() {
//                                   _selectedSatisfaction = index + 1;
//                                 });
//                               },
//                               onHorizontalDragUpdate: (details) {
//                                 final RenderBox box = context.findRenderObject() as RenderBox;
//                                 final localPosition = box.globalToLocal(details.globalPosition);
//                                 final rowWidth = box.size.width;
//                                 final starWidth = rowWidth / 5;
//                                 final satisfaction = ((localPosition.dx / starWidth) + 0.5).clamp(0, 5).floor();
//                                 if (satisfaction != _selectedSatisfaction) {
//                                   setState(() {
//                                     _selectedSatisfaction = satisfaction;
//                                   });
//                                 }
//                               },
//                               child: MouseRegion(
//                                 onEnter: (_) {
//                                   setState(() {
//                                     _selectedSatisfaction = index + 1;
//                                   });
//                                 },
//                                 child: Padding(
//                                   padding: const EdgeInsets.symmetric(horizontal: 8),
//                                   child: Icon(
//                                     index < _selectedSatisfaction ? Icons.star_rounded : Icons.star_border_rounded,
//                                     size: 36,
//                                     color: index < _selectedSatisfaction ? const Color(0xFF8726E3) : Colors.grey[400],
//                                   ),
//                                 ),
//                               ),
//                             );
//                           }),
//                         ),
//                         const SizedBox(height: 4),
//                         Center(
//                           child: Text(
//                             _getSatisfactionText(),
//                             style: const TextStyle(
//                               fontSize: 14,
//                               color: Colors.black,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 24),

//                   // 버튼들
//                   Row(
//                     children: [
//                       Expanded(
//                         child: OutlinedButton(
//                           onPressed: _selectedSatisfaction > 0 ? () {
//                             widget.onNextRecord(_selectedSatisfaction);
//                             Navigator.pop(context);
//                           } : null,
//                           style: OutlinedButton.styleFrom(
//                             padding: const EdgeInsets.symmetric(vertical: 16),
//                             side: const BorderSide(color: Colors.grey),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           ),
//                           child: Text(
//                             '다음 기록 추가',
//                             style: TextStyle(
//                               color: _selectedSatisfaction > 0 ? Colors.black : Colors.grey,
//                               fontSize: 16,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: ElevatedButton(
//                           onPressed: _selectedSatisfaction > 0 ? () => widget.onFinishWorkout(_selectedSatisfaction) : null,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: _selectedSatisfaction > 0 ? const Color(0xFF8726E3) : Colors.grey,
//                             padding: const EdgeInsets.symmetric(vertical: 16),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           ),
//                           child: Text(
//                             '오늘 운동 종료',
//                             style: TextStyle(
//                               color: _selectedSatisfaction > 0 ? Colors.white : Colors.grey[300],
//                               fontSize: 16,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class WorkoutTimer extends StatefulWidget {
//   final DateTime startTime;

//   const WorkoutTimer({
//     Key? key,
//     required this.startTime,
//   }) : super(key: key);

//   @override
//   State<WorkoutTimer> createState() => _WorkoutTimerState();
// }

// class _WorkoutTimerState extends State<WorkoutTimer> {
//   late Timer _timer;
//   late Duration _duration;

//   @override
//   void initState() {
//     super.initState();
//     _duration = DateTime.now().difference(widget.startTime);
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       setState(() {
//         _duration = DateTime.now().difference(widget.startTime);
//       });
//     });
//   }

//   @override
//   void dispose() {
//     _timer.cancel();
//     super.dispose();
//   }

//   String _formatDuration() {
//     final hours = _duration.inHours;
//     final minutes = _duration.inMinutes.remainder(60);
//     final seconds = _duration.inSeconds.remainder(60);
    
//     if (hours > 0) {
//       return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
//     } else {
//       return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         color: Colors.grey[200],
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Text(
//         _formatDuration(),
//         style: const TextStyle(
//           fontSize: 14,
//           fontWeight: FontWeight.w600,
//           color: Colors.black87,
//         ),
//       ),
//     );
//   }
// }

// class ProblemListBottomSheet extends StatelessWidget {
//   final List<BoulderProblem> problems;
//   final VoidCallback onClose;
//   final ClimbingGym selectedGym;

//   const ProblemListBottomSheet({
//     Key? key,
//     required this.problems,
//     required this.onClose,
//     required this.selectedGym,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     bool isFullyExpanded = false;

//     return NotificationListener<DraggableScrollableNotification>(
//       onNotification: (notification) {
//         isFullyExpanded = notification.extent >= 0.89;
//         return false;
//       },
//       child: DraggableScrollableSheet(
//         initialChildSize: 0.5,
//         minChildSize: 0.5,
//         maxChildSize: 0.9,
//         expand: false,
//         snap: true,
//         snapSizes: const [0.5, 0.9],
//         shouldCloseOnMinExtent: true,
//         builder: (context, scrollController) => Container(
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//           ),
//           child: NotificationListener<ScrollNotification>(
//             onNotification: (notification) {
//               if (notification is ScrollEndNotification) {
//                 // 스크롤이 끝났을 때 위치 확인
//                 final extent = notification.metrics.pixels / notification.metrics.maxScrollExtent;
//                 if (isFullyExpanded && extent < 0.7) {
//                   // 0.9에서 내려올 때 0.5에서 스냅
//                   scrollController.animateTo(
//                     scrollController.position.maxScrollExtent * 0.5,
//                     duration: const Duration(milliseconds: 300),
//                     curve: Curves.easeOut,
//                   );
//                 } else if (!isFullyExpanded && notification.metrics.pixels > 0) {
//                   // 올라갈 때 0.9로 확장
//                   scrollController.animateTo(
//                     scrollController.position.maxScrollExtent,
//                     duration: const Duration(milliseconds: 300),
//                     curve: Curves.easeOut,
//                   );
//                 }
//               } else if (notification is ScrollUpdateNotification) {
//                 if (notification.metrics.pixels < 0 && notification.metrics.extentBefore == 0) {
//                   // 0.5에서 아래로 스크롤할 때 바텀시트 닫기
//                   if (notification.dragDetails != null) {
//                     Navigator.pop(context);
//                   }
//                   return true;
//                 }
//               }
//               return false;
//             },
//             child: CustomScrollView(
//               controller: scrollController,
//               physics: const BouncingScrollPhysics(),
//               slivers: [
//                 // 드래그 핸들 영역
//                 SliverToBoxAdapter(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // 드래그 핸들
//                       Center(
//                         child: GestureDetector(
//                           onVerticalDragUpdate: (details) {
//                             if (details.primaryDelta! < 0 && !isFullyExpanded) {
//                               // 위로 드래그할 때 0.9로 확장
//                               scrollController.animateTo(
//                                 scrollController.position.maxScrollExtent,
//                                 duration: const Duration(milliseconds: 300),
//                                 curve: Curves.easeOut,
//                               );
//                             } else if (details.primaryDelta! > 0 && isFullyExpanded) {
//                               // 아래로 드래그할 때 0.5로 축소
//                               scrollController.animateTo(
//                                 scrollController.position.maxScrollExtent * 0.5,
//                                 duration: const Duration(milliseconds: 300),
//                                 curve: Curves.easeOut,
//                               );
//                             }
//                           },
//                           child: Container(
//                             width: 40,
//                             height: 4,
//                             margin: const EdgeInsets.symmetric(vertical: 8),
//                             decoration: BoxDecoration(
//                               color: Colors.grey[300],
//                               borderRadius: BorderRadius.circular(2),
//                             ),
//                           ),
//                         ),
//                       ),
//                       // 텍스트 영역
//                       Padding(
//                         padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               crossAxisAlignment: CrossAxisAlignment.center,
//                               children: [
//                                 const Text(
//                                   "기록 중",
//                                   style: TextStyle(
//                                     fontSize: 24,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 const SizedBox(width: 12),
//                                 WorkoutTimer(startTime: selectedGym.selectedTime),
//                                 const Spacer(),
//                                 Container(
//                                   decoration: BoxDecoration(
//                                     color: const Color(0xFF8726E3),
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: TextButton(
//                                     onPressed: () {
//                                       Navigator.pushReplacement(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (context) => ProblemListScreen(
//                                             problems: problems,
//                                             navigateToHomeAfterComplete: true,
//                                           ),
//                                         ),
//                                       );
//                                     },
//                                     style: TextButton.styleFrom(
//                                       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
//                                       foregroundColor: Colors.white,
//                                     ),
//                                     child: const Text(
//                                       "운동 종료",
//                                       style: TextStyle(
//                                         fontSize: 14,
//                                         fontWeight: FontWeight.w600,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 8),
//                             Text(
//                               "오늘 등반한 문제 기록이에요!",
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 color: const Color.fromARGB(255, 0, 0, 0),
//                               ),
//                             ),
//                             const SizedBox(height: 4),
//                             Text(
//                               "패스 문제를 선택하면 다시 시도할 수 있어요",
//                               style: TextStyle(
//                                 fontSize: 14,
//                                 color: Colors.grey[600],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 // 문제 목록
//                 if (problems.isEmpty)
//                   SliverFillRemaining(
//                     hasScrollBody: false,
//                     child: Padding(
//                       padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Image.asset(
//                             'assets/images/no_Post.png',
//                             width: 200,
//                             height: 200,
//                           ),
//                           const SizedBox(height: 12),
//                           const Text(
//                             '문제 목록이 비어있습니다!\n영상을 촬영해 목록을 채워주세요!',
//                             textAlign: TextAlign.center,
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.grey,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   )
//                 else
//                   SliverPadding(
//                     padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
//                     sliver: SliverList(
//                       delegate: SliverChildBuilderDelegate(
//                         (context, index) => Padding(
//                           padding: const EdgeInsets.only(bottom: 8),
//                           child: _buildProblemItem(context, problems[index]),
//                         ),
//                         childCount: problems.length,
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildProblemItem(BuildContext context, BoulderProblem problem) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         border: Border.all(
//           color: Colors.grey[300]!,
//           width: 1,
//         ),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // 날짜
//           Text(
//             DateFormat('yyyy.MM.dd').format(DateTime.now()),
//             style: const TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           const SizedBox(height: 16),

//           // 시도, 난이도, 홀드색
//           ProblemAttemptRow(
//             attempts: problem.attempts.length,
//             width: 48,
//             height: 24,
//           ),
//           const SizedBox(height: 12),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // 난이도
//               ProblemInfoRow(
//                 label: '난이도',
//                 svgAsset: ColorConstants.getDifficultyChipAsset(problem.difficulty) ?? 'assets/chips/GradesImage/gradeB1.svg',
//                 svgWidth: 16,
//                 svgHeight: 16,
//               ),
//               const SizedBox(height: 12),
              
//               // 홀드색
//               ProblemInfoRow(
//                 label: '홀드색',
//                 svgAsset: ColorConstants.getHoldChipAsset(problem.holdColor) ?? 'assets/chips/ColorsImage/colorWhite.svg',
//                 svgWidth: 16,
//                 svgHeight: 16,
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),

//           // 만족도
//           ProblemSatisfactionRow(
//             isCompleted: problem.isCompleted,
//             satisfaction: problem.satisfaction,
//           ),
//           const SizedBox(height: 12),

//           // 썸네일 목록
//           Row(
//             mainAxisAlignment: MainAxisAlignment.end,
//             children: [
//               ...List.generate(
//                 problem.attempts.length,
//                 (index) => Padding(
//                   padding: const EdgeInsets.only(left: 8),
//                   child: GestureDetector(
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => VideoPreviewScreen(
//                             videoPath: problem.attempts[index].videoPath,
//                           ),
//                         ),
//                       );
//                     },
//                     child: Container(
//                       width: 48,
//                       height: 48,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         image: DecorationImage(
//                           image: problem.attempts[index].thumbnailPath != null
//                               ? FileImage(File(problem.attempts[index].thumbnailPath!))
//                               : FileImage(File(problem.attempts[index].videoPath)),
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                       child: Center(
//                         child: Text(
//                           '${problem.attempts.length - index}',
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                             shadows: [
//                               Shadow(
//                                 offset: Offset(0, 1),
//                                 blurRadius: 3.0,
//                                 color: Color.fromARGB(255, 0, 0, 0),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// } 
