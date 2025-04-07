import 'package:flutter/material.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:weclimb_revive/presentation/pages/user_page/widgets/year_month_picker_button.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/sum_list_item.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/empty_record.dart';
import 'package:weclimb_revive/presentation/pages/user_page/model/record_problem.dart';

final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

class SumList extends ConsumerWidget {
  const SumList({
    super.key,
    required this.sumProblems,
    required this.selectedDate,
  });

  final List<RecordProblem> sumProblems;
  final Function(DateTime) selectedDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            YearMonthPickerButton(
              initialDate: ref.watch(selectedDateProvider),
              onChanged: (date) {
                ref.read(selectedDateProvider.notifier).state = date;
                selectedDate(date);
              },
            ),
            const SizedBox(height: 16),
            const Text(
              '방문 암장',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child:
                  sumProblems.isEmpty
                      ? Center(child: EmptyRecord(type: EmptyRecordType.sum))
                      : ListView.builder(
                        itemCount: sumProblems.length,
                        itemBuilder: (context, index) {
                          return SumListItem(
                            gymName: sumProblems[index].gymName,
                            visitCount: sumProblems[index].visit ?? 0,
                            completeCount: sumProblems[index].done ?? 0,
                            gradeItems: sumProblems[index].gradeItems,
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
