import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/user_page/model/record_problem.dart';
import 'package:weclimb_revive/presentation/pages/record_page/widgets/record_gym_profile.dart';
import 'package:weclimb_revive/presentation/pages/record_page/widgets/record_info_list_item.dart';

class RecordPage extends ConsumerWidget {
  const RecordPage({super.key, required this.recordProblem});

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
            child: RecordGymProfile(
              gymProfileUrl: recordProblem.gymProfileUrl,
              gymName: recordProblem.gymName,
              gymAddress: "부산 남천구",
            ),
          ),
          Divider(color: Colors.grey[200], height: 1),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16),
              child: ListView.builder(
                itemCount: recordProblem.boulderProblems.length,
                itemBuilder: (context, index) {
                  return RecordInfoListItem(
                    boulderProblem: recordProblem.boulderProblems[index],
                    pass: recordProblem.done! > 0,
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
