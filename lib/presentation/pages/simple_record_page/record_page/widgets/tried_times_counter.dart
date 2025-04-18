import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:weclimb_revive/presentation/providers/current_recording_provider.dart';

class TriedTimesCounter extends ConsumerWidget {
  const TriedTimesCounter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '시도 횟수',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  final triedTimes =
                      ref.watch(currentRecordingProvider).tryTimes ?? 1;
                  final initialTryTimes =
                      ref.read(currentRecordingProvider).tryTimes ?? 1;
                  if (triedTimes > initialTryTimes) {
                    ref
                        .read(currentRecordingProvider.notifier)
                        .setTryTimes(triedTimes - 1);
                  }
                },
                child: SvgPicture.asset(
                  'assets/icons/minusIcon.svg',
                  width: 28,
                  height: 28,
                ),
              ),
              Spacer(),
              Text(
                '${ref.watch(currentRecordingProvider).tryTimes ?? 1}회',
                style: TextStyle(fontSize: 14),
              ),
              Spacer(),
              GestureDetector(
                onTap: () {
                  final triedTimes =
                      ref.watch(currentRecordingProvider).tryTimes ?? 1;
                  ref
                      .read(currentRecordingProvider.notifier)
                      .setTryTimes(triedTimes + 1);
                },
                child: SvgPicture.asset(
                  'assets/icons/addTriedTimesIcon.svg',
                  width: 28,
                  height: 28,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
