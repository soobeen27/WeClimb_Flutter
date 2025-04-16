# 코드 참조 및 구현 예시

## 카메라 관련 구현

### CameraDataSource 인터페이스
```dart
// data/data_source/camera/camera_datasource.dart
abstract class CameraDataSource {
  /// 카메라 초기화
  Future<void> initialize();
  
  /// 현재 카메라 컨트롤러 반환
  CameraController get controller;
  
  /// 비율 변경 중인지 확인
  bool get isChangingAspectRatio;
  
  /// 자원 해제
  void dispose();
  
  /// 카메라 비율 설정
  Future<void> setAspectRatio(double aspectRatio);
  
  /// 카메라 미리보기 일시정지
  Future<void> pausePreview();
  
  /// 카메라 미리보기 재개
  Future<void> resumePreview();
  
  /// 임시 파일 경로 생성
  Future<String> getFilePath(String extension);
  
  /// 비디오 썸네일 생성
  Future<String?> generateThumbnail(String videoPath);
  
  /// 녹화 시작
  Future<void> startRecording();
  
  /// 녹화 중지
  Future<RecordingResult> stopRecording();
  
  /// 사용 가능한 카메라 목록 반환
  Future<List<CameraDescription>> getAvailableCameras();
  
  /// 포커스 지점 설정
  Future<void> setFocusPoint(Offset point);
  
  /// 오토포커스 모드 설정
  Future<void> setFocusMode(FocusMode mode);
}
```

### 구현 참조
카메라 초기화 (main.dart에서 사용):
```dart
// main.dart 일부
void main() async {
  // ...
  cameras = await container.read(cameraInitializerUsecaseProvider).initializeCameras();
  // ...
}
```

## 비디오 처리 관련 구현

### VideoProcessor 인터페이스
```dart
// ffmpeg_integration/video_processor.dart
abstract class VideoProcessor {
  /// 주어진 경로의 비디오를 지정된 화면 비율로 크롭합니다.
  Future<VideoProcessingResult> cropVideoToAspectRatio({
    required String videoPath,
    required String aspectRatio,
    required Alignment alignment,
    required String outputDir,
    // 필요시 추가 옵션 (품질, 코덱 등)
    int? quality,
    String? videoCodec,
    String? audioCodec,
    int? bitrate,
  });

  /// 지정된 시간에 비디오 썸네일을 생성합니다.
  Future<String?> generateThumbnail({
    required String videoPath,
    required String outputDir,
    required int timeMs,
    // 크롭 정보 추가
    required double cropX,
    required double cropY,
    required double cropWidth,
    required double cropHeight,
    required String originalAspectRatio,
  });
}
```

### 리포지토리 구현 참조
```dart
// data/repository_impl/video/video_processor_repository_impl.dart
class VideoProcessorRepositoryImpl implements VideoProcessorRepository {
  final VideoProcessor _processor;

  VideoProcessorRepositoryImpl(this._processor);

  @override
  Future<String> cropVideoToAspectRatio(String videoPath, dynamic aspectRatio, Alignment alignment) async {
    // aspectRatio 타입을 String으로 변환
    String ratioString;
    if (aspectRatio is double) {
      if (aspectRatio == 1.0) {
        ratioString = '1:1';
      } else if (aspectRatio == (4.0/5.0)) {
        ratioString = '4:5';
      } else {
        ratioString = '16:9'; // 기본값 또는 다른 처리
      }
    } else if (aspectRatio is String) {
      ratioString = aspectRatio;
    } else {
      ratioString = '16:9'; // 기본값 또는 에러 처리
    }

    // 임시 디렉토리 경로 가져오기
    final Directory tempDir = await getTemporaryDirectory();
    final String outputDir = tempDir.path;

    // VideoProcessor의 메서드 호출
    final VideoProcessingResult result = await _processor.cropVideoToAspectRatio(
      videoPath: videoPath,
      aspectRatio: ratioString,
      alignment: alignment,
      outputDir: outputDir,
    );

    // 결과 처리 (생략)
  }
}
```

## UI 구현 참조

### 홈 화면 구조 (참조용)
```dart
// presentation/pages/home_page/home_page.dart (예시 코드)
class HomePage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text('홈')),
      body: Column(
        children: [
          // 최근 비디오 목록
          Expanded(
            child: Consumer(
              builder: (context, ref, child) {
                final videosAsyncValue = ref.watch(recentVideosProvider);
                return videosAsyncValue.when(
                  data: (videos) => _buildVideoList(videos),
                  loading: () => Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(child: Text('오류 발생: $error')),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToCameraScreen(context),
        child: Icon(Icons.camera_alt),
      ),
    );
  }

  // 구현 메소드...
}
```

## 유틸리티 함수 참조

### 포맷 유틸리티
```dart
// utils/format_utils.dart
class FormatUtils {
  /// 촬영 시간을 mm:ss 형식으로 변환
  static String formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  /// 문제 정보를 문자열로 반환
  static String getProblemInfo(BoulderProblem problem) {
    String diffText = problem.grade;
    String holdText = problem.hold;

    if (problem.grade != AppConstants.defaultDifficulty) {
      diffText = '난이도 ${problem.grade}';
    } else {
      diffText = '기본 난이도';
    }

    if (problem.hold != AppConstants.defaultHoldColor) {
      holdText = '홀드 ${problem.hold}';
    } else {
      holdText = '기본 홀드';
    }

    return '$diffText / $holdText';
  }
}
```

## 네이티브 통합 코드 참조

### Android FFmpeg 통합
```cmake
# android/app/CMakeLists.txt
cmake_minimum_required(VERSION 3.10)
project(ffmpeg_bridge_project)

# 네이티브 브릿지 라이브러리 추가
add_library(ffmpeg_bridge
           SHARED
           src/main/jni/ffmpeg_bridge.c)

# 프로젝트 내부에 복사한 FFmpeg 헤더 파일 경로 지정
target_include_directories(ffmpeg_bridge PRIVATE
                         ${CMAKE_SOURCE_DIR}/src/main/cpp/include)

# log 라이브러리 링크 (Android Logcat 사용)
find_library(log-lib log)

# .so 파일의 전체 경로를 직접 지정
set(JNI_LIBS_DIR ${CMAKE_SOURCE_DIR}/src/main/jniLibs/${ANDROID_ABI})

# 라이브러리 링크
target_link_libraries(ffmpeg_bridge
                     ${log-lib}
                     ${JNI_LIBS_DIR}/libavformat.so
                     ${JNI_LIBS_DIR}/libavcodec.so
                     ${JNI_LIBS_DIR}/libavutil.so
                     ${JNI_LIBS_DIR}/libavfilter.so)
```

### Android 권한 설정
```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- 카메라 관련 권한 -->
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.RECORD_AUDIO" />
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
    <uses-permission android:name="android.permission.READ_MEDIA_VIDEO" />
    <uses-permission android:name="android.permission.READ_MEDIA_AUDIO" />
    <uses-feature android:name="android.hardware.camera" />
    <uses-feature android:name="android.hardware.camera.autofocus" />
    <!-- 나머지 매니페스트 내용 -->
</manifest>
```

## 앱 상수 참조

```dart
// core/constants/app_constants.dart (일부)
class AppConstants {
  // 앱 전반 상수
  static const int snackBarDurationSeconds = 3;

  // 기본값
  static const String defaultDifficulty = "B1";
  static const String defaultHoldColor = "red";

  // 기타 상수...
}
``` 