import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/presentation/providers/current_recording_provider.dart';
import 'package:weclimb_revive/core/constants/color_constants.dart';
import 'package:weclimb_revive/presentation/widgets/custom_snack_message_widget.dart';

class GradeHoldButton extends ConsumerStatefulWidget {
  const GradeHoldButton({super.key, required this.gym, required this.type});

  final ClimbingGym gym;
  final GradeHold type;

  @override
  ConsumerState<GradeHoldButton> createState() => _GradeHoldButtonState();
}

class _GradeHoldButtonState extends ConsumerState<GradeHoldButton> {
  @override
  Widget build(BuildContext context) {
    final gradeHold = widget.type == GradeHold.grade ? '난이도' : '홀드색';
    final GlobalKey buttonKey = GlobalKey();
    final currentState = ref.watch(currentRecordingProvider);
    final selectedValue =
        widget.type == GradeHold.grade ? currentState.grade : currentState.hold;

    void showCustomMenu() {
      final RenderBox renderBox =
          buttonKey.currentContext!.findRenderObject() as RenderBox;
      final Offset offset = renderBox.localToGlobal(Offset.zero);
      final Size size = renderBox.size;

      final RelativeRect position = RelativeRect.fromLTRB(
        offset.dx,
        offset.dy + size.height,
        offset.dx + size.width,
        offset.dy,
      );

      final List<String> value = switch (widget.type) {
        GradeHold.grade =>
          widget.gym.grades.map((e) => e['name'].toString()).toList(),
        GradeHold.hold =>
          ColorConstants.holdColors.keys.map((e) => e.toString()).toList(),
      };

      showMenu(
        context: context,
        position: position,
        color: Colors.white,
        items:
            value
                .map(
                  (e) => PopupMenuItem(
                    value: e,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SvgPicture.asset(
                          widget.type == GradeHold.grade
                              ? ColorConstants.difficultyChipAssets[e]!
                              : ColorConstants.holdChipAssets[e]!,
                          width: 12,
                          height: 12,
                        ),
                        const SizedBox(width: 8),
                        Text(e),
                      ],
                    ),
                  ),
                )
                .toList(),
      ).then((value) {
        if (value != null) {
          switch (widget.type) {
            case GradeHold.grade:
              ref.read(currentRecordingProvider.notifier).setGrade(value);
              break;
            case GradeHold.hold:
              ref.read(currentRecordingProvider.notifier).setHold(value);
              break;
          }
        }
      });
    }

    return GestureDetector(
      onTap: () {
        if (ref.read(currentRecordingProvider).isUpdate) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(customSnackMessageWidget(context, '수정중엔 변경할 수 없어요.'));
        } else {
          showCustomMenu();
        }
      },
      child: Container(
        key: buttonKey,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Text(gradeHold, style: TextStyle(fontSize: 14)),
            const SizedBox(width: 16),
            if (selectedValue != 'init')
              SvgPicture.asset(
                widget.type == GradeHold.grade
                    ? ColorConstants.difficultyChipAssets[selectedValue] ??
                        ColorConstants.difficultyChipAssets['기타']!
                    : ColorConstants.holdChipAssets[selectedValue] ??
                        ColorConstants.holdChipAssets['기타']!,
                width: 24,
                height: 24,
              )
            else
              SvgPicture.asset(
                'assets/icons/chevronDownIcon.svg',
                width: 24,
                height: 24,
                colorFilter: const ColorFilter.mode(
                  Colors.black,
                  BlendMode.srcIn,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum GradeHold { grade, hold }
