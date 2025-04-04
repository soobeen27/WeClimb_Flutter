import 'package:flutter/material.dart';

import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/record_list_item.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/empty_record.dart';

class RecordList extends StatelessWidget {
  const RecordList({
    super.key,
    required this.boulderProblems,
    required this.pass,
  });

  final List<BoulderProblem> boulderProblems;
  final bool pass;

  @override
  Widget build(BuildContext context) {
    if (boulderProblems.isEmpty) {
      return EmptyRecord(
        type: pass ? EmptyRecordType.pass : EmptyRecordType.record,
      );
    } else {
      return Expanded(
        child: ListView.builder(
          itemCount: boulderProblems.length,
          padding: EdgeInsets.only(left: 16, right: 16),
          itemBuilder:
              (context, index) => RecordListItem(
                boulderProblem: boulderProblems[index],
                pass: pass,
              ),
        ),
      );
    }
  }
}
