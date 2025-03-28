import 'package:flutter/material.dart';
import 'package:weclimbRevive/domain/entity/boulder_problem.dart';

import 'package:weclimbRevive/presentation/pages/user_page/widgets/year_month_picker_button.dart';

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
    return Container(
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
            Expanded(
              child: ListView.builder(
                itemCount: widget.boulderProblems.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(widget.boulderProblems[index].name),
                    subtitle: Text(widget.boulderProblems[index].difficulty),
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
