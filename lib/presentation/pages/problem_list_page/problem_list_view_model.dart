// import 'package:flutter/foundation.dart';
// import 'package:weclimbRevive/domain/entities/boulder_problem.dart';
// import 'package:weclimbRevive/domain/entities/attempt.dart';
// import 'package:weclimbRevive/data/datasources/camera_service.dart';
// import 'package:weclimbRevive/data/datasources/gallery_service.dart';
// import 'package:weclimbRevive/domain/entities/climbing_gym.dart';

// class ProblemListViewModel extends ChangeNotifier {
//   final List<BoulderProblem> _problems;
//   final CameraService _cameraService;
//   final GalleryService _galleryService;
//   ClimbingGym? _selectedGym;

//   ProblemListViewModel({
//     required List<BoulderProblem> problems,
//     required CameraService cameraService,
//     required GalleryService galleryService,
//     ClimbingGym? selectedGym,
//   }) : _problems = problems,
//        _cameraService = cameraService,
//        _galleryService = galleryService,
//        _selectedGym = selectedGym {
//     print('ProblemListViewModel 초기화');
//     print('초기 문제 목록 개수: ${problems.length}');
//     if (problems.isNotEmpty) {
//       for (final problem in problems) {
//         print('문제: ${problem.name}, 시도 수: ${problem.attempts.length}, 완등: ${problem.isCompleted}');
//       }
//     }
//   }

//   List<BoulderProblem> get problems => _problems;
//   ClimbingGym? get selectedGym => _selectedGym;

//   void setSelectedGym(ClimbingGym? gym) {
//     print('암장 선택: ${gym?.name ?? "없음"}');
//     _selectedGym = gym;
//     notifyListeners();
//   }

//   // 완등된 문제 목록 반환
//   List<BoulderProblem> get completedProblems {
//     final completed = _problems.where((problem) => problem.isCompleted).toList();
//     print('완등된 문제 수 계산: ${completed.length}');
//     return completed;
//   }

//   // 미완등 문제 목록 반환
//   List<BoulderProblem> get uncompletedProblems {
//     final uncompleted = _problems.where((problem) => !problem.isCompleted).toList();
//     print('미완등 문제 수 계산: ${uncompleted.length}');
//     return uncompleted;
//   }

//   // 삭제할 영상 개수 계산
//   int get videosToDeleteCount {
//     int count = 0;
//     print('\n삭제할 영상 개수 계산 시작');

//     // 완등된 문제: 마지막 시도를 제외한 모든 이전 시도
//     for (final problem in completedProblems) {
//       if (problem.attempts.length > 1) {
//         final deleteCount = problem.attempts.length - 1;
//         count += deleteCount;
//         print('완등된 문제 ${problem.name}에서 삭제할 시도 수: $deleteCount');
//       }
//     }

//     // 미완등 문제: 모든 시도
//     for (final problem in uncompletedProblems) {
//       final deleteCount = problem.attempts.length;
//       count += deleteCount;
//       print('미완등 문제 ${problem.name}에서 삭제할 시도 수: $deleteCount');
//     }

//     print('총 삭제할 영상 개수: $count\n');
//     return count;
//   }

//   /// 영상 정리 - 완등된 문제는 마지막 시도만 남기고, 미완등 문제는 전부 삭제
//   Future<int> cleanupVideos() async {
//     List<Attempt> attemptsToDelete = [];
//     print('\n영상 정리 시작');
//     print('문제 목록 개수: ${_problems.length}');
//     print('완등된 문제 수: ${completedProblems.length}');
//     print('미완등 문제 수: ${uncompletedProblems.length}');

//     if (_problems.isEmpty) {
//       print('문제 목록이 비어있어 영상 정리를 진행하지 않습니다.');
//       return 0;
//     }

