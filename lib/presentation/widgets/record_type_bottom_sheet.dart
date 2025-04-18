import 'package:flutter/material.dart';
import 'package:weclimb_revive/presentation/pages/gym_search_page/gym_search_page.dart';
import 'package:weclimb_revive/presentation/pages/simple_record_page/record_page/simple_record_page.dart';

class RecordTypeBottomSheet extends StatelessWidget {
  const RecordTypeBottomSheet({Key? key, this.onVideoRecord, this.gymName})
    : super(key: key);

  final String? gymName;
  final VoidCallback? onVideoRecord;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 드래그 핸들
        Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(2),
          ),
        ),

        // 기록 타입 옵션들
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            children: [
              // 동영상 기록 옵션
              _buildRecordOption(
                context: context,
                icon: Icons.videocam_rounded,
                title: '동영상 기록',
                subtitle: '영상과 함께 난이도를 기록해요!',
                onTap: () {
                  Navigator.pop(context);
                  if (onVideoRecord != null) {
                    onVideoRecord!();
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => const GymSearchPage(
                              searchType: GymSearchType.camera,
                            ),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 12),

              // 일반 기록 옵션
              _buildRecordOption(
                context: context,
                icon: Icons.description_outlined,
                title: '일반 기록',
                subtitle: '등반 기록만 간단하게 남겨요!',
                onTap: () {
                  if (gymName == null) {
                    Navigator.pop(context);
                    Navigator.pushNamed(
                      context,
                      '/gym_record',
                      arguments: gymName,
                    );
                  } else {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => SimpleRecordPage(gymName: gymName!),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecordOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[200]!),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF8726E3).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF8726E3), size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
