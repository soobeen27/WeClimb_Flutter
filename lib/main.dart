import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:weclimbRevive/models/boulder_problem.dart';
import 'package:weclimbRevive/services/camera_service.dart';
import 'package:weclimbRevive/services/gallery_service.dart';
import 'package:weclimbRevive/services/permission_service.dart';
import 'package:weclimbRevive/viewmodels/camera_view_model.dart';
import 'package:weclimbRevive/viewmodels/problem_list_view_model.dart';
import 'package:weclimbRevive/viewmodels/video_player_view_model.dart';
import 'package:weclimbRevive/views/camera_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Riverpod 서비스 프로바이더
final cameraServiceProvider = Provider<CameraService>(
  (ref) => CameraService(),
);
final galleryServiceProvider = Provider<GalleryService>(
  (ref) => GalleryService(),
);
final permissionServiceProvider = Provider<PermissionService>(
  (ref) => PermissionService(),
);

// ViewModel 프로바이더
final cameraViewModelProvider =
    ChangeNotifierProvider<CameraViewModel>((ref) {
      final cameraService = ref.watch(cameraServiceProvider);
      final galleryService = ref.watch(galleryServiceProvider);
      final permissionService = ref.watch(permissionServiceProvider);

      return CameraViewModel(
        cameraService: cameraService,
        galleryService: galleryService,
        permissionService: permissionService,
      );
    });

// ProblemListViewModel 프로바이더
final problemListViewModelProvider =
    Provider.family<ProblemListViewModel, List<BoulderProblem>>((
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

// VideoPlayerViewModel 프로바이더
final videoPlayerViewModelProvider =
    ChangeNotifierProvider.family<VideoPlayerViewModel, String>((
      ref,
      videoPath,
    ) {
      return VideoPlayerViewModel(videoPath);
    });

List<CameraDescription>? cameras;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Firebase 초기화
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase 초기화 성공');
  } catch (e) {
    print('Firebase 초기화 실패: $e');
    // Firebase 초기화 실패해도 앱은 계속 실행
  }

  // 사용 가능한 카메라 가져오기
  cameras = await availableCameras();

  runApp(ProviderScope(child: MyApp(cameras: cameras!)));
}

class MyApp extends ConsumerWidget {
  final List<CameraDescription> cameras;

  const MyApp({super.key, required this.cameras});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: '클라이밍 앱',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        // 버튼 클릭 시 애니메이션 비활성화
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
      ),
      home: Consumer(
        builder: (context, ref, _) {
          // Provider 접근을 위한 참조만 가져오고 즉시 사용하지 않음
          return CameraInitializer(ref: ref);
        },
      ),
    );
  }
}

// 초기화를 한 번만 실행하기 위한 StatefulWidget
class CameraInitializer extends StatefulWidget {
  final WidgetRef ref;

  const CameraInitializer({super.key, required this.ref});

  @override
  State<CameraInitializer> createState() => _CameraInitializerState();
}

class _CameraInitializerState extends State<CameraInitializer> {
  late Future<void> _initializeFuture;

  @override
  void initState() {
    super.initState();
    final viewModel = widget.ref.read(cameraViewModelProvider);
    // initState에서 한 번만 초기화 시작
    _initializeFuture = viewModel.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initializeFuture,
      builder: (context, snapshot) {
        // 오류 발생 시 처리
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 60,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '카메라 초기화 오류',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${snapshot.error}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        final viewModel = widget.ref.read(
                          cameraViewModelProvider,
                        );
                        // 다시 시도 버튼 클릭 시 초기화 재시작
                        _initializeFuture = viewModel.initialize();
                      });
                    },
                    child: const Text('다시 시도'),
                  ),
                ],
              ),
            ),
          );
        }

        // 연결 상태가 완료되면 카메라 화면 표시
        if (snapshot.connectionState == ConnectionState.done) {
          return const CameraScreen();
        }

        // 로딩 중 화면 표시
        return Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  '카메라 초기화 중...',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
