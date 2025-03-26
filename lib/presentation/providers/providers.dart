import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimbRevive/data/tmep/camera_service.dart';
import 'package:weclimbRevive/data/tmep/gallery_service.dart';
import 'package:weclimbRevive/data/tmep/permission_service.dart';
import 'package:weclimbRevive/data/tmep/climbing_gym_service.dart';
import 'package:weclimbRevive/presentation/pages/camera_page/camera_view_model.dart';


// 서비스 Provider들
final climbingGymServiceProvider = Provider<ClimbingGymService>((ref) {
  return ClimbingGymService();
});
final cameraServiceProvider = Provider((ref) => CameraService());
final galleryServiceProvider = Provider((ref) => GalleryService());
final permissionServiceProvider = Provider((ref) => PermissionService());

final cameraViewModelProvider = ChangeNotifierProvider.autoDispose((ref) => CameraViewModel(
      cameraService: ref.read(cameraServiceProvider),
      galleryService: ref.read(galleryServiceProvider),
      permissionService: ref.read(permissionServiceProvider),
    ));
