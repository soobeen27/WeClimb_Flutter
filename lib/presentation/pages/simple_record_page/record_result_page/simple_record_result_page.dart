import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/presentation/pages/daily_record_page/widgets/daily_record_gym_profile.dart';
import 'package:weclimb_revive/presentation/pages/daily_record_page/widgets/daily_record_info_list_item.dart';
import 'package:weclimb_revive/presentation/providers/current_recording_provider.dart';
import 'package:weclimb_revive/presentation/pages/home_page/home_page.dart';
import 'package:weclimb_revive/presentation/providers/boulder_problem_provider.dart';

class SimpleRecordResultPage extends ConsumerWidget {
  const SimpleRecordResultPage({
    super.key,
    required this.gym,
    required this.boulderProblems,
  });

  final ClimbingGym gym;
  final List<BoulderProblem> boulderProblems;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        top: true,
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              DailyRecordGymProfile(
                gymProfileUrl: gym.profileImageUrl ?? "",
                gymName: gym.name,
                gymAddress: gym.formattedLocation,
              ),
              const SizedBox(height: 16),
              Divider(color: Colors.grey[200], height: 1),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount:
                      (boulderProblems.isEmpty
                          ? 1
                          : boulderProblems.length + 1),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return description();
                    }
                    if (boulderProblems.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    final problemIndex = index - 1;
                    if (problemIndex >= 0 &&
                        problemIndex < boulderProblems.length) {
                      final problem = boulderProblems[problemIndex];
                      if (problem != null) {
                        return DailyRecordInfoListItem(boulderProblem: problem);
                      }
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _resultPageButton(
                    ref,
                    '계속 등반하기',
                    Colors.black,
                    Colors.white,
                    Colors.grey[300]!,
                    () {
                      Navigator.pop(context);
                    },
                  ),
                  _resultPageButton(
                    ref,
                    '이제 집에 가요',
                    Colors.white,
                    const Color(0xFF8726E3),
                    Colors.grey[300]!,
                    () {
                      if (boulderProblems.isNotEmpty) {
                        ref
                            .read(boulderProblemProvider.notifier)
                            .createBoulderProblems(boulderProblems);
                      }
                      ref.read(currentRecordingProvider.notifier).init();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomePage(),
                        ),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget description() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '오늘 등반 완료',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Text(
          '오늘도 고생하셨어요!',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
        ),
        Text(
          "패스 문제는 '마이페이지 - 패스'에서 다시 시도할 수 있어요!",
          style: TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _resultPageButton(
    WidgetRef ref,
    String text,
    Color textColor,
    Color backgroundColor,
    Color borderColor,
    Function() onTap,
  ) {
    return GestureDetector(
      onTap: () {
        onTap();
      },
      child: Container(
        width: 155,
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
