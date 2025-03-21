import 'package:flutter/material.dart';
import 'package:weclimbRevive/core/constants/color_constants.dart';

/// 색상 선택 다이얼로그 (난이도 및 홀드 색상 선택)
Future<void> showColorSelectionDialog({
  required BuildContext context,
  required String title,
  required Map<String, Color> colorOptions,
  required Function(String) onColorSelected,
}) async {
  final screenSize = MediaQuery.of(context).size;
  final dialogFontSize = screenSize.width * 0.05;
  final itemSpacing = screenSize.width * 0.025;

  return showDialog(
    context: context,
    builder:
        (context) => AlertDialog(
          backgroundColor: Colors.black.withOpacity(0.9),
          title: Text(
            title,
            style: TextStyle(
              fontSize: dialogFontSize,
              color: Colors.white,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: GridView.builder(
              shrinkWrap: true,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1,
                crossAxisSpacing: itemSpacing,
                mainAxisSpacing: itemSpacing,
              ),
              itemCount: colorOptions.length,
              itemBuilder: (context, index) {
                final colorName = colorOptions.keys.elementAt(index);
                final color = colorOptions[colorName]!;
                return GestureDetector(
                  onTap: () {
                    onColorSelected(colorName);
                    Navigator.pop(context);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(
                        screenSize.width * 0.02,
                      ),
                      border:
                          color == Colors.white
                              ? Border.all(
                                color: Colors.black,
                                width: 1,
                              )
                              : null,
                    ),
                    child: Center(
                      child: Text(
                        colorName,
                        style: TextStyle(
                          color: ColorConstants.getContrastColor(
                            color,
                          ),
                          fontWeight: FontWeight.bold,
                          fontSize: dialogFontSize,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                '취소',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: dialogFontSize * 0.8,
                ),
              ),
            ),
          ],
        ),
  );
}

/// 일반 알림 다이얼로그
Future<void> showAlertDialog({
  required BuildContext context,
  required String title,
  required String message,
  String buttonText = '확인',
}) async {
  final screenSize = MediaQuery.of(context).size;
  final dialogFontSize = screenSize.width * 0.04;

  return showDialog(
    context: context,
    builder:
        (context) => AlertDialog(
          backgroundColor: Colors.black.withOpacity(0.9),
          title: Text(
            title,
            style: TextStyle(
              fontSize: dialogFontSize,
              color: Colors.white,
            ),
          ),
          content: Text(
            message,
            style: TextStyle(
              fontSize: dialogFontSize * 0.8,
              color: Colors.white,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                buttonText,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: dialogFontSize * 0.8,
                ),
              ),
            ),
          ],
        ),
  );
}