//     // 완등된 문제 처리 - 마지막 시도만 남기고 나머지 시도 수집
//     for (final problem in completedProblems) {
//       print('\n완등된 문제 처리 중: ${problem.name}');
//       print('총 시도 수: ${problem.attempts.length}');
//       if (problem.attempts.length > 1) {
//         // 첫 번째 시도(가장 최근)를 제외한 모든 시도 수집
//         final attemptsToRemove = problem.attempts.sublist(1);
//         print('${problem.name}에서 삭제할 시도 수: ${attemptsToRemove.length}');
//         for (final attempt in attemptsToRemove) {
//           print('삭제할 시도 영상 경로: ${attempt.videoPath}');
//         }
//         attemptsToDelete.addAll(attemptsToRemove);
//       }
//     }

//     // 미완등 문제 처리 - 모든 시도 수집
//     for (final problem in uncompletedProblems) {
//       print('\n미완등 문제 처리 중: ${problem.name}');
//       print('총 시도 수: ${problem.attempts.length}');
//       if (problem.attempts.isNotEmpty) {
//         print('${problem.name}에서 삭제할 시도 수: ${problem.attempts.length}');
//         for (final attempt in problem.attempts) {
//           print('삭제할 시도 영상 경로: ${attempt.videoPath}');
//         }
//         attemptsToDelete.addAll(problem.attempts);
//       }
//     }

//     print('\n총 삭제할 시도 영상 수: ${attemptsToDelete.length}');

//     // 수집된 모든 시도 영상을 한 번에 삭제
//     if (attemptsToDelete.isNotEmpty) {
//       final success = await _galleryService.deleteVideosFromGallery(attemptsToDelete);
//       print('갤러리 삭제 결과: $success');

//       if (success) {
//         // 로컬 파일도 함께 정리
//         await _galleryService.deleteLocalFiles(attemptsToDelete);
//         return attemptsToDelete.length;
//       }
//     } else {
//       print('삭제할 영상이 없습니다.');
//     }

//     return 0;
//   }

//   /// 완등 상태 토글 (UI에서 사용하지 않지만 내부 로직용으로 유지)
//   Future<bool> toggleCompletionStatus(int index) async {
//     if (index < 0 || index >= _problems.length) return false;

//     final problem = _problems[index];
//     final wasCompleted = problem.isCompleted;
//     final updatedProblem = problem.copyWith(
//       isCompleted: !wasCompleted,
//     );

//     _problems[index] = updatedProblem;
//     notifyListeners();
//     return true;
//   }

//   /// 문제 정렬 - 난이도순
//   void sortByDifficulty() {
//     _problems.sort((a, b) {
//       // V0, V1, V2 등의 난이도 문자열에서 숫자만 추출
//       final aLevel = int.tryParse(a.difficulty.substring(1)) ?? 0;
//       final bLevel = int.tryParse(b.difficulty.substring(1)) ?? 0;
//       return aLevel.compareTo(bLevel);
//     });
//     notifyListeners();
//   }

//   /// 문제 정렬 - 날짜순
//   void sortByDate() {
//     _problems.sort((a, b) => b.createdAt.compareTo(a.createdAt));
//     notifyListeners();
//   }

//   /// 문제 정렬 - 완등 여부
//   void sortByCompletion() {
//     _problems.sort((a, b) {
//       if (a.isCompleted == b.isCompleted) {
//         return 0;
//       }
//       return a.isCompleted ? -1 : 1;
//     });
//     notifyListeners();
//   }

//   /// 문제 검색
//   List<BoulderProblem> searchProblems(String query) {
//     if (query.isEmpty) return _problems;

//     return _problems.where((problem) {
//       return problem.name.toLowerCase().contains(
//             query.toLowerCase(),
//           ) ||
//           problem.difficulty.toLowerCase().contains(
//             query.toLowerCase(),
//           ) ||
//           problem.holdColor.toLowerCase().contains(
//             query.toLowerCase(),
//           );
//     }).toList();
//   }
// }
