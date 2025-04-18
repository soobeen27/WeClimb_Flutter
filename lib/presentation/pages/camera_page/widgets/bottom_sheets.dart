import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:weclimb_revive/core/constants/color_constants.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_screen.dart';
import 'package:weclimb_revive/presentation/pages/problem_list_page/problem_list_screen.dart';
import 'package:weclimb_revive/presentation/pages/problem_list_page/widgets/problem_info_row.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

class CompletionBottomSheet extends StatefulWidget {
  final BoulderProblem problem;
  final Function(int) onNextRecord;
  final Function(int) onFinishWorkout;

  const CompletionBottomSheet({
    Key? key,
    required this.problem,
    required this.onNextRecord,
    required this.onFinishWorkout,
  }) : super(key: key);

  @override
  State<CompletionBottomSheet> createState() => _CompletionBottomSheetState();
}

class _CompletionBottomSheetState extends State<CompletionBottomSheet> {
  int _selectedSatisfaction = 0;

  String _getSatisfactionText() {
    switch (_selectedSatisfaction) {
      case 1:
        return 'uhm...';
      case 2:
        return '그냥 저냥 괜찮아요';
      case 3:
        return '재밌게 즐겼어요!';
      case 4:
        return '완전 맘에 들어요!';
      case 5:
        return '이런 문제만 맨날 풀고싶어요';
      default:
        return '해당 문제는 어떠셨어요?';
    }
  }

