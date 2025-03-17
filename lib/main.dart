import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:camera_practice/services/camera_service.dart';
import 'package:camera_practice/services/gallery_service.dart';
import 'package:camera_practice/services/permission_service.dart';
import 'package:camera_practice/viewmodels/camera_view_model.dart';
import 'package:camera_practice/views/camera_screen.dart';
import 'package:camera_practice/models/camera_state.dart';

// 전역 변수로 Provider 정의
final cameraServiceProvider = Provider<CameraService>((ref) {
  return CameraService();
});

final galleryServiceProvider = Provider<GalleryService>((ref) {
  return GalleryService();
});

final permissionServiceProvider = Provider<PermissionService>((ref) {
  return PermissionService();
});

final cameraViewModelProvider =
    StateNotifierProvider<CameraViewModel, CameraState>((ref) {
      final cameraService = ref.watch(cameraServiceProvider);
      final galleryService = ref.watch(galleryServiceProvider);
      final permissionService = ref.watch(permissionServiceProvider);

      return CameraViewModel(
        cameraService: cameraService,
        galleryService: galleryService,
        permissionService: permissionService,
      );
    });

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cameras = await availableCameras();
  runApp(ProviderScope(child: MyApp(cameras: cameras)));
}

class MyApp extends StatelessWidget {
  final List<CameraDescription> cameras;

  const MyApp({super.key, required this.cameras});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '클라이밍 앱',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        // 버튼 클릭 시 애니메이션 비활성화
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
      ),
      home: const InitializationWrapper(),
    );
  }
}

class InitializationWrapper extends ConsumerWidget {
  const InitializationWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // cameraViewModelProvider 상태 가져오기
    final viewModel = ref.watch(cameraViewModelProvider.notifier);

    return FutureBuilder(
      future: viewModel.initialize(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return const CameraScreen();
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
