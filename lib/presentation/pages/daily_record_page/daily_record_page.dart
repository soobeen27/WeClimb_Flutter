import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/user_page/model/record_problem.dart';
import 'package:weclimb_revive/presentation/pages/daily_record_page/widgets/daily_record_gym_profile.dart';
import 'package:weclimb_revive/presentation/pages/daily_record_page/widgets/daily_record_info_list_item.dart';
import 'package:weclimb_revive/presentation/providers/boulder_problem_provider.dart';
import 'package:weclimb_revive/presentation/widgets/custom_dialog.dart';

class DailyRecordPage extends ConsumerWidget {
  const DailyRecordPage({super.key, required this.recordProblem});

  final RecordProblem recordProblem;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: Column(
        children: [
          Divider(color: Colors.grey[200], height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: DailyRecordGymProfile(
              gymProfileUrl: recordProblem.gym.profileImageUrl ?? "",
              gymName: recordProblem.gym.name,
              gymAddress: recordProblem.gym.formattedLocation,
            ),
          ),
          Divider(color: Colors.grey[200], height: 1),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16),
              child: ListView.builder(
                itemCount: recordProblem.boulderProblems.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onLongPress: () {
                      showDialog(
                        context: context,
                        builder:
                            (context) => customDialog(
                              '기록 삭제',
                              '해당 기록을 삭제하시겠습니까?',
                              '삭제',
                              '취소',
                              (value) {
                                if (value) {
                                  ref
                                      .read(boulderProblemProvider.notifier)
                                      .deleteBoulderProblem(
                                        recordProblem
                                            .boulderProblems[index]
                                            .uid,
                                      );
                                  Navigator.popUntil(context, (route) {
                                    return route.settings.name == '/user';
                                  });
                                }
                              },
                              context,
                            ),
                      );
                    },
                    child: DailyRecordInfoListItem(
                      boulderProblem: recordProblem.boulderProblems[index],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
