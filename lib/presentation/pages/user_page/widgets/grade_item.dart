import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:weclimbRevive/core/constants/color_constants.dart';

class GradeItem extends StatelessWidget {
  const GradeItem({super.key, required this.count, required this.difficulty});

  final int count;
  final String difficulty;

  @override
  Widget build(BuildContext context) {
    return Container(
      // height: 16,
      child: Row(
        children: [
          SvgPicture.asset(
            ColorConstants.difficultyChipAssets[difficulty]!,
            width: 12,
            height: 12,
          ),
          SizedBox(width: 4),
          Text(count.toString(), style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
