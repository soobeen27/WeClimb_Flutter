import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera_practice/models/boulder_problem.dart';
import 'package:camera_practice/viewmodels/problem_list_view_model.dart';
import 'package:camera_practice/views/video_preview_screen.dart';
import 'package:camera_practice/views/problem_detail_screen.dart';
import 'package:camera_practice/views/climbing_summary_screen.dart';
import 'package:camera_practice/services/camera_service.dart';
import 'package:camera_practice/services/gallery_service.dart';
import 'package:camera_practice/views/climbing_history_screen.dart';
import 'package:camera_practice/main.dart';
import 'package:camera_practice/constants/app_constants.dart';

// Problem List ViewModel Provider
final problemListViewModelProvider = Provider.autoDispose
    .family<ProblemListViewModel, List<BoulderProblem>>((
      ref,
      problems,
    ) {
      final cameraService = ref.watch(cameraServiceProvider);
      final galleryService = ref.watch(galleryServiceProvider);

      return ProblemListViewModel(
        problems: problems,
        cameraService: cameraService,
        galleryService: galleryService,
      );
    });

class ProblemListScreen extends ConsumerWidget {
  final List<BoulderProblem> problems;

  const ProblemListScreen({super.key, required this.problems});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(
      problemListViewModelProvider(problems),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('문제 목록'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ClimbingHistoryScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.summarize),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) =>
                          ClimbingSummaryScreen(problems: problems),
                ),
              );
            },
          ),
        ],
      ),
      body:
          problems.isEmpty
              ? const Center(child: Text('등록된 문제가 없습니다.'))
              : ListView.builder(
                itemCount: problems.length,
                itemBuilder: (context, index) {
                  final problem = problems[index];
                  return _buildProblemCard(
                    context,
                    problem,
                    viewModel,
                  );
                },
              ),
    );
  }

  Widget _buildProblemCard(
    BuildContext context,
    BoulderProblem problem,
    ProblemListViewModel viewModel,
  ) {
    final attempts = problem.attempts;
    if (attempts.isEmpty) return const SizedBox.shrink();

    final primaryThumbnail = attempts.first.thumbnailPath;

    return Card(
      margin: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            title: Text(
              problem.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '난이도: ${problem.difficulty}, 홀드: ${problem.holdColor}',
            ),
            trailing:
                problem.isCompleted
                    ? const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                    )
                    : null,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) =>
                          ProblemDetailScreen(problem: problem),
                ),
              );
            },
          ),
          if (primaryThumbnail != null)
            InkWell(
              onTap:
                  () => _playVideo(context, attempts.first.videoPath),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // 썸네일 이미지
                    Image.file(
                      viewModel.getThumbnailFile(primaryThumbnail),
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                    // 플레이 버튼
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          // 시도 리스트
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '시도 ${attempts.length}회',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: attempts.length,
                    itemBuilder: (context, index) {
                      final attempt = attempts[index];
                      final thumbnail = attempt.thumbnailPath;

                      if (thumbnail == null)
                        return const SizedBox.shrink();

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap:
                              () => _playVideo(
                                context,
                                attempt.videoPath,
                              ),
                          child: SizedBox(
                            width: 80,
                            height: 80,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Image.file(
                                  viewModel.getThumbnailFile(
                                    thumbnail,
                                  ),
                                  fit: BoxFit.cover,
                                  width: 80,
                                  height: 80,
                                ),
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(
                                      0.5,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow,
                                    color: Colors.white,
                                    size: 20,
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _playVideo(BuildContext context, String? videoPath) {
    if (videoPath == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => VideoPreviewScreen(videoPath: videoPath),
      ),
    );
  }
}
