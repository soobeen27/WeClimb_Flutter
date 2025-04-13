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
    final itemHeight = itemWidth * (16.0 / 9.0);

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
                final attempt = problem.attempts[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => VideoPreviewScreen(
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
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // 썸네일 이미지 (Center + Container + DecorationImage 방식)
                            if (attempt.thumbnailPath != null)
                              Center( // 명시적 중앙 정렬
                                child: Container(
                                  decoration: BoxDecoration(
                                     // borderRadius 제거 (상위 ClipRRect에서 처리)
                                    image: DecorationImage(
                                      image: FileImage(File(attempt.thumbnailPath!)),
                                      fit: BoxFit.contain, // 비율 유지
                                    ),
                                  ),
                                  // 명시적인 크기 제거 (Center가 공간 차지)
                                ),
                              )
                            else 
                              // 썸네일 없을 때 아이콘 (기존 유지)
                              Icon(
                                Icons.videocam_off, 
                                color: Colors.white70,
                                size: 32,
                              ),
                            
                            // 반투명 오버레이 (기존 유지)
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.3),
                              ),
                            ),
                            
                            // 재생 아이콘 (기존 유지)
                             Icon(
                                Icons.play_circle_outline,
                                color: Colors.white,
                                size: 32,
                             ),
                             
                            // 시도 횟수 표시 (기존 유지)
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
                                  '${problem.tryTimes - index}',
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