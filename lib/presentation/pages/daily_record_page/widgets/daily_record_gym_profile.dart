import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';

class DailyRecordGymProfile extends StatelessWidget {
  const DailyRecordGymProfile({
    super.key,
    required this.gymProfileUrl,
    required this.gymName,
    required this.gymAddress,
  });

  final String gymProfileUrl;
  final String gymName;
  final String gymAddress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey, width: 1),
            ),
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: gymProfileUrl,
                fit: BoxFit.cover,
                placeholder:
                    (context, url) =>
                        Center(child: CircularProgressIndicator()),
                errorWidget: (context, url, error) => Icon(Icons.error),
              ),
            ),
          ),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                gymAddress,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              SizedBox(height: 4),
              Text(
                gymName,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
