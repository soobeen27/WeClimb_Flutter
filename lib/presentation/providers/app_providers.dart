import 'dart:io';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimbRevive/domain/entity/boulder_problem.dart';
import 'package:weclimbRevive/presentation/pages/problem_list_page/problem_list_view_model.dart';
import 'package:weclimbRevive/presentation/providers/providers.dart';
import 'package:video_player/video_player.dart';

// ProblemListViewModel 프로바이더
final problemListProvider = Provider.family<ProblemListViewModel, List<BoulderProblem>>((ref, problems) {
  final cameraService = ref.watch(cameraServiceProvider);
  final galleryService = ref.watch(galleryServiceProvider);
  return ProblemListViewModel(
    problems: problems,
    cameraService: cameraService,
    galleryService: galleryService,
    selectedGym: null,
  );
});

// VideoPlayerNotifier는 더 이상 필요 없음
// 각 화면에서 직접 상태를 관리하는 방식으로 변경 