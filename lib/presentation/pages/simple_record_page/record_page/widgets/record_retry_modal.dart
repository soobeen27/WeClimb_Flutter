import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/daily_record_page/widgets/daily_record_info_list_item.dart';
import 'package:weclimb_revive/presentation/providers/current_recording_provider.dart';
import 'package:weclimb_revive/core/constants/color_constants.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/presentation/providers/boulder_problem_provider.dart';
import 'package:weclimb_revive/presentation/widgets/custom_snack_message_widget.dart';

enum RetryModalType { today, history }

class RecordRetryModal extends ConsumerStatefulWidget {
  const RecordRetryModal({super.key, required this.retryModalType});

  final RetryModalType retryModalType;

  @override
  ConsumerState<RecordRetryModal> createState() => _RecordRetryModalState();
}

class _RecordRetryModalState extends ConsumerState<RecordRetryModal> {
  int? selectedIndex;
  late String title;
  late String secondaryTitle;
  late String tertiaryTitle;

  @override
  void initState() {
    super.initState();
    title = switch (widget.retryModalType) {
      RetryModalType.today => '📝오늘 기록',
      RetryModalType.history => '🧾과거 기록',
    };
    secondaryTitle = switch (widget.retryModalType) {
      RetryModalType.today => '오늘 등반한 문제 기록이에요!',
      RetryModalType.history => '해당 암장에서 패스한 존버 문제들이에요!',
    };
    tertiaryTitle = switch (widget.retryModalType) {
      RetryModalType.today => '원하는 문제를 클릭하면 다시 풀 수 있어요',
      RetryModalType.history => '문제를 클릭하면 다시 시도할 수 있어요',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  secondaryTitle,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tertiaryTitle,
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Flexible(
            child:
                widget.retryModalType == RetryModalType.today
                    ? _buildTodayList()
                    : _buildHistoryList(),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () {
              if (selectedIndex == null) return;

              if (widget.retryModalType == RetryModalType.today) {
                final boulderProblems =
                    ref.read(currentRecordingProvider).boulderProblem;
                ref
                    .read(currentRecordingProvider.notifier)
                    .setUpdateProblem(true, boulderProblems[selectedIndex!]);
              } else {
                final problems = ref.read(boulderProblemProvider).value;
                if (problems == null) return;

                final filteredProblems =
                    problems
                        .where(
                          (e) =>
                              e.gymName ==
                              ref.read(currentRecordingProvider).gymName,
                        )
                        .where((e) => e.finish == false)
                        .toList();

                ref
                    .read(currentRecordingProvider.notifier)
                    .setUpdateProblem(false, filteredProblems[selectedIndex!]);
              }
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                customSnackMessageWidget(context, '이전 문제를 재시도합니다.'),
              );
            },
            child: Container(
              width: MediaQuery.of(context).size.width * 0.7,
              height: 40,
              decoration: BoxDecoration(
                color:
                    selectedIndex != null
                        ? const Color(0xFF8726E3)
                        : Colors.grey,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text(
                  '다시 시도하기',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildTodayList() {
    final boulderProblems = ref.read(currentRecordingProvider).boulderProblem;
    return boulderProblems.isEmpty
        ? const Center(
          child: Text(
            '아직 등반한\n문제가 없어요!',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        )
        : ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: boulderProblems.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedIndex = index;
                });
              },
              child: DailyRecordInfoListItem(
                boulderProblem: boulderProblems[index],
                isSelected: selectedIndex == index,
              ),
            );
          },
        );
  }

  Widget _buildHistoryList() {
    return ref
        .watch(boulderProblemProvider)
        .when(
          data: (problems) {
            final filteredProblems =
                problems
                    .where(
                      (e) =>
                          e.gymName ==
                          ref.read(currentRecordingProvider).gymName,
                    )
                    .where((e) => e.finish == false)
                    .toList();
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filteredProblems.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedIndex = index;
                    });
                  },
                  child: DailyRecordInfoListItem(
                    boulderProblem: filteredProblems[index],
                    isSelected: selectedIndex == index,
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        );
  }
}
