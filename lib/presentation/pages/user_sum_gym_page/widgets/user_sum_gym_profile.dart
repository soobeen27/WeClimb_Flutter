import 'package:flutter/material.dart';

import 'package:weclimb_revive/presentation/pages/user_page/widgets/grade_item.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/gym_button_widget.dart';

import 'package:cached_network_image/cached_network_image.dart';

class UserSumGymProfile extends StatelessWidget {
  const UserSumGymProfile({
    super.key,
    required this.gymProfileUrl,
    required this.gymName,
    required this.visitCount,
    required this.finishCount,
    required this.gradeItems,
  });

  final String gymProfileUrl;
  final String gymName;
  final int visitCount;
  final int finishCount;
  final List<GradeItem> gradeItems;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey, width: 1),
            ),
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: gymProfileUrl,
                fit: BoxFit.cover,
                placeholder:
                    (context, url) =>
                        Center(child: CircularProgressIndicator()),
                errorWidget: (context, url, error) => Icon(Icons.error),
              ),
            ),
          ),
          SizedBox(height: 16),
          GymButtonWidget(gymName: gymName),
          SizedBox(height: 8),
          Row(
            children: [
              Spacer(),
              Text(
                '누적 방문',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              SizedBox(width: 4),
              Text(
                "$visitCount회",
                style: TextStyle(fontSize: 12, color: Colors.grey[900]),
              ),
              SizedBox(width: 12),
              Text(
                '누적 완등',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              SizedBox(width: 4),
              Text(
                "$finishCount회",
                style: TextStyle(fontSize: 12, color: Colors.grey[900]),
              ),
              Spacer(),
            ],
          ),
          Row(
            children: [
              Spacer(),
              Text(
                '누적 난이도',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              SizedBox(width: 8),
              ...gradeItems.map(
                (e) => GradeItem(difficulty: e.difficulty, count: e.count),
              ),
              Spacer(),
            ],
          ),
        ],
      ),
    );
  }
}
