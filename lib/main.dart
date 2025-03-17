import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:camera_practice/services/camera_service.dart';
import 'package:camera_practice/services/gallery_service.dart';
import 'package:camera_practice/services/permission_service.dart';
import 'package:camera_practice/viewmodels/camera_view_model.dart';
import 'package:camera_practice/views/camera_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cameras = await availableCameras();
  runApp(MyApp(cameras: cameras));
}

class MyApp extends StatelessWidget {
  final List<CameraDescription> cameras;

  const MyApp({super.key, required this.cameras});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<CameraService>(create: (_) => CameraService()),
        Provider<GalleryService>(create: (_) => GalleryService()),
        Provider<PermissionService>(
          create: (_) => PermissionService(),
        ),
        ChangeNotifierProxyProvider3<
          CameraService,
          GalleryService,
          PermissionService,
          CameraViewModel
        >(
          create:
              (_) => CameraViewModel(
                cameraService: CameraService(),
                galleryService: GalleryService(),
                permissionService: PermissionService(),
              ),
          update:
              (
                _,
                cameraService,
                galleryService,
                permissionService,
                viewModel,
              ) =>
                  viewModel ??
                  CameraViewModel(
                    cameraService: cameraService,
                    galleryService: galleryService,
                    permissionService: permissionService,
                  ),
        ),
      ],
      child: MaterialApp(
        title: '클라이밍 앱',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          // 버튼 클릭 시 애니메이션 비활성화
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          splashFactory: NoSplash.splashFactory,
        ),
        home: Builder(
          builder: (context) {
            // 올바른 컨텍스트에서 Provider 액세스
            final viewModel = Provider.of<CameraViewModel>(
              context,
              listen: false,
            );

            // FutureBuilder로 초기화를 처리
            return FutureBuilder(
              future: viewModel.initialize(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.done) {
                  return const CameraScreen();
                }
                return const Center(
                  child: CircularProgressIndicator(),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
