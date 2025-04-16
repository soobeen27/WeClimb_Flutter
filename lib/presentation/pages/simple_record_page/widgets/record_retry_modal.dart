import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/daily_record_page/widgets/daily_record_info_list_item.dart';
import 'package:weclimb_revive/presentation/providers/current_recording_provider.dart';
import 'package:weclimb_revive/core/constants/color_constants.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RecordRetryModal extends ConsumerStatefulWidget {
  const RecordRetryModal({super.key});

  @override
  ConsumerState<RecordRetryModal> createState() => _RecordRetryModalState();
}

class _RecordRetryModalState extends ConsumerState<RecordRetryModal> {
  int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final boulderProblems = ref.watch(currentRecordingProvider).boulderProblem;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '기록중',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  '오늘 등반한 문제 기록이에요!',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
                ),
                SizedBox(height: 8),
                Text(
                  "패스 문제는 '마이페이지 - 패스'에서 다시 시도할 수 있어요!",
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: boulderProblems.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedIndex = index;
                    });
                    print(boulderProblems[selectedIndex!].satisfaction);
                  },
                  child: DailyRecordInfoListItem(
                    boulderProblem: boulderProblems[index],
                    pass: !boulderProblems[index].finish,
                    isSelected: selectedIndex == index,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Container(
              width: MediaQuery.of(context).size.width * 0.7,
              height: 40,
              decoration: BoxDecoration(
                color:
                    selectedIndex != null
                        ? const Color(0xFF8726E3)
                        : Colors.grey,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '다시 시도하기',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 32),
        ],
      ),
    );
  }
}
