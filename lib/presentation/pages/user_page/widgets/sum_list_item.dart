import 'package:flutter/material.dart';

import 'grade_item.dart';

class SumListItem extends StatelessWidget {
  const SumListItem({
    super.key,
    required this.gymName,
    required this.visitCount,
    required this.completeCount,
  });

  final String gymName;
  final int visitCount;
  final int completeCount;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 146,
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              // TODO: Navigate to home gym page
              print(gymName);
            },
            child: IntrinsicWidth(
              child: Container(
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    SizedBox(width: 9),
                    Icon(Icons.location_on, color: Colors.grey, size: 12),
                    SizedBox(width: 4),
                    Text(
                      gymName,
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    SizedBox(width: 9),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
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
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ),
                      Text('${visitCount}회', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      SizedBox(
                        width: 40,
                        child: Text(
                          '완등',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ),
                      Text('${completeCount}회', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      SizedBox(
                        width: 40,
                        child: Text(
                          '난이도',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ),
                      Expanded(child: GradeItem(count: 1, difficulty: '빨')),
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
