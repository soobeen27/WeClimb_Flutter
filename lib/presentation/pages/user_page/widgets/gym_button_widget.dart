import 'package:flutter/material.dart';

class GymButtonWidget extends StatelessWidget {
  final String gymName;
  final VoidCallback? onTap;

  const GymButtonWidget({super.key, required this.gymName, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: IntrinsicWidth(
        child: Container(
          height: 26,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              SizedBox(width: 9),
              Icon(Icons.location_on, color: Colors.grey[700], size: 12),
              SizedBox(width: 4),
              Text(
                gymName,
                style: TextStyle(color: Colors.grey[700], fontSize: 12),
              ),
              SizedBox(width: 9),
            ],
          ),
        ),
      ),
    );
  }
}
