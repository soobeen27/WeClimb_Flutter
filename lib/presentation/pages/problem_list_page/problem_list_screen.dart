import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/domain/entity/attempt.dart';
import 'package:weclimb_revive/presentation/pages/problem_list_page/problem_list_view_model.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_view_model.dart';
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_screen.dart';
import 'package:weclimb_revive/core/constants/app_constants.dart';
import 'package:weclimb_revive/core/constants/color_constants.dart';
import 'package:weclimb_revive/presentation/providers/providers.dart';
import 'package:weclimb_revive/presentation/pages/problem_list_page/widgets/problem_info_row.dart';
import 'package:weclimb_revive/main.dart';
import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:weclimb_revive/data/data_source/gallery/gallery_datasource.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:flutter_svg/flutter_svg.dart';

// 항상 false(체크 해제) 상태로 시작하도록 설정
final saveOnlyCompletedVideosProvider = StateProvider<bool>((ref) => false);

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
    final cameraViewModel = ref.watch(cameraViewModelProvider);
    final displayProblems = problems ?? cameraViewModel.problems;
    final viewModel = ref.watch(problemListViewModelProvider(displayProblems));
    final selectedGym = viewModel.selectedGym;

    return WillPopScope(
      onWillPop: () async {
        // 모든 경우에 일반 뒤로가기 동작 허용 (카메라 화면으로 돌아감)
        return true;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              // 암장 프로필 정보
              Consumer(
                builder: (context, ref, _) {
                  final selectedGym = ref.watch(cameraViewModelProvider).selectedGym;
                  if (selectedGym == null) return const SizedBox.shrink();

                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.grey[200]!,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        // 프로필 이미지
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey[100],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(32),
                            child: selectedGym.profileImageUrl != null
                                ? Image.network(
                                    selectedGym.profileImageUrl!,
                                    fit: BoxFit.cover,
                                  )
                                : Icon(
                                    Icons.location_city,
                                    size: 32,
                                    color: Colors.grey[400],
                                  ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // 암장 정보
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selectedGym.formattedLocation,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                selectedGym.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              // 기존 문제 목록
              Expanded(
                child: Consumer(
                  builder: (context, ref, _) {
                    final displayProblems = problems ?? ref.watch(cameraViewModelProvider).problems;
                    final viewModel = ref.watch(problemListViewModelProvider(displayProblems));

                    return CustomScrollView(
                      slivers: [
                        // 상단 텍스트
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "오늘 등반 완료!",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "패스 문제는 '마이페이지 - 패스'에서 다시 시도할 수 있어요!",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // 문제 목록
                        if (displayProblems.isEmpty)
                          const SliverFillRemaining(
                            child: Center(
                              child: Text("등록된 문제가 없습니다."),
                            ),
                          )
                        else
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final problem = displayProblems[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey[200]!),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // 날짜
                                        Text(
                                          DateFormat('yyyy.MM.dd').format(problem.date),
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 8),

                                        // 시도 횟수
                                        ProblemAttemptRow(
                                          attempts: problem.tryTimes,
                                          width: 24,
                                          height: 12,
                                        ),
                                        const SizedBox(height: 6),

                                        // 난이도
                                        ProblemInfoRow(
                                          label: "난이도",
                                          svgAsset: ColorConstants.getDifficultyChipAsset(problem.grade) ?? 'assets/chips/GradesImage/gradeB1.svg',
                                          svgWidth: 24,
                                          svgHeight: 12,
                                        ),
                                        const SizedBox(height: 6),

                                        // 홀드색
                                        ProblemInfoRow(
                                          label: "홀드색",
                                          svgAsset: ColorConstants.getHoldChipAsset(problem.hold) ?? 'assets/chips/ColorsImage/colorWhite.svg',
                                          svgWidth: 24,
                                          svgHeight: 12,
                                        ),
                                        const SizedBox(height: 6),

                                        // 만족도
                                        ProblemSatisfactionRow(
                                          isCompleted: problem.finish,
                                          satisfaction: problem.satisfaction,
                                        ),

                                        // 썸네일 목록
                                        if (problem.tryTimes > 0) ...[
                                          const SizedBox(height: 8),
                                          SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                ...List.generate(
                                                  problem.tryTimes,
                                                  (index) {
                                                    final attempt = problem.attempts[index];
                                                    return Padding(
                                                      padding: const EdgeInsets.only(left: 8),
                                                      child: GestureDetector(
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
                                                        child: Container(
                                                          width: 48,
                                                          height: 48,
                                                          decoration: BoxDecoration(
                                                            borderRadius: BorderRadius.circular(8),
                                                            color: Colors.grey[300], // 기본 배경색
                                                            // 썸네일 있을 때만 이미지 로드
                                                            image: attempt.thumbnailPath != null 
                                                                ? DecorationImage(
                                                                    image: FileImage(File(attempt.thumbnailPath!)),
                                                                    fit: BoxFit.cover,
                                                                  )
                                                                : null,
                                                          ),
                                                          child: Stack( // Stack 추가
                                                            alignment: Alignment.center,
                                                            children: [
                                                              // 썸네일 없을 때 아이콘
                                                              if (attempt.thumbnailPath == null)
                                                                const Icon(Icons.videocam_off, color: Colors.white70, size: 24),
                                                              // 시도 번호 텍스트 (항상 표시)
                                                              Center(
                                                                child: Text(
                                                                    '${problem.tryTimes - index}', 
                                                                    style: const TextStyle(
                                                                      color: Colors.white,
                                                                      fontSize: 16,
                                                                      fontWeight: FontWeight.bold,
                                                                      shadows: [
                                                                        Shadow(
                                                                          offset: Offset(0, 1),
                                                                          blurRadius: 3.0,
                                                                          color: Color.fromARGB(255, 0, 0, 0),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                              ),
                                                            ]
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                              childCount: displayProblems.length,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              // 하단 버튼과 체크박스
              Container(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 12,
                  bottom: Platform.isAndroid ? 16 : 0,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(
                      color: Colors.grey[200]!,
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 체크박스와 텍스트
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 32,
                          width: 32,
                          child: Consumer(
                            builder: (context, ref, _) {
                              final saveOnlyCompleted = ref.watch(saveOnlyCompletedVideosProvider);
                              return Checkbox(
                                value: saveOnlyCompleted,
                                onChanged: (value) {
                                  ref.read(saveOnlyCompletedVideosProvider.notifier).state = value ?? false;
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "갤러리에 완등 영상만 저장하기",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                "체크하면 시도 영상은 갤러리에 저장되지 않아요",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // 버튼 영역
                    Row(
                      children: [
                        // 계속 등반하기 버튼
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(color: Color(0xFF8726E3)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              "계속 등반하기",
                              style: TextStyle(
                                color: Color(0xFF8726E3),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // 이제 집에 가요 버튼
                        Expanded(
                          child: Consumer(
                            builder: (context, ref, _) {
                              final cameraViewModel = ref.watch(cameraViewModelProvider);
                              final displayProblems = problems ?? cameraViewModel.problems;
                              final viewModel = ref.watch(problemListViewModelProvider(displayProblems));
                              
                              return ElevatedButton(
                                onPressed: () async {
                                  final cameraViewModel = ref.read(cameraViewModelProvider);
                                  // 최종 데이터 업로드 시도
                                  try {
                                    print("운동 종료: 최종 데이터 업로드 시도");
                                    await cameraViewModel.finishSession(ref: ref);
                                    print("최종 데이터 업로드 완료");
                                  } catch (e) {
                                    print("최종 데이터 업로드 실패: $e");
                                  }
                                  
                                  final saveOnlyCompleted = ref.read(saveOnlyCompletedVideosProvider);
                                  if (saveOnlyCompleted) {
                                    print('전체 문제 수: ${displayProblems.length}');
                                    print('문제 상태:');
                                    for (final problem in displayProblems) {
                                      print('- ${problem.grade} / isCompleted: ${problem.finish} / satisfaction: ${problem.satisfaction}');
                                    }
                                    
                                    final attemptsToDelete = <Attempt>[];
                                    
                                    for (final problem in displayProblems) {
                                      if (!problem.finish || (problem.finish && (problem.satisfaction == null || problem.satisfaction == 0))) {
                                        // 미완등 문제나 만족도가 없는 완등 문제는 모든 시도 삭제
                                        attemptsToDelete.addAll(problem.attempts);
                                      } else if (problem.finish && problem.tryTimes > 1) {
                                        // 완등된 문제는 마지막 시도를 제외한 모든 시도 삭제
                                        attemptsToDelete.addAll(problem.attempts.sublist(0, problem.tryTimes - 1));
                                      }
                                    }
                                    
                                    print('삭제할 시도 영상 수: ${attemptsToDelete.length}');
                                    print('삭제할 시도 영상 목록:');
                                    for (final attempt in attemptsToDelete) {
                                      print('- ${attempt.videoPath}');
                                    }

                                    // 1. 먼저 필요한 데이터 저장
                                    final int deletedCount = attemptsToDelete.length;
                                    final bool shouldNavigateToHome = navigateToHomeAfterComplete;
                                    
                                    // 2. 체크박스 값 초기화
                                    ref.read(saveOnlyCompletedVideosProvider.notifier).state = false;
                                    
                                    if (attemptsToDelete.isNotEmpty) {
                                      // 3. 비동기 작업 수행 (화면 전환 전에 완료)
                                      final galleryUsecase = ref.read(galleryUsecaseProvider);
                                      final success = await galleryUsecase.deleteVideosFromGallery(attemptsToDelete);
                                      
                                      // 4. 화면 전환
                                      if (shouldNavigateToHome) {
                                        // 홈 화면으로 이동하면서 결과 정보 전달
                                        Navigator.of(context).popUntil((route) => route.isFirst);
                                        
                                        // 5. 약간의 지연 후 스낵바 표시 (메인 화면에서)
                                        WidgetsBinding.instance.addPostFrameCallback((_) {
                                          if (success) {
                                            ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
                                              SnackBar(
                                                content: Text('$deletedCount개의 미완등 영상이 삭제되었습니다.'),
                                                duration: const Duration(seconds: 2),
                                              ),
                                            );
                                          } else {
                                            ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
                                              const SnackBar(
                                                content: Text('영상 삭제에 실패했습니다.'),
                                                duration: Duration(seconds: 2),
                                              ),
                                            );
                                          }
                                        });
                                      } else {
                                        // 이전 화면으로 결과 전달
                                        Navigator.of(context).pop({'deletedCount': deletedCount, 'success': success});
                                      }
                                    } else {
                                      // 삭제할 영상이 없는 경우 그냥 화면 전환
                                      if (shouldNavigateToHome) {
                                        Navigator.of(context).popUntil((route) => route.isFirst);
                                      } else {
                                        Navigator.of(context).pop();
                                      }
                                    }
                                  } else {
                                    // 체크박스가 체크되지 않은 경우에도 값 초기화 후 네비게이션
                                    ref.read(saveOnlyCompletedVideosProvider.notifier).state = false;
                                    
                                    if (navigateToHomeAfterComplete) {
                                      Navigator.of(context).popUntil((route) => route.isFirst);
                                    } else {
                                      Navigator.of(context).pop();
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF8726E3),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  "운동 끝!",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getHoldColor(String holdColor) {
    final Map<String, Color> colors = {
      '빨': Colors.red,
      '주': Colors.orange,
      '노': Colors.yellow,
      '초': Colors.green,
      '파': Colors.blue,
      '보': Colors.purple,
      '검': Colors.black,
      '흰': Colors.white,
    };
    
    String colorKey = holdColor;
    if (holdColor.contains(' ')) {
      colorKey = holdColor.split(' ').last;
    }
    if (colorKey.length > 1) {
      colorKey = colorKey.substring(0, 1);
    }
    
    return colors[colorKey] ?? Colors.grey;
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case '4':
        return const Color(0xFF8726E3);  // 보라색
      case '5':
        return Colors.red;
      case '6':
        return Colors.orange;
      case '7':
        return Colors.yellow;
      case '8':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Future<bool> deleteLocalFiles(List<Attempt> attempts, WidgetRef ref) async {
    // 갤러리에서 파일 삭제
    try {
      // DI 컨테이너를 통해 GalleryUsecase에 접근
      final galleryUsecase = ref.read(galleryUsecaseProvider);
      
      // 갤러리에서 영상 삭제
      final success = await galleryUsecase.deleteVideosFromGallery(attempts);
      
      if (success) {
        print('갤러리에서 ${attempts.length}개의 영상 삭제 성공');
        return true;
      } else {
        print('갤러리에서 영상 삭제 실패');
        return false;
      }
    } catch (e) {
      print('갤러리 영상 삭제 중 오류 발생: $e');
      return false;
    }
  }
}

