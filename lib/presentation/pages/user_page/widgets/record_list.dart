import 'package:flutter/material.dart';

import 'package:weclimb_revive/presentation/pages/user_page/model/record_problem.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/record_list_item.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/empty_record.dart';
import 'package:weclimb_revive/presentation/pages/record_page/record_page.dart';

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
                          (context) =>
                              RecordPage(recordProblem: recordProblems[index]),
                    ),
                  );
                },
                child: RecordListItem(
                  recordProblem: recordProblems[index],
                  pass: pass,
                ),
              ),
        ),
      );
    }
  }
}
