import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/providers/current_recording_provider.dart';

class RecordSatisfaction extends ConsumerWidget {
  const RecordSatisfaction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String description =
        ref.watch(currentRecordingProvider).finish ?? false
            ? switch (ref.watch(currentRecordingProvider).satisfaction ?? 0) {
              1 => 'uhm...',
              2 => '그냥 저냥 괜찮아요',
              3 => '재밌게 즐겼어요',
              4 => '완전 맘에 들어요',
              5 => '이런 문제만 맨날 풀고싶어요🔥',
              _ => '오늘은 패스지만, 다음엔 완등으로...',
            }
            : '';

    return Container(
      padding: EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 8),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '만족도',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSize(
                duration: Duration(milliseconds: 300),
                child:
                    ref.watch(currentRecordingProvider).finish ?? true
                        ? GestureDetector(
                          onHorizontalDragUpdate: (details) {
                            final RenderBox box =
                                context.findRenderObject() as RenderBox;
                            final localPosition = box.globalToLocal(
                              details.globalPosition,
                            );
                            final width = box.size.width;
                            final index =
                                (localPosition.dx / (width / 5))
                                    .clamp(0, 4)
                                    .floor();
                            ref
                                .read(currentRecordingProvider.notifier)
                                .setSatisfaction(index + 1);
                          },
                          child: Row(
                            children: List.generate(
                              5,
                              (index) => Padding(
                                padding: const EdgeInsets.only(left: 16),
                                child: GestureDetector(
                                  onTap: () {
                                    ref
                                        .read(currentRecordingProvider.notifier)
                                        .setSatisfaction(index + 1);
                                  },
                                  child: Icon(
                                    index <
                                            (ref
                                                    .watch(
                                                      currentRecordingProvider,
                                                    )
                                                    .satisfaction ??
                                                5)
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    size: 35,
                                    color:
                                        index <
                                                (ref
                                                        .watch(
                                                          currentRecordingProvider,
                                                        )
                                                        .satisfaction ??
                                                    5)
                                            ? const Color(0xFF8726E3)
                                            : Colors.grey[300],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                        : Text(
                          '오늘은 패스지만, 다음엔 완등으로...',
                          style: TextStyle(fontSize: 14),
                        ),
              ),
            ],
          ),
          SizedBox(height: 8),
          if (description.isNotEmpty)
            Center(child: Text(description, style: TextStyle(fontSize: 10))),
        ],
      ),
    );
  }
}
