import 'package:flutter/material.dart';

import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/presentation/pages/user_page/model/record_problem.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/gym_button_widget.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/grade_item.dart';

import 'package:cached_network_image/cached_network_image.dart';

class RecordListItem extends StatelessWidget {
  const RecordListItem({
    super.key,
    required this.recordProblem,
    required this.pass,
  });
  final RecordProblem recordProblem;
  final bool pass;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          SizedBox(height: 8),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 12,
                    bottom: 12,
                  ),
                  child: Text(
                    "${recordProblem.date!.year}.${recordProblem.date!.month}.${recordProblem.date!.day}",
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ),
                Divider(color: Colors.grey[200], height: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GymButtonWidget(gymName: recordProblem.gymName),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                "시도",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                              SizedBox(width: 4),
                              Text(
                                "${recordProblem.tryTimes}회",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[900],
                                ),
                              ),
                              if (!pass) SizedBox(width: 16),
                              if (!pass)
                                Text(
                                  "완등",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              if (!pass) SizedBox(width: 4),
                              if (!pass)
                                Text(
                                  "${recordProblem.done}회",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[900],
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                "시도",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                              SizedBox(width: 8),
                              ...recordProblem.gradeItems
                                  .map(
                                    (e) => GradeItem(
                                      count: e.count,
                                      difficulty: e.difficulty,
                                    ),
                                  )
                                  .toList(),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Spacer(),
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        // border: Border.all(color: Colors.grey, width: 1),
                        borderRadius: BorderRadius.circular(6),
                        image: DecorationImage(
                          image: CachedNetworkImageProvider(
                            recordProblem.gymProfileUrl,
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 8),
        ],
      ),
    );
  }
}
