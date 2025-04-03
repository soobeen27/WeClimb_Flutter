import 'package:flutter/material.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

import 'package:weclimb_revive/presentation/pages/user_page/widgets/year_month_picker_button.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/sum_list_item.dart';

class SumList extends StatefulWidget {
  SumList({super.key, required this.boulderProblems})
    : initialDate = DateTime.now();

  final DateTime initialDate;
  final List<BoulderProblem> boulderProblems;

  @override
  State<SumList> createState() => _SumListState();
}

class _SumListState extends State<SumList> {
  int? selectedYear;
  int? selectedMonth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            YearMonthPickerButton(
              initialDate: widget.initialDate,
              onChanged: (date) {
                setState(() {
                  selectedYear = date.year;
                  selectedMonth = date.month;
                });
              },
            ),
            const SizedBox(height: 16),
            const Text(
              '방문 암장',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: widget.boulderProblems.length,
                itemBuilder: (context, index) {
                  // return ListTile(
                  //   title: Text(widget.boulderProblems[index].gymName),
                  //   subtitle: Text(widget.boulderProblems[index].grade),
                  // );
                  return SumListItem(
                    gymName: widget.boulderProblems[index].gymName,
                    visitCount: 8,
                    completeCount: 1,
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
