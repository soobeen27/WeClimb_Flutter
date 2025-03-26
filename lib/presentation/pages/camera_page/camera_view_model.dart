// import 'dart:io';
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';
// import 'package:weclimbRevive/domain/entities/attempt.dart';
// import 'package:weclimbRevive/domain/entities/boulder_problem.dart';
// import 'package:weclimbRevive/data/datasources/camera_service.dart';
// import 'package:weclimbRevive/data/datasources/gallery_service.dart';
// import 'package:weclimbRevive/data/datasources/permission_service.dart';
// import 'package:weclimbRevive/core/constants/app_constants.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:weclimbRevive/domain/entities/climbing_gym.dart';

// class CameraViewModel extends ChangeNotifier {
//   final CameraService _cameraService;
//   final GalleryService _galleryService;
//   final PermissionService _permissionService;

//   bool _isRecording = false;
//   bool _hasPermission = false;
//   final List<BoulderProblem> _problems = [];
//   final List<Attempt> _unassignedAttempts = [];
//   String _currentDifficulty = AppConstants.defaultDifficulty;
//   String _currentHoldColor = AppConstants.defaultHoldColor;
//   ClimbingGym? _selectedGym;

//   // 카메라 비율 관련 프로퍼티
//   final String _currentAspectRatio =
//       AppConstants.defaultAspectRatio; // 기본 비율 사용

//   // 새 문제 생성 여부를 결정하는 플래그
//   bool _shouldCreateNewProblem = true;

//   Future<void>? _initializeControllerFuture;

//   // 초기화 상태 추적
//   bool _isInitializing = false;
//   bool _isInitialized = false;
//   bool _isDisposed = false;
  
//   // 카메라 상태 관리를 위한 Completer 추가
//   Completer<void>? _cameraCloseCompleter;
  
//   CameraController? _controller;

//   CameraViewModel({
//     required CameraService cameraService,
//     required GalleryService galleryService,
//     required PermissionService permissionService,
//   }) : _cameraService = cameraService,
//        _galleryService = galleryService,
//        _permissionService = permissionService;

//   // Getters
//   bool get isRecording => _isRecording;
//   bool get hasPermission => _hasPermission;
//   List<BoulderProblem> get problems => _problems;
//   List<Attempt> get unassignedAttempts => _unassignedAttempts;
//   String get currentDifficulty => _currentDifficulty;
//   String get currentHoldColor => _currentHoldColor;
//   bool get shouldCreateNewProblem => _shouldCreateNewProblem;
//   CameraController? get controller => _controller;
//   Future<void>? get initializeControllerFuture =>
//       _initializeControllerFuture;
//   ClimbingGym? get selectedGym => _selectedGym;

//   // 카메라 비율 변경 중인지 여부
//   bool get isChangingAspectRatio =>
//       _cameraService.isChangingAspectRatio;

//   // 카메라 비율 관련 getter
//   String get currentAspectRatio => '16:9'; // 항상 16:9 비율 사용
//   List<String> get availableAspectRatios => []; // 비율 옵션 숨김

//   // 비율에 따른 AspectRatio 값 반환
//   double get aspectRatioValue => 9 / 16; // 항상 9/16 (16:9 세로모드) 반환

//   // 기본값 사용 여부 확인 - 난이도나 홀드 색상 중 하나라도 기본값이면 true
//   bool get isUsingDefaultSettings =>
//       _currentDifficulty == AppConstants.defaultDifficulty ||
//       _currentHoldColor == AppConstants.defaultHoldColor;

//   bool get isInitialized => _isInitialized;

//   // 현재 문제 가져오기
//   BoulderProblem? get currentProblem => 
//     _problems.isNotEmpty && !_shouldCreateNewProblem ? _problems.last : null;

//   // 선택된 암장의 난이도 색상 가져오기
//   String? getCurrentGradeColor() {
//     if (_selectedGym == null) {
//       print('CameraViewModel - 선택된 암장 없음');
//       return null;
//     }
//     final color = _selectedGym!.getGradeColor(_currentDifficulty);
//     print('CameraViewModel - 현재 난이도(${_currentDifficulty})의 색상: $color');
//     return color;
//   }

//   // 암장 선택
//   void selectGym(ClimbingGym gym) {
//     _selectedGym = gym.copyWith(selectedTime: DateTime.now());
//     notifyListeners();
//   }

//   // 초기화
//   Future<void> initialize() async {
//     if (_isInitializing || _isInitialized) {
//       print('카메라 뷰모델이 이미 초기화 중이거나 완료되었습니다.');
//       return _initializeControllerFuture;
//     }

//     _isInitializing = true;
//     notifyListeners();

//     try {
//       print('카메라 뷰모델 초기화 시작');

//       // 1. 권한 요청
//       print('권한 요청 시작...');
//       await _requestPermissions();
//       print('권한 요청 완료: $_hasPermission');

