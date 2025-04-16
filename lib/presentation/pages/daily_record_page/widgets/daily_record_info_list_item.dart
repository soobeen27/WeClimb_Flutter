import 'package:flutter/material.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:weclimb_revive/core/constants/color_constants.dart';

class DailyRecordInfoListItem extends StatelessWidget {
  final bool isSelected;

  const DailyRecordInfoListItem({
    super.key,
    required this.boulderProblem,
    required this.pass,
    this.isSelected = false,
  });

  final BoulderProblem boulderProblem;
  final bool pass;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (pass)
            GestureDetector(
              onTap: () {},
              child: Text(
                "재시도 하기",
                style: TextStyle(fontSize: 12, color: Colors.grey[700]),
              ),
            ),
          SizedBox(height: 8),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? const Color(0xFF8726E3) : Colors.grey[300]!,
              ),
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
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  ),
                ),
                Divider(color: Colors.grey[300], height: 1),
                Padding(
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 12,
                    bottom: 12,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text("시도", style: TextStyle(fontSize: 14)),
                          Spacer(),
                          Text(
                            boulderProblem.tryTimes.toString(),
                            style: TextStyle(
                              fontSize: 14,
                              color: const Color(0xFF8726E3),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Text("난이도", style: TextStyle(fontSize: 14)),
                          Spacer(),
                          SvgPicture.asset(
                            ColorConstants.difficultyChipAssets[boulderProblem
                                .grade]!,
                            width: 12,
                            height: 12,
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Text("홀드색", style: TextStyle(fontSize: 14)),
                          Spacer(),
                          SvgPicture.asset(
                            ColorConstants.holdChipAssets[boulderProblem.hold]!,
                            width: 12,
                            height: 12,
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Text("만족도", style: TextStyle(fontSize: 14)),
                          Spacer(),
                          if (boulderProblem.satisfaction != null &&
                              boulderProblem.satisfaction != 0)
                            Row(
                              children: List.generate(
                                5,
                                (index) => Padding(
                                  padding: const EdgeInsets.only(left: 2),
                                  child: Icon(
                                    index < (boulderProblem.satisfaction ?? 0)
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    size: 20,
                                    color:
                                        index <
                                                (boulderProblem.satisfaction ??
                                                    0)
                                            ? const Color(0xFF8726E3)
                                            : Colors.grey[300],
                                  ),
                                ),
                              ),
                            )
                          else
                            Text("패스", style: TextStyle(fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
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
