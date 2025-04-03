import 'package:flutter/material.dart';

import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/gym_button_widget.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/grade_item.dart';

import 'package:cached_network_image/cached_network_image.dart';

class RecordListItem extends StatelessWidget {
  const RecordListItem({
    super.key,
    required this.boulderProblem,
    required this.pass,
  });
  final BoulderProblem boulderProblem;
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
                    "${boulderProblem.date.year}.${boulderProblem.date.month}.${boulderProblem.date.day}",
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
                          GymButtonWidget(gymName: boulderProblem.gymName),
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
                                "${boulderProblem.tryTimes}회",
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
                                  "${boulderProblem.tryTimes}회",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[900],
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [GradeItem(count: 12, difficulty: '빨')],
                          ),
                        ],
                      ),
                    ),
                    Spacer(),
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey, width: 1),
                        borderRadius: BorderRadius.circular(6),
                        image: DecorationImage(
                          image: CachedNetworkImageProvider(
                            'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fkclimb_gyeonggi_report_climbing.jpeg?alt=media&token=9d147dbc-646d-4cda-8d43-cc58ff9bcb3a',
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
