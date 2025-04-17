import 'package:flutter/material.dart';

import 'package:weclimb_revive/presentation/pages/user_page/model/record_problem.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/record_list_item.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/empty_record.dart';
import 'package:weclimb_revive/presentation/pages/daily_record_page/daily_record_page.dart';

class RecordList extends StatelessWidget {
  const RecordList({
    super.key,
    required this.recordProblems,
    required this.pass,
  });

  final List<RecordProblem> recordProblems;
  final bool pass;

  @override
  Widget build(BuildContext context) {
    if (recordProblems.isEmpty) {
      return EmptyRecord(
        type: pass ? EmptyRecordType.pass : EmptyRecordType.record,
      );
    } else {
      return Expanded(
        child: ListView.builder(
          itemCount: recordProblems.length,
          padding: EdgeInsets.only(left: 16, right: 16),
          itemBuilder:
              (context, index) => GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => DailyRecordPage(
                            recordProblem: recordProblems[index],
                          ),
                    ),
                  );
                },
                child: RecordListItem(
                  gymName: recordProblems[index].gymName,
                  tryTimes: recordProblems[index].tryTimes ?? 0,
                  completeCount: recordProblems[index].done ?? 0,
                  gradeItems: recordProblems[index].gradeItems,
                  date: recordProblems[index].date ?? DateTime.now(),
                  gymProfileUrl:
                      recordProblems[index].gym.profileImageUrl ?? '',
                  pass: pass,
                ),
              ),
        ),
      );
    }
  }
}
