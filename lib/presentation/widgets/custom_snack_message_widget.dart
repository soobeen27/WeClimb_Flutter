import 'package:flutter/material.dart';

SnackBar customSnackMessageWidget(BuildContext context, String message) {
  final screenWidth = MediaQuery.of(context).size.width;
  return SnackBar(
    content: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(height: 8),
        Text(
          message,
          style: TextStyle(color: Colors.white, fontSize: 14),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 8),
      ],
    ),
    width: screenWidth * 0.7,
    duration: Duration(milliseconds: 1500),
    behavior: SnackBarBehavior.floating,
    padding: EdgeInsets.symmetric(horizontal: 0),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
    backgroundColor: Colors.black.withAlpha(204),
  );
}
