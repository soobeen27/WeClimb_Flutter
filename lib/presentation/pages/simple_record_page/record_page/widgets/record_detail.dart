import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/simple_record_page/record_page/widgets/finish_pass_button.dart';
import 'package:weclimb_revive/presentation/pages/simple_record_page/record_page/widgets/grade_hold_button.dart';
import 'package:weclimb_revive/presentation/pages/simple_record_page/record_page/widgets/record_satisfaction.dart';
import 'package:weclimb_revive/presentation/pages/simple_record_page/record_page/widgets/tried_times_counter.dart';
import 'package:weclimb_revive/presentation/providers/current_recording_provider.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/presentation/pages/simple_record_page/record_page/widgets/record_retry_modal.dart';
import 'package:weclimb_revive/presentation/pages/simple_record_page/record_result_page/simple_record_result_page.dart';
import 'package:weclimb_revive/presentation/widgets/custom_snack_message_widget.dart';
import 'package:weclimb_revive/presentation/widgets/custom_dialog.dart';

class RecordDetail extends ConsumerStatefulWidget {
  const RecordDetail({super.key, required this.gym});

  final ClimbingGym gym;

  @override
  ConsumerState<RecordDetail> createState() => _RecordDetailState();
}

class _RecordDetailState extends ConsumerState<RecordDetail> {
  @override
  Widget build(BuildContext context) {
    DateTime date = ref.watch(currentRecordingProvider).date ?? DateTime.now();

    void showRetryModal(RetryModalType type) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder:
            (context) => Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: RecordRetryModal(retryModalType: type),
            ),
      );
    }

    void showWrittenNothingMessage() {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(customSnackMessageWidget(context, '모든 항목을 입력해주세요!'));
    }

    void showNewProblemMessage() {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(customSnackMessageWidget(context, '새로운 기록을 시작합니다!'));
    }

    void showDoneDialog() {
      showDialog(
        context: context,
        builder:
            (context) => customDialog(
              '운동을 종료할까요?.',
              '지금까지의 기록을 저장하고 종료합니다.',
              '종료하기',
              '계속하기',
              (bool value) {
                if (value) {}
              },
              context,
            ),
      );
    }

    void showWrittenButCurrentDialog() {
      showDialog(
        context: context,
        builder:
            (context) => customDialog(
              '아직 완성하지 않은 기록이 있어요!',
              '그래도 종료할까요?',
              '종료하기',
              '계속하기',
              (bool value) {
                if (value) {}
              },
              context,
            ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  '기록 횟수: ${ref.watch(currentRecordingProvider).recordCount ?? 0}',
                  style: TextStyle(fontSize: 14),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    showRetryModal(RetryModalType.today);
                  },
                  child: Text(
                    '📝오늘 기록',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () {
                    showRetryModal(RetryModalType.history);
                  },
                  child: Text(
                    '🧾과거 기록',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                top: 8,
                bottom: 8,
              ),
              decoration: BoxDecoration(
                // color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: GestureDetector(
                onTap: () async {
                  final selectedDate = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                    helpText: '등반 날짜를 선택해주세요',
                    cancelText: '취소',
                    confirmText: '확인',
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.light(
                            primary: const Color(0xFF8726E3),
                            onPrimary: Colors.white,
                            surface: Colors.white,
                            onSurface: Colors.black,
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (selectedDate != null) {
                    ref
                        .read(currentRecordingProvider.notifier)
                        .setDate(selectedDate);
                  }
                },
                child: Row(
                  children: [
                    Text(
                      '등반 날짜',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(date.koString(), style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                GradeHoldButton(gym: widget.gym, type: GradeHold.grade),
                Spacer(),
                GradeHoldButton(gym: widget.gym, type: GradeHold.hold),
              ],
            ),
            const SizedBox(height: 16),
            TriedTimesCounter(),
            const SizedBox(height: 16),
            FinishPassButton(),
            const SizedBox(height: 16),
            RecordSatisfaction(),
            const SizedBox(height: 16),
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    try {
                      ref
                          .read(currentRecordingProvider.notifier)
                          .finishCurrentRecord();
                      ScaffoldMessenger.of(context).showSnackBar(
                        customSnackMessageWidget(context, '새로운 기록을 시작합니다!'),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        customSnackMessageWidget(context, '모든 항목을 입력해주세요!'),
                      );
                    }
                  },
                  child: Container(
                    width: 155,
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Center(
                      child: Text(
                        '다음 기록 추가',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                Spacer(),
                GestureDetector(
                  onTap: () {
                    try {
                      ref
                          .read(currentRecordingProvider.notifier)
                          .finishCurrentRecord();
                      showDialog(
                        context: context,
                        builder:
                            (context) => customDialog(
                              '운동을 종료할까요?.',
                              '지금까지의 기록을 저장하고 종료합니다.',
                              '종료하기',
                              '계속하기',
                              (bool value) {
                                if (value) {
                                  if (ref
                                      .read(currentRecordingProvider.notifier)
                                      .validateCurrentRecord()) {
                                    ref
                                        .read(currentRecordingProvider.notifier)
                                        .finishCurrentRecord();
                                  }
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => SimpleRecordResultPage(
                                            gym: widget.gym,
                                            boulderProblems:
                                                ref
                                                    .read(
                                                      currentRecordingProvider,
                                                    )
                                                    .boulderProblem,
                                          ),
                                    ),
                                  );
                                }
                              },
                              context,
                            ),
                      );
                    } catch (e) {
                      if (ref
                          .watch(currentRecordingProvider)
                          .boulderProblem
                          .isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          customSnackMessageWidget(context, '모든 항목을 입력해주세요!'),
                        );
                      } else {
                        showDialog(
                          context: context,
                          builder:
                              (context) => customDialog(
                                '아직 완성하지 않은 기록이 있어요!',
                                '그래도 종료할까요?',
                                '종료하기',
                                '계속하기',
                                (bool value) {
                                  if (value) {
                                    try {
                                      ref
                                          .read(
                                            currentRecordingProvider.notifier,
                                          )
                                          .finishCurrentRecord();
                                    } catch (e) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        customSnackMessageWidget(
                                          context,
                                          '모든 항목을 입력해주세요!',
                                        ),
                                      );
                                    }
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => SimpleRecordResultPage(
                                              gym: widget.gym,
                                              boulderProblems:
                                                  ref
                                                      .read(
                                                        currentRecordingProvider,
                                                      )
                                                      .boulderProblem,
                                            ),
                                      ),
                                    );
                                  }
                                },
                                context,
                              ),
                        );
                      }
                    }
                  },
                  child: Container(
                    width: 155,
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8726E3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '오늘 기록 완료',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
    );
  }
}

extension KoString on DateTime {
  String koString() {
    if (year == DateTime.now().year &&
        month == DateTime.now().month &&
        day == DateTime.now().day) {
      return '오늘';
    }
    return '$year년 $month월 $day일';
  }
}