  @override
  Widget build(BuildContext context) {
    final difficultyChipAsset = ColorConstants.getDifficultyChipAsset(widget.problem.grade);
    final holdChipAsset = ColorConstants.getHoldChipAsset(widget.problem.hold);

    return WillPopScope(
      onWillPop: () async => false, // 뒤로가기 막기
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 드래그 핸들
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 완등 텍스트
                    const Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '완등',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 문제 정보 컨테이너
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.grey[300]!,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 날짜
                          Text(
                            DateFormat('yyyy.MM.dd').format(widget.problem.date),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // 시도, 난이도, 홀드색
                          ProblemAttemptRow(
                            attempts: widget.problem.tryTimes,
                            width: 16,
                            height: 16,
                          ),
                          const SizedBox(height: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 난이도
                              ProblemInfoRow(
                                label: '난이도',
                                svgAsset: ColorConstants.getDifficultyChipAsset(widget.problem.grade) ?? 'assets/chips/GradesImage/gradeB1.svg',
                                svgWidth: 16,
                                svgHeight: 16,
                              ),
                              const SizedBox(height: 12),
                              
                              // 홀드색
                              ProblemInfoRow(
                                label: '홀드색',
                                svgAsset: ColorConstants.getHoldChipAsset(widget.problem.hold) ?? 'assets/chips/ColorsImage/colorWhite.svg',
                                svgWidth: 16,
                                svgHeight: 16,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 만족도 컨테이너
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.grey[300]!,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '만족도',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(5, (index) {
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedSatisfaction = index + 1;
                                  });
                                },
                                onHorizontalDragUpdate: (details) {
                                  final RenderBox box = context.findRenderObject() as RenderBox;
                                  final localPosition = box.globalToLocal(details.globalPosition);
                                  final rowWidth = box.size.width;
                                  final starWidth = rowWidth / 5;
                                  final satisfaction = ((localPosition.dx / starWidth) + 0.5).clamp(0, 5).floor();
                                  if (satisfaction != _selectedSatisfaction) {
                                    setState(() {
                                      _selectedSatisfaction = satisfaction;
                                    });
                                  }
                                },
                                child: MouseRegion(
                                  onEnter: (_) {
                                    setState(() {
                                      _selectedSatisfaction = index + 1;
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    child: Icon(
                                      index < _selectedSatisfaction ? Icons.star_rounded : Icons.star_border_rounded,
                                      size: 36,
                                      color: index < _selectedSatisfaction ? const Color(0xFF8726E3) : Colors.grey[400],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 4),
                          Center(
                            child: Text(
                              _getSatisfactionText(),
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // 버튼 행
                    Row(
                      children: [
                        // 다음 촬영 버튼
                        Expanded(
                          flex: 1,
                          child: GestureDetector(
                            onTap: _selectedSatisfaction > 0 
                              ? () {
                                  // 버튼 클릭 시 모달 닫기 및 콜백 호출
                                  Navigator.of(context).pop();
                                  widget.onNextRecord(_selectedSatisfaction);
                                }
                              : null,
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _selectedSatisfaction > 0 ? Colors.grey[300]! : Colors.grey[200]!,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                color: _selectedSatisfaction > 0 ? Colors.white : Colors.grey[100],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '다음 촬영',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _selectedSatisfaction > 0 ? Colors.black : Colors.grey[400],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        
                        // 등반 완료 버튼
                        Expanded(
                          flex: 1,
                          child: GestureDetector(
                            onTap: _selectedSatisfaction > 0 
                              ? () {
                                  // 버튼 클릭 시 모달 닫기 및 콜백 호출
                                  Navigator.of(context).pop();
                                  widget.onFinishWorkout(_selectedSatisfaction);
                                }
                              : null,
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: _selectedSatisfaction > 0 ? const Color(0xFF8726E3) : Colors.grey[400],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                '등반 완료',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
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
            ],
          ),
        ),
      ),
    );
  }
}

// WorkoutTimer 클래스 주석 처리
/*
class WorkoutTimer extends StatefulWidget {
  final DateTime startTime;

  const WorkoutTimer({
    Key? key,
    required this.startTime,
  }) : super(key: key);

  @override
  State<WorkoutTimer> createState() => _WorkoutTimerState();
}

class _WorkoutTimerState extends State<WorkoutTimer> {
  late Timer _timer;
  late Duration _duration;

  @override
  void initState() {
    super.initState();
    _duration = DateTime.now().difference(widget.startTime);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _duration = DateTime.now().difference(widget.startTime);
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDuration() {
    final hours = _duration.inHours;
    final minutes = _duration.inMinutes.remainder(60);
    final seconds = _duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        _formatDuration(),
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }
}
*/

class ProblemListBottomSheet extends ConsumerStatefulWidget {
  final List<BoulderProblem> problems;
  final VoidCallback onClose;
  final ClimbingGym selectedGym;
  final Function(BoulderProblem) onRetryProblem;

  const ProblemListBottomSheet({
    Key? key,
    required this.problems,
    required this.onClose,
    required this.selectedGym,
    required this.onRetryProblem,
  }) : super(key: key);

  @override
  ConsumerState<ProblemListBottomSheet> createState() => _ProblemListBottomSheetState();
}

class _ProblemListBottomSheetState extends ConsumerState<ProblemListBottomSheet> {
  BoulderProblem? selectedProblem;

  @override
  Widget build(BuildContext context) {
    bool isFullyExpanded = false;

    return NotificationListener<DraggableScrollableNotification>(
      onNotification: (notification) {
        isFullyExpanded = notification.extent >= 0.89;
        return false;
      },
      child: DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        snap: true,
        snapSizes: const [0.6, 0.9],
        shouldCloseOnMinExtent: true,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Stack(
            children: [
              NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollEndNotification) {
                    final extent = notification.metrics.pixels / notification.metrics.maxScrollExtent;
                    if (isFullyExpanded && extent < 0.7) {
                      scrollController.animateTo(
                        scrollController.position.maxScrollExtent * 0.5,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    } else if (!isFullyExpanded && notification.metrics.pixels > 0) {
                      scrollController.animateTo(
                        scrollController.position.maxScrollExtent,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    }
                  } else if (notification is ScrollUpdateNotification) {
                    if (notification.metrics.pixels < 0 && notification.metrics.extentBefore == 0) {
                      if (notification.dragDetails != null) {
                        Navigator.pop(context);
                      }
                      return true;
                    }
                  }
                  return false;
                },
                child: CustomScrollView(
                  controller: scrollController,
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: GestureDetector(
                              onVerticalDragUpdate: (details) {
                                if (details.primaryDelta! < 0 && !isFullyExpanded) {
                                  scrollController.animateTo(
                                    scrollController.position.maxScrollExtent,
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeOut,
                                  );
                                } else if (details.primaryDelta! > 0 && isFullyExpanded) {
                                  scrollController.animateTo(
                                    scrollController.position.maxScrollExtent * 0.5,
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeOut,
                                  );
                                }
                              },
                              child: Container(
                                width: 40,
                                height: 4,
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const Text(
                                      "기록 중",
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    // WorkoutTimer 위젯 주석 처리
                                    // WorkoutTimer(startTime: selectedGym.selectedTime),
                                    const Spacer(),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF8726E3),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: TextButton(
                                        onPressed: () {
                                          // 문제가 있으면 문제 목록 화면으로, 없으면 확인 다이얼로그 표시
                                          if (widget.problems.isNotEmpty) {
                                            Navigator.pushReplacement(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => ProblemListScreen(
                                                  problems: widget.problems,
                                                  navigateToHomeAfterComplete: true,
                                                ),
                                              ),
                                            );
                                          } else {
                                            // 문제가 없을 때 종료 확인 다이얼로그 표시
                                            showDialog(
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
                                                        // 제목
                                                        const Text(
                                                          '운동을 종료할까요?',
                                                          style: TextStyle(
                                                            fontSize: 20,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                        ),
                                                        const SizedBox(height: 8),
                                                        // 부제목
                                                        Text(
                                                          '지금까지의 기록을 저장하고 종료합니다.',
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            color: Colors.grey[800],
                                                          ),
                                                        ),
                                                        const SizedBox(height: 12),
                                                        // 버튼 영역
                                                        Row(
                                                          children: [
                                                            // 계속하기 버튼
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
                                                                  child: const Center(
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
                                                            const SizedBox(width: 12),
                                                            // 종료하기 버튼
                                                            Expanded(
                                                              child: InkWell(
                                                                onTap: () {
                                                                  Navigator.of(dialogContext).pop(); // 다이얼로그 닫기
                                                                  Navigator.of(context).pushNamedAndRemoveUntil('/homepage', (route) => false);
                                                                },
                                                                child: Container(
                                                                  height: 56,
                                                                  decoration: BoxDecoration(
                                                                    color: const Color(0xFF8726E3), // 보라색 배경
                                                                    borderRadius: BorderRadius.circular(12),
                                                                  ),
                                                                  child: const Center(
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
                                        },
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                                          foregroundColor: Colors.white,
                                        ),
                                        child: const Text(
                                          "운동 종료",
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "오늘 등반한 문제 기록이에요!",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: const Color.fromARGB(255, 0, 0, 0),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "패스 문제를 선택하면 다시 시도할 수 있어요",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 문제 목록
                    if (widget.problems.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/no_Post.png',
                                width: 200,
                                height: 200,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                '문제 목록이 비어있습니다!\n영상을 촬영해 목록을 채워주세요!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        // 하단 버튼 높이(48) + 버튼 패딩(16*2) + 추가 여백(16) + 안전 영역
                        padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).padding.bottom + 96),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _buildProblemItem(context, widget.problems[index]),
                            ),
                            childCount: widget.problems.length,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // 하단 다시 시도하기 버튼 - 문제가 있을 때만 표시
              if (widget.problems.isNotEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: ElevatedButton(
                        onPressed: selectedProblem != null ? () {
                          widget.onRetryProblem(selectedProblem!);
                          Navigator.pop(context);
                        } : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8726E3),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          disabledBackgroundColor: Colors.grey,
                        ),
                        child: const Text(
                          '다시 시도하기',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProblemItem(BuildContext context, BoulderProblem problem) {
    final bool isSelected = selectedProblem?.uid == problem.uid;
    // 패스 처리된 문제만 선택 가능 (finish가 false인 경우)
    final bool canBeSelected = !problem.finish;

    return GestureDetector(
      onTap: canBeSelected ? () {
        setState(() {
          selectedProblem = isSelected ? null : problem;
        });
      } : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? const Color(0xFF8726E3) : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 날짜
            Text(
              DateFormat('yyyy.MM.dd').format(problem.date),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),

            // 시도, 난이도, 홀드색
            ProblemAttemptRow(
              attempts: problem.tryTimes,
              width: 16,
              height: 16,
            ),
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 난이도
                ProblemInfoRow(
                  label: '난이도',
                  svgAsset: ColorConstants.getDifficultyChipAsset(problem.grade) ?? 'assets/chips/GradesImage/gradeB1.svg',
                  svgWidth: 16,
                  svgHeight: 16,
                ),
                const SizedBox(height: 12),
                
                // 홀드색
                ProblemInfoRow(
                  label: '홀드색',
                  svgAsset: ColorConstants.getHoldChipAsset(problem.hold) ?? 'assets/chips/ColorsImage/colorWhite.svg',
                  svgWidth: 16,
                  svgHeight: 16,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 만족도
            ProblemSatisfactionRow(
              isCompleted: problem.finish,
              satisfaction: problem.satisfaction,
            ),

            // 썸네일 목록
            if (problem.attempts.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    return true;
                  },
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: List.generate(
                        problem.attempts.length,
                        (index) {
                          final attempt = problem.attempts[index];
                          return Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => VideoPreviewScreen(
                                      attempt: attempt,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.grey[300], // 기본 배경색
                                  // 썸네일 있을 때만 이미지 로드
                                  image: attempt.thumbnailPath != null
                                      ? DecorationImage(
                                          image: FileImage(File(attempt.thumbnailPath!)),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: Stack( // Stack 추가하여 아이콘/텍스트 오버레이
                                  alignment: Alignment.center,
                                  children: [
                                     // 썸네일 없을 때 아이콘 표시
                                     if (attempt.thumbnailPath == null)
                                        Icon(
                                          Icons.videocam_off,
                                          color: Colors.white70,
                                          size: 24,
                                        ),
                                     // 시도 번호 텍스트 (항상 표시)
                                      Center(
                                        child: Text(
                                          '${problem.tryTimes - index}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            shadows: [
                                              Shadow(
                                                offset: Offset(0, 1),
                                                blurRadius: 3.0,
                                                color: Color.fromARGB(255, 0, 0, 0),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ]
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
} 