//       if (!_hasPermission) {
//         throw Exception('카메라 또는 저장소 권한이 거부되었습니다.');
//       }

//       // 2. 임시 파일 정리
//       print('임시 파일 정리 시작...');
//       await _galleryService.cleanupTemporaryFiles();
//       print('임시 파일 정리 완료');

//       // 3. 카메라 초기화
//       await _initializeCamera();

//       // 4. 설정 초기화
//       resetSettings();
//       print('설정 초기화 완료');

//       _isInitialized = true;
//       _isInitializing = false;
//       notifyListeners();
//       print('카메라 뷰모델 초기화 완료');
//     } catch (e) {
//       print('카메라 뷰모델 초기화 실패: $e');
//       _isInitialized = false;
//       _isInitializing = false;
//       notifyListeners();
//       rethrow;
//     }
//   }

//   Future<void> _initializeCamera() async {
//     if (_isDisposed) return;

//     try {
//       // 이전 카메라가 있다면 안전하게 정리
//       await _safeDisposeController();

//       final cameras = await _cameraService.getAvailableCameras();
//       if (cameras.isEmpty) {
//         throw CameraException('카메라를 찾을 수 없습니다.', '사용 가능한 카메라가 없습니다.');
//       }

//       // 새로운 컨트롤러 생성 전에 disposed 체크
//       if (_isDisposed) return;

//       _controller = CameraController(
//         cameras.first,
//         ResolutionPreset.high,
//         enableAudio: true,
//         imageFormatGroup: ImageFormatGroup.jpeg,
//       );

//       // 초기화 전에 disposed 체크
//       if (_isDisposed) {
//         await _safeDisposeController();
//         return;
//       }

//       // 초기화 시도 (타임아웃 5초)
//       _initializeControllerFuture = _controller!.initialize().timeout(
//         const Duration(seconds: 5),
//         onTimeout: () {
//           throw TimeoutException('카메라 초기화 시간 초과');
//         },
//       );

//       await _initializeControllerFuture;
      
//       // 초기화 후에도 disposed 체크
//       if (_isDisposed) {
//         await _safeDisposeController();
//         return;
//       }
//     } catch (e) {
//       print('카메라 초기화 실패: $e');
//       await _safeDisposeController();
//       rethrow;
//     }
//   }

//   Future<void> _safeDisposeController() async {
//     final currentController = _controller;
//     if (currentController != null) {
//       _controller = null;
//       _isInitialized = false;
      
//       // 이전 Completer가 있다면 완료 대기
//       if (_cameraCloseCompleter != null) {
//         try {
//           await _cameraCloseCompleter!.future.timeout(
//             const Duration(seconds: 2),
//             onTimeout: () {
//               _cameraCloseCompleter?.complete();
//               _cameraCloseCompleter = null;
//               print('카메라 정리 타임아웃');
//             },
//           );
//         } catch (e) {
//           print('이전 카메라 정리 대기 중 에러: $e');
//         }
//       }
      
//       // 새로운 Completer 생성
//       _cameraCloseCompleter = Completer<void>();
      
//       try {
//         // 비동기 작업을 isolate에서 실행하여 UI 스레드 블로킹 방지
//         await Future(() async {
//           try {
//             await currentController.dispose();
//           } finally {
//             _cameraCloseCompleter?.complete();
//             _cameraCloseCompleter = null;
//           }
//         });
//       } catch (e) {
//         print('카메라 컨트롤러 정리 중 에러 발생: $e');
//         _cameraCloseCompleter?.complete();
//         _cameraCloseCompleter = null;
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _isDisposed = true;
//     _safeDisposeController();
//     super.dispose();
//   }

//   // 카메라 미리보기 일시정지
//   Future<void> pauseCamera() async {
//     await _cameraService.pausePreview();
//   }

//   // 카메라 미리보기 재개
//   Future<void> resumeCamera() async {
//     await _cameraService.resumePreview();
//   }

//   // 권한 요청
//   Future<void> _requestPermissions() async {
//     try {
//       print("권한 요청 시작");
//       final permissionStatus =
//           await _permissionService.requestPermissions();
//       print("권한 상태: $permissionStatus");

//       if (!permissionStatus) {
//         throw Exception("카메라 또는 마이크 권한이 거부되었습니다");
//       }

//       _hasPermission = true;
//       notifyListeners();
//     } catch (e) {
//       print("권한 요청 오류: $e");
//       rethrow;
//     }
//   }

//   // 녹화 시작
//   Future<void> startRecording() async {
//     if (!_isInitialized || _controller == null) {
//       throw StateError('카메라가 초기화되지 않아 녹화를 시작할 수 없습니다.');
//     }

//     if (_isRecording) return;

