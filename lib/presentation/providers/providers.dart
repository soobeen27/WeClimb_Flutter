import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_view_model.dart';
import 'package:weclimb_revive/presentation/pages/problem_list_page/problem_list_view_model.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';


// clean architecture로 리팩토링된 CameraViewModel
final cameraViewModelProvider = ChangeNotifierProvider.autoDispose<CameraViewModel>((ref) {
  return CameraViewModel(
    cameraUsecase: ref.read(cameraUsecaseProvider),
    galleryUsecase: ref.read(galleryUsecaseProvider),
    permissionUsecase: ref.read(permissionUsecaseProvider),
    videoProcessorUsecase: ref.read(videoProcessorUsecaseProvider),
    boulderProblemRepository: ref.read(boulderProblemRepositoryProvider),
  );
});

// 문제 리스트 ViewModel Provider
final problemListViewModelProvider = Provider.family<ProblemListViewModel, List<BoulderProblem>>((ref, problems) {
  return ProblemListViewModel(
    problems: problems,
    galleryUsecase: ref.read(galleryUsecaseProvider),
    selectedGym: null,
  );
});
