// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:weclimbRevive/data/datasources/camera_service.dart';
// import 'package:weclimbRevive/data/datasources/gallery_service.dart';
// import 'package:weclimbRevive/data/datasources/permission_service.dart';
// import 'package:weclimbRevive/data/datasources/climbing_gym_service.dart';
// import 'package:weclimbRevive/presentation/viewmodels/camera_view_model.dart';
// import 'package:weclimbRevive/presentation/viewmodels/gym_search_view_model.dart';
// import 'package:weclimbRevive/domain/entities/climbing_gym.dart';

// // 서비스 Provider들
// final climbingGymServiceProvider = Provider<ClimbingGymService>((ref) {
//   return ClimbingGymService();
// });
// final cameraServiceProvider = Provider((ref) => CameraService());
// final galleryServiceProvider = Provider((ref) => GalleryService());
// final permissionServiceProvider = Provider((ref) => PermissionService());

// // ViewModel Provider들
// final gymSearchViewModelProvider =
//     StateNotifierProvider<GymSearchViewModel, AsyncValue<List<ClimbingGym>>>(
//   (ref) => GymSearchViewModel(ref.watch(climbingGymServiceProvider)),
// );

// final cameraViewModelProvider = ChangeNotifierProvider.autoDispose((ref) => CameraViewModel(
//       cameraService: ref.read(cameraServiceProvider),
//       galleryService: ref.read(galleryServiceProvider),
//       permissionService: ref.read(permissionServiceProvider),
//     ));
