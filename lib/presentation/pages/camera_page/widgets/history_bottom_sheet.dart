import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'dart:developer' as developer;
import 'package:weclimb_revive/core/constants/color_constants.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/presentation/providers/boulder_problem_provider.dart';
import 'package:weclimb_revive/presentation/pages/problem_list_page/widgets/problem_info_row.dart';
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_screen.dart';
import 'package:weclimb_revive/presentation/providers/retrying_problem_id_provider.dart';

class HistoryBottomSheet extends ConsumerStatefulWidget {
  final VoidCallback onClose;
  final Function(BoulderProblem) onRetryProblem;
  final ClimbingGym selectedGym; // 현재 선택된 암장

  const HistoryBottomSheet({
    Key? key,
    required this.onClose,
    required this.onRetryProblem,
    required this.selectedGym,
  }) : super(key: key);

  @override
  ConsumerState<HistoryBottomSheet> createState() => _HistoryBottomSheetState();
}

class _HistoryBottomSheetState extends ConsumerState<HistoryBottomSheet> {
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
          child: ref.watch(boulderProblemProvider).when(
            data: (problems) {
              final oneMonthAgo = DateTime.now().subtract(const Duration(days: 30));
              final passProblems = problems.where((p) => 
                !p.finish &&
                p.date.isAfter(oneMonthAgo) &&
                p.gymName == widget.selectedGym.name
              ).toList();
              
              return Stack(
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
                              // 드래그 핸들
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
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      'assets/icons/Archive.svg',
                                      width: 24,
                                      height: 24,
                                      colorFilter: ColorFilter.mode(
                                        Colors.black,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Text(
                                      '과거 기록',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "해당 암장에서 패스한 존버 문제들이에요!",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "문제를 클릭하면 다시 시도할 수 있어요",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                        
                        // 문제 목록
                        if (passProblems.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    'assets/icons/Archive.svg',
                                    width: 100,
                                    height: 100,
                                    colorFilter: ColorFilter.mode(
                                      Colors.grey[400]!,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    '패스한 문제가 없습니다',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '최근 한 달 이내에 패스한 문제가 표시됩니다',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).padding.bottom + 96),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) => Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: _buildProblemItem(context, passProblems[index]),
                                ),
                                childCount: passProblems.length,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  // 하단 다시 시도하기 버튼 - 선택된 문제가 있을 때만 표시
                  if (passProblems.isNotEmpty)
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
                              final emptyAttempts = List.generate(
                                selectedProblem!.tryTimes,
                                (index) => Attempt(
                                  id: DateTime.now().millisecondsSinceEpoch.toString() + '_$index',
                                  videoPath: '',
                                  createdAt: DateTime.now(),
                                  originalAspectRatio: '16:9',
                                ),
                              );
                              
                              final modifiedProblem = selectedProblem!.copyWith(
                                attempts: emptyAttempts,
                              );
                              
                              ref.read(retryingProblemIdProvider.notifier).state = selectedProblem!.uid;
                              
                              Navigator.pop(context);
                              widget.onRetryProblem(modifiedProblem);
                            } : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8726E3),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              disabledBackgroundColor: Colors.grey[400],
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
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Text('오류가 발생했습니다: $error'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProblemItem(BuildContext context, BoulderProblem problem) {
    final bool isSelected = selectedProblem?.uid == problem.uid;
    final bool isRetrying = ref.watch(retryingProblemIdProvider) == problem.uid;
    
    return GestureDetector(
      onTap: () {
        if (!isRetrying) {
          setState(() {
            selectedProblem = isSelected ? null : problem;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isRetrying 
              ? Colors.grey[300]! 
              : isSelected 
                ? const Color(0xFF8726E3) 
                : Colors.grey[300]!,
            width: isRetrying || isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isRetrying ? Colors.grey[200] : Colors.white,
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
            
            // 상태 - 패스 또는 다시 시도 중
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: isRetrying ? Colors.grey[300] : Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isRetrying ? '재시도 중' : '패스',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isRetrying ? Colors.black : Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            
            // 썸네일 목록
            if (problem.attempts.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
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
                              child: Stack(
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
                                ],
                              ),
                            ),
                          ),
                        );
                      },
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