//     try {
//       await _controller!.startVideoRecording();
//       _isRecording = true;
//       notifyListeners();
//     } catch (e) {
//       print('녹화 시작 실패: $e');
//       rethrow;
//     }
//   }

//   // 녹화 중지
//   Future<void> stopRecording() async {
//     if (!_isRecording) return;

//     try {
//       final xFile = await _controller!.stopVideoRecording();
      
//       // 갤러리에 저장
//       final savedVideoPath = await _galleryService.saveVideoToGallery(xFile.path);
//       if (savedVideoPath == null) {
//         throw Exception('갤러리 저장 실패');
//       }
      
//       // 썸네일 생성 및 유효성 검사
//       String thumbnailPath = '';
//       try {
//         final generatedThumbnail = await _galleryService.generateThumbnail(savedVideoPath);
//         if (generatedThumbnail != null && File(generatedThumbnail).existsSync()) {
//           // 썸네일을 영구적인 위치로 이동
//           final appDir = await getApplicationDocumentsDirectory();
//           final permanentDir = Directory('${appDir.path}/thumbnails');
//           if (!await permanentDir.exists()) {
//             await permanentDir.create(recursive: true);
//           }
          
//           final filename = generatedThumbnail.split('/').last;
//           final permanentPath = '${permanentDir.path}/$filename';
//           await File(generatedThumbnail).copy(permanentPath);
//           thumbnailPath = permanentPath;
          
//           print('썸네일을 영구 저장소로 이동: $thumbnailPath');
//         } else {
//           print('썸네일 생성 실패: 유효하지 않은 경로');
//         }
//       } catch (e) {
//         print('썸네일 생성 중 에러 발생: $e');
//       }

//       // Attempt 생성
//       final attempt = Attempt(
//         id: DateTime.now().millisecondsSinceEpoch.toString(),
//         videoPath: savedVideoPath,
//         thumbnailPath: thumbnailPath,
//         createdAt: DateTime.now(),
//       );

//       _isRecording = false;

//       // 기존 문제가 있고 새 문제를 생성할 필요가 없는 경우
//       if (!_shouldCreateNewProblem && _problems.isNotEmpty) {
//         // 가장 최근 문제에 시도 추가
//         final problem = _problems.first;
//         final updatedProblem = problem.copyWith(
//           attempts: [...problem.attempts, attempt],
//         );
//         _problems[0] = updatedProblem;
//       } else {
//         // 새 문제 생성
//         final problem = BoulderProblem(
//           id: DateTime.now().millisecondsSinceEpoch.toString(),
//           name: '${_problems.length + 1}번 문제',
//           difficulty: _currentDifficulty,
//           holdColor: _currentHoldColor,
//           attempts: [attempt],
//           isCompleted: false,
//         );

//         // 문제 목록에 추가
//         _problems.insert(0, problem);

//         // 새 문제 생성 후 플래그 비활성화 (다음 촬영은 이 문제에 시도 추가)
//         _shouldCreateNewProblem = false;
//       }

//       // 임시 파일만 정리 (썸네일 디렉토리는 제외)
//       final tempDir = await getTemporaryDirectory();
//       final tempFiles = await tempDir.list().where((entity) {
//         return entity.path.endsWith('.mp4');
//       }).toList();
      
//       for (final file in tempFiles) {
//         if (await file.exists()) {
//           await file.delete();
//           print('임시 비디오 파일 삭제: ${file.path}');
//         }
//       }

//       notifyListeners();
//     } catch (e) {
//       print('녹화 중지 실패: $e');
//       _isRecording = false;
//       notifyListeners();
//       rethrow;
//     }
//   }

//   // 난이도 설정
//   void setDifficulty(String difficulty) {
//     print('CameraViewModel - 난이도 설정: $difficulty');
//     _currentDifficulty = difficulty;
//     notifyListeners();
//   }

//   // 홀드 색상 설정
//   void setHoldColor(String holdColor) {
//     print('CameraViewModel - 홀드 색상 설정: $holdColor');
//     _currentHoldColor = holdColor;
//     notifyListeners();
//   }

//   // 설정 초기화
//   void resetSettings() {
//     _currentDifficulty = AppConstants.defaultDifficulty;
//     _currentHoldColor = AppConstants.defaultHoldColor;
//     // 비율은 항상 16:9로 고정
//     notifyListeners();
//   }

//   // 문제에 시도 추가
//   void addAttemptToExistingProblem(String problemId) {
//     if (_unassignedAttempts.isEmpty) return;

//     final problemIndex = _problems.indexWhere(
//       (p) => p.id == problemId,
//     );
//     if (problemIndex == -1) return;

//     final problem = _problems[problemIndex];
//     final updatedProblem = problem.copyWith(
//       attempts: [...problem.attempts, _unassignedAttempts.first],
//     );

//     _problems[problemIndex] = updatedProblem;
//     _unassignedAttempts.removeAt(0);
//     notifyListeners();
//   }

