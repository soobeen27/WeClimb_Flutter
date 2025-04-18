import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/providers/current_recording_provider.dart';

class FinishPassButton extends ConsumerWidget {
  const FinishPassButton({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isSelected = ref.watch(currentRecordingProvider).finish ?? true;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildToggleButton(
          ref,
          ref.read(currentRecordingProvider).finish == null,
          '완등',
          const Color(0xFF8726E3),
          isSelected,
          () {
            ref.read(currentRecordingProvider.notifier).setFinish(true);
          },
        ),
        Spacer(),
        _buildToggleButton(
          ref,
          ref.read(currentRecordingProvider).finish == null,
          '패스',
          Colors.grey[300]!,
          !isSelected,
          () {
            ref.read(currentRecordingProvider.notifier).setFinish(false);
          },
        ),
      ],
    );
  }

  Widget _buildToggleButton(
    WidgetRef ref,
    bool isInit,
    String text,
    Color selectedColor,
    bool isSelected,
    Function() onTap,
  ) {
    return GestureDetector(
      onTap: () {
        onTap();
      },
      child: Container(
        width: 136,
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        decoration: BoxDecoration(
          color:
              isInit
                  ? Colors.white
                  : isSelected
                  ? selectedColor
                  : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color:
                isInit
                    ? Colors.grey[300]!
                    : isSelected
                    ? Colors.transparent
                    : Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color:
                  isInit
                      ? Colors.black
                      : isSelected
                      ? Colors.white
                      : Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}
