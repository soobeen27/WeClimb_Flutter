import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimbRevive/domain/entities/boulder_problem.dart';
import 'package:weclimbRevive/domain/entities/climbing_gym.dart';
import 'package:weclimbRevive/presentation/viewmodels/problem_list_view_model.dart';
import 'package:weclimbRevive/presentation/viewmodels/camera_view_model.dart';
import 'package:weclimbRevive/presentation/pages/video_preview_screen.dart';
import 'package:weclimbRevive/presentation/pages/problem_detail_screen.dart';
import 'package:weclimbRevive/presentation/pages/climbing_summary_screen.dart';
import 'package:weclimbRevive/presentation/pages/climbing_history_screen.dart';
import 'package:weclimbRevive/core/constants/app_constants.dart';
import 'package:weclimbRevive/core/constants/color_constants.dart';
import 'package:weclimbRevive/presentation/providers/providers.dart';
import 'package:weclimbRevive/main.dart';
import 'package:intl/intl.dart';

class ProblemListScreen extends ConsumerWidget {
  final List<BoulderProblem>? problems;
  final bool navigateToHomeAfterComplete;

  const ProblemListScreen({
    Key? key,
    this.problems,
    this.navigateToHomeAfterComplete = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // CameraViewModel에서 문제 목록 가져오기
    final cameraViewModel = ref.watch(cameraViewModelProvider);
    final displayProblems = problems ?? cameraViewModel.problems;
    
    // ViewModel 초기화 시 문제 목록 전달
    final viewModel = ref.watch(problemListProvider(displayProblems));
    final selectedGym = viewModel.selectedGym;
    
    print('ProblemListScreen - 선택된 암장: ${selectedGym?.name}');
    if (selectedGym != null) {
      print('ProblemListScreen - 암장 난이도: ${selectedGym.grades}');
      print('ProblemListScreen - 프로필 이미지 URL: ${selectedGym.profileImageUrl}');
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('문제 목록'),
      ),
      body: Column(
        children: [
          if (selectedGym != null)
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey[100],
              child: Row(
                children: [
                  if (selectedGym.profileImageUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: Image.network(
                        selectedGym.profileImageUrl!,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 50,
                            height: 50,
                            color: Colors.grey[300],
                            child: const Icon(Icons.image_not_supported),
                          );
                        },
                      ),
                    ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedGym.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          selectedGym.address,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: displayProblems.isEmpty
                ? const Center(child: Text('등록된 문제가 없습니다.'))
                : ListView.builder(
                    itemCount: displayProblems.length,
                    itemBuilder: (context, index) {
                      final problem = displayProblems[index];
                      return _buildProblemCard(context, problem, selectedGym);
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: displayProblems.isNotEmpty
          ? Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                bottom: MediaQuery.of(context).padding.bottom + 20,
                top: 20,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        // 영상 정리 확인 다이얼로그 표시
                        final result = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text(AppConstants.cleanupDialogTitle),
                            content: const Text(AppConstants.cleanupDialogContent),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(false),
                                child: const Text('취소'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(true),
                                child: const Text('확인'),
                              ),
                            ],
                          ),
                        );

                        if (result == true && context.mounted) {
                          // 영상 정리 실행
                          final deletedCount = await viewModel.cleanupVideos();

                          // 등반 요약 화면으로 이동
                          if (context.mounted) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ClimbingSummaryScreen(
                                  problems: viewModel.problems,
                                  deletedVideosCount: deletedCount,
                                  onFinish: () {
                                    // 모든 화면을 팝하고 홈 화면으로 이동
                                    Navigator.of(context).popUntil((route) => route.isFirst);
                                  },
                                ),
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        '등반 완료',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  Widget _buildProblemCard(BuildContext context, BoulderProblem problem, ClimbingGym? selectedGym) {
    final dateFormat = DateFormat('yyyy.MM.dd');
    final createdAt = problem.attempts.isNotEmpty 
        ? dateFormat.format(problem.attempts.first.createdAt)
        : '';

    final gradeColor = selectedGym?.getGradeColor(problem.difficulty);
    final holdColor = _getColorFromString(problem.holdColor);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProblemDetailScreen(problem: problem),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    createdAt,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  _buildEditButton(context),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: gradeColor != null 
                                  ? _getColorFromString(gradeColor)
                                  : Colors.grey[300],
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              problem.difficulty,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: holdColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.grey[300]!,
                                width: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        problem.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: problem.isCompleted ? Colors.green[100] : Colors.orange[100],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      problem.isCompleted ? '완등' : '시도 중',
                      style: TextStyle(
                        color: problem.isCompleted ? Colors.green[700] : Colors.orange[700],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditButton(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.more_vert),
      onPressed: () {
        // 수정 메뉴 표시
        showModalBottomSheet(
          context: context,
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('수정하기'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: 수정 화면으로 이동
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('삭제하기'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: 삭제 확인 다이얼로그 표시
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getColorFromString(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'orange':
        return Colors.orange;
      case 'yellow':
        return Colors.yellow;
      case 'green':
        return Colors.green;
      case 'blue':
        return Colors.blue;
      case 'purple':
        return Colors.purple;
      case 'pink':
        return Colors.pink;
      case 'black':
        return Colors.black;
      case 'white':
        return Colors.white;
      default:
        return Colors.grey;
    }
  }

  void _handleFinishClimbing(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('등반 완료'),
        content: const Text('등반을 완료하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('확인'),
          ),
        ],
      ),
    );

    if (result == true && context.mounted) {
      // 등반 완료 처리 로직...
      
      // 등반 완료 후 홈 화면으로 이동
      if (navigateToHomeAfterComplete) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        Navigator.of(context).pop();
      }
    }
  }
}