//   // 새 문제 생성
//   void createNewProblem(String name, {bool isCompleted = false}) {
//     if (_unassignedAttempts.isEmpty) return;

//     final problem = BoulderProblem(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       name: name,
//       difficulty: _currentDifficulty,
//       holdColor: _currentHoldColor,
//       attempts: [_unassignedAttempts.first],
//       isCompleted: isCompleted,
//     );

//     _problems.insert(0, problem);
//     _unassignedAttempts.removeAt(0);

//     // 문제 생성 후 설정 초기화
//     resetSettings();

//     // 메모리 최적화 - 임시 파일 정리
//     _galleryService.cleanupTemporaryFiles();

//     notifyListeners();
//   }

//   // 완등 처리
//   Future<bool> markAsCompleted({int? satisfaction}) async {
//     if (_problems.isEmpty) {
//       return false;
//     }

//     try {
//       // 가장 최근 문제 가져오기
//       final problemIndex = 0; // 가장 최근에 추가된 문제
//       final problem = _problems[problemIndex];

//       // 이미 완등된 문제인지 확인
//       if (problem.isCompleted) {
//         return false;
//       }

//       // 만족도가 null이거나 0보다 작은 경우 처리
//       if (satisfaction == null || satisfaction < 0) {
//         return false;
//       }

//       // 완등 상태로 업데이트
//       final updatedProblem = problem.copyWith(
//         isCompleted: true,
//         satisfaction: satisfaction,
//       );
//       _problems[problemIndex] = updatedProblem;

//       // 다음 촬영을 위해 새 문제 생성 플래그 활성화
//       _shouldCreateNewProblem = true;

//       // 설정 초기화
//       resetSettings();

//       notifyListeners();
//       return true;
//     } catch (e) {
//       return false;
//     }
//   }

//   // NEW 버튼 처리 - 다음 촬영부터 새 문제로 생성
//   void createProblemWithAllAttempts() {
//     if (_problems.isEmpty) return;

//     // 다음 촬영을 위해 새 문제 생성 플래그 활성화
//     _shouldCreateNewProblem = true;

//     // 설정 초기화
//     resetSettings();

//     notifyListeners();
//   }

//   // 문제 목록 비우기
//   void clearAllProblems() {
//     _problems.clear();
//     notifyListeners();
//   }

//   // 미할당 시도 목록 비우기
//   void clearUnassignedAttempts() {
//     _unassignedAttempts.clear();
//     notifyListeners();
//   }

//   // 새 문제 생성 플래그 설정
//   void setCreateNewProblemFlag(bool value) {
//     _shouldCreateNewProblem = value;
//     notifyListeners();
//   }

//   // 메모리 최적화를 위한 캐시 정리
//   Future<void> optimizeMemory() async {
//     await _galleryService.cleanupTemporaryFiles();
//   }

//   // 패스 처리
//   Future<bool> markAsPassed() async {
//     if (_problems.isEmpty) {
//       print('패스 처리 실패: 문제 목록이 비어있습니다.');
//       return false;
//     }

//     try {
//       // 가장 최근 문제 가져오기
//       final problemIndex = 0; // 가장 최근에 추가된 문제
//       final problem = _problems[problemIndex];

//       // 이미 완등된 문제인지 확인
//       if (problem.isCompleted) {
//         print('이미 완등된 문제입니다.');
//         return false;
//       }

//       // 패스 상태로 업데이트 (만족도를 null로 설정)
//       final updatedProblem = problem.copyWith(
//         isCompleted: true,
//         satisfaction: null,  // 패스한 문제는 만족도를 null로 설정
//       );
//       _problems[problemIndex] = updatedProblem;

//       // 다음 촬영을 위해 새 문제 생성 플래그 활성화
//       _shouldCreateNewProblem = true;

//       // 설정 초기화
//       resetSettings();

//       print('문제 패스 처리 완료: ${problem.name}');
//       notifyListeners();
//       return true;
//     } catch (e) {
//       print('패스 처리 실패: $e');
//       return false;
//     }
//   }

//   // 만족도 업데이트
//   Future<bool> updateSatisfaction(int satisfaction) async {
//     if (_problems.isEmpty) {
//       return false;
//     }

//     try {
//       // 가장 최근 문제 가져오기
//       final problemIndex = 0; // 가장 최근에 추가된 문제
//       final problem = _problems[problemIndex];

//       // 만족도가 0보다 작은 경우 처리
//       if (satisfaction < 0) {
//         return false;
//       }

//       // 만족도 업데이트
//       final updatedProblem = problem.copyWith(
//         satisfaction: satisfaction,
//       );
//       _problems[problemIndex] = updatedProblem;

//       notifyListeners();
//       return true;
//     } catch (e) {
//       return false;
//     }
//   }
// }
