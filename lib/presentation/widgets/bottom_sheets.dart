import 'package:flutter/material.dart';
import 'package:weclimbRevive/domain/entities/boulder_problem.dart';
import 'package:intl/intl.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:weclimbRevive/core/constants/color_constants.dart';

class CompletionBottomSheet extends StatefulWidget {
  final BoulderProblem problem;
  final VoidCallback onNextRecord;
  final VoidCallback onFinishWorkout;

  const CompletionBottomSheet({
    Key? key,
    required this.problem,
    required this.onNextRecord,
    required this.onFinishWorkout,
  }) : super(key: key);

  @override
  State<CompletionBottomSheet> createState() => _CompletionBottomSheetState();
}

class _CompletionBottomSheetState extends State<CompletionBottomSheet> {
  int _selectedRating = 0;

  String _getRatingText() {
    switch (_selectedRating) {
      case 1:
        return 'uhm...';
      case 2:
        return '그냥 저냥 괜찮아요';
      case 3:
        return '재밌게 즐겼어요!';
      case 4:
        return '완전 맘에 들어요!';
      case 5:
        return '이런 문제만 맨날 풀고싶어요';
      default:
        return '해당 문제는 어떠셨어요?';
    }
  }

  @override
  Widget build(BuildContext context) {
    final difficultyChipAsset = ColorConstants.getDifficultyChipAsset(widget.problem.difficulty);
    final holdChipAsset = ColorConstants.getHoldChipAsset(widget.problem.holdColor);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 드래그 핸들
          Center(
            child: Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // 완등 텍스트
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              '완등',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 문제 정보 컨테이너
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.grey[300]!,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 날짜
                Text(
                  DateFormat('yyyy.MM.dd').format(DateTime.now()),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),

                // 시도, 난이도, 홀드색
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '시도',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(
                      width: 16,
                      child: Center(
                        child: Text(
                          '${widget.problem.attempts.length}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.purple,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '난이도',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SvgPicture.asset(
                      difficultyChipAsset ?? 'assets/chips/GradesImage/gradeB1.svg',
                      width: 16,
                      height: 16,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '홀드색',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SvgPicture.asset(
                      holdChipAsset ?? 'assets/chips/ColorsImage/colorWhite.svg',
                      width: 16,
                      height: 16,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 만족도 컨테이너
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.grey[300]!,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '만족도',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedRating = index + 1;
                        });
                      },
                      onHorizontalDragUpdate: (details) {
                        final RenderBox box = context.findRenderObject() as RenderBox;
                        final localPosition = box.globalToLocal(details.globalPosition);
                        final rowWidth = box.size.width;
                        final starWidth = rowWidth / 5;
                        final rating = ((localPosition.dx / starWidth) + 0.5).clamp(0, 5).floor();
                        if (rating != _selectedRating) {
                          setState(() {
                            _selectedRating = rating;
                          });
                        }
                      },
                      child: MouseRegion(
                        onEnter: (_) {
                          setState(() {
                            _selectedRating = index + 1;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(
                            index < _selectedRating ? Icons.star_rounded : Icons.star_border_rounded,
                            size: 36,
                            color: index < _selectedRating ? const Color(0xFF8726E3) : Colors.grey[400],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    _getRatingText(),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 버튼들
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onNextRecord,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: Colors.grey),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    '다음 기록 추가',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: widget.onFinishWorkout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8726E3),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    '오늘 운동 종료',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
} 