import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_screen.dart';
import 'dart:io';

class CurrentProblemVideosScreen extends ConsumerWidget {
  final BoulderProblem problem;

  const CurrentProblemVideosScreen({
    Key? key,
    required this.problem,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth = (screenWidth - 48) / 3; // 전체 너비에서 패딩과 간격을 뺀 후 3등분
    final itemHeight = itemWidth * 16 / 9;

    return Scaffold(
      appBar: AppBar(
        title: Text('현재 등반 영상'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              problem.attempts.length,
              (index) {
                final reversedIndex = problem.attempts.length - 1 - index;
                final attempt = problem.attempts[reversedIndex];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => VideoPreviewScreen(
                          videoPath: attempt.videoPath,
                          attempt: attempt,
                        ),
                      ),
                    );
                  },
                  child: SizedBox(
                    width: itemWidth,
                    height: itemHeight,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black, // 1:1 비율용 배경색
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // 이미지/썸네일 표시
                          Center(
                            child: Container(
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: attempt.thumbnailPath != null
                                      ? FileImage(File(attempt.thumbnailPath!))
                                      : FileImage(File(attempt.videoPath)),
                                  fit: BoxFit.contain, // 이미지 비율 유지
                                ),
                              ),
                            ),
                          ),
                          // 반투명 오버레이
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          Icon(
                            Icons.play_circle_outline,
                            color: Colors.white,
                            size: 32,
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${problem.attempts.length - index}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
} 