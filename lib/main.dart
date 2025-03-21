import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:weclimbRevive/domain/entities/boulder_problem.dart';
import 'package:weclimbRevive/data/datasources/camera_service.dart';
import 'package:weclimbRevive/data/datasources/gallery_service.dart';
import 'package:weclimbRevive/data/datasources/permission_service.dart';
import 'package:weclimbRevive/presentation/viewmodels/camera_view_model.dart';
import 'package:weclimbRevive/presentation/viewmodels/problem_list_view_model.dart';
import 'package:weclimbRevive/presentation/viewmodels/video_player_view_model.dart';
import 'package:weclimbRevive/presentation/pages/camera_screen.dart';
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
final videoPlayerViewModelProvider = ChangeNotifierProvider
    .autoDispose
    .family<VideoPlayerViewModel, String>((ref, videoPath) {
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

class _CameraInitializerState extends State<CameraInitializer> with WidgetsBindingObserver {
  bool _isInitialized = false;
  String? _error;
  int _retryCount = 0;
  final int _maxRetries = 3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 앱이 foreground로 돌아오면 필요시 카메라 초기화 다시 시도
    if (state == AppLifecycleState.resumed && !_isInitialized && _error != null) {
      _error = null;
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    try {
      if (_retryCount >= _maxRetries) {
        setState(() {
          _error = "카메라 초기화에 여러 번 실패했습니다. 앱을 다시 시작해주세요.";
        });
        return;
      }

      // 초기화 전에 잠시 대기 (이전 시도 후 리소스 정리를 위해)
      if (_retryCount > 0) {
        await Future.delayed(Duration(seconds: 2));
      }

      final viewModel = widget.ref.read(cameraViewModelProvider);
      
      // 초기화 작업을 별도의 isolate나 compute로 분리할 수 없어
      // 대신 더 긴 타임아웃으로 실행
      await viewModel.initialize().timeout(Duration(seconds: 30), onTimeout: () {
        throw TimeoutException('카메라 초기화 시간이 너무 오래 걸립니다.');
      });

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _error = null;
        });
      }
    } catch (e) {
      _retryCount++;
      print('카메라 초기화 오류 (시도 $_retryCount/$_maxRetries): $e');
      
      if (mounted) {
        setState(() {
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _error = null;
                  });
                  _initializeCamera();
                },
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: Colors.white),
              const SizedBox(height: 16),
              const Text(
                '카메라 초기화 중...',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 8),
              if (_retryCount > 0)
                Text(
                  '초기화 시도 중... ($_retryCount/$_maxRetries)',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
            ],
          ),
        ),
      );
    }

    return const CameraScreen();
  }
}
