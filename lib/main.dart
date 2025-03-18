import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:weclimbRevive/firebase_options.dart';
import 'package:weclimbRevive/models/boulder_problem.dart';
import 'package:weclimbRevive/services/camera_service.dart';
import 'package:weclimbRevive/services/gallery_service.dart';
import 'package:weclimbRevive/services/permission_service.dart';
import 'package:weclimbRevive/services/firebase_service.dart';
import 'package:weclimbRevive/viewmodels/camera_view_model.dart';
import 'package:weclimbRevive/viewmodels/problem_list_view_model.dart';
import 'package:weclimbRevive/viewmodels/video_player_view_model.dart';
import 'package:weclimbRevive/views/camera_screen.dart';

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
final firebaseServiceProvider = Provider<FirebaseService>(
  (ref) => FirebaseService(),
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

void main() async {
  // Flutter 엔진 초기화 및 오류 처리
  try {
    WidgetsFlutterBinding.ensureInitialized();
    print('Flutter 엔진 초기화 완료');

    // Firebase 초기화
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase 초기화 완료');

    // 카메라 초기화 - 에러 핸들링 추가
    final cameras = await availableCameras().timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        print('카메라 감지 시간 초과');
        throw TimeoutException('카메라를 감지하는 데 시간이 너무 오래 걸립니다');
      },
    );
    print('감지된 카메라: ${cameras.length}개');

    // Riverpod 스코프로 앱 실행
    runApp(ProviderScope(child: MyApp(cameras: cameras)));
    print('앱 시작됨');
  } catch (e) {
    // 앱 시작 실패 시 오류 화면 표시
    print('앱 초기화 오류: $e');
    runApp(
      MaterialApp(
        home: Scaffold(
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
                  '앱 초기화 오류',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  '$e',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
