import 'package:flutter/material.dart';

class EmptyRecord extends StatelessWidget {
  const EmptyRecord({super.key, required this.type});

  final EmptyRecordType type;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: screenHeight * 0.05),
        Container(
          width: 148,
          height: 156,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/no_Post.png'),
            ),
          ),
        ),
        SizedBox(height: 32),
        Text(
          switch (type) {
            EmptyRecordType.sum => '등반 기록이 요약됩니다!',
            EmptyRecordType.record => '등반을 기록해주세요!',
            EmptyRecordType.pass => '풀지 못한 문제는 여기서 확인해요!',
          },
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 16),
        Text(
          switch (type) {
            EmptyRecordType.sum => '등반 기록을 하면 월별로\n요약해서 보여드릴게요!',
            EmptyRecordType.record => '모든 등반 기록을 간편하게 등록하고\n실력 향상에 도움을 받아보세요!',
            EmptyRecordType.pass => '기록 간, 못풀었던 문제를 체크하여\n꼭완등해봐요!',
          },
          style: TextStyle(fontSize: 14, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

enum EmptyRecordType { sum, record, pass }
