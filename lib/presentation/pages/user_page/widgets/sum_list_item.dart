import 'package:flutter/material.dart';

import 'grade_item.dart';
import 'gym_button_widget.dart';
import 'package:weclimb_revive/presentation/pages/user_page/model/record_problem.dart';

class SumListItem extends StatelessWidget {
  const SumListItem({super.key, required this.recordProblem});

  final RecordProblem recordProblem;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 146,
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GymButtonWidget(gymName: recordProblem.gym.name),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 40,
                        child: Text(
                          '방문',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Text(
                        '${recordProblem.visit}회',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      SizedBox(
                        width: 40,
                        child: Text(
                          '완등',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Text(
                        '${recordProblem.done}회',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 40,
                        child: Text(
                          '난이도',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 12,
                          ),
                        ),
                      ),
                      ...recordProblem.gradeItems.map(
                        (e) =>
                            GradeItem(count: e.count, difficulty: e.difficulty),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
