import 'dart:ffi';
import 'dart:io' show Platform;
import 'package:ffi/ffi.dart';

// --- FFmpeg 실행 관련 ---
typedef FFmpegExecuteNative = Int32 Function(Pointer<Utf8> command);
typedef FFmpegExecuteDart = int Function(Pointer<Utf8> command);

// --- FFprobe 실행 관련 ---
typedef FFprobeExecuteNative = Int32 Function(Pointer<Utf8> command, Pointer<Pointer<Utf8>> output);
typedef FFprobeExecuteDart = int Function(Pointer<Utf8> command, Pointer<Pointer<Utf8>> output);

// --- FFprobe 메모리 해제 관련 ---
typedef FreeProbeOutputNative = Void Function(Pointer<Utf8> output); // C 함수 시그니처: void free_probe_output(char* output)
typedef FreeProbeOutputDart = void Function(Pointer<Utf8> output);  // Dart 함수 시그니처

class FFmpegBindings {
  late final DynamicLibrary _lib;
  late final FFmpegExecuteDart execute;
  late final FFprobeExecuteDart probeExecute;
  late final FreeProbeOutputDart freeProbeOutput; // 해제 함수 포인터 추가

  FFmpegBindings() {
    _lib = _loadLibrary();
    execute = _lib.lookupFunction<FFmpegExecuteNative, FFmpegExecuteDart>('ffmpeg_execute');
    probeExecute = _lib.lookupFunction<FFprobeExecuteNative, FFprobeExecuteDart>('ffprobe_execute');
    freeProbeOutput = _lib.lookupFunction<FreeProbeOutputNative, FreeProbeOutputDart>('free_probe_output'); // 함수 찾기
    // TODO: 네이티브 코드에 함수들 구현 필요
  }

  DynamicLibrary _loadLibrary() {
    if (Platform.isAndroid) {
      try {
        // 네이티브 빌드 설정에서 정의한 라이브러리 이름을 사용
        return DynamicLibrary.open('libffmpeg_bridge.so'); 
      } catch (e) {
        print('Error loading Android native library (libffmpeg_bridge.so): $e');
        rethrow;
      }
    } else if (Platform.isIOS || Platform.isMacOS) {
      try {
        // iOS에서는 일반적으로 DynamicLibrary.process()를 사용하면 앱에 링크된 모든 심볼을 찾을 수 있습니다.
        return DynamicLibrary.process(); 
      } catch (e) {
        print('Error loading iOS native library/framework: $e');
        rethrow;
      }
    } else {
      throw UnsupportedError('Unsupported platform for FFmpeg integration.');
    }
  }

  // FFmpeg 명령어 실행 래퍼
  int executeCommand(String command) {
    final cmdPointer = command.toNativeUtf8();
    try {
      final result = execute(cmdPointer);
      return result;
    } finally {
      malloc.free(cmdPointer);
    }
  }

  // FFprobe 명령어 실행 래퍼
  String? runProbe(String command) {
    final cmdPointer = command.toNativeUtf8();
    final Pointer<Pointer<Utf8>> outputPointer = malloc<Pointer<Utf8>>();
    Pointer<Utf8>? resultCharPtr;
    String? resultString;

    try {
      final resultCode = probeExecute(cmdPointer, outputPointer);
      
      if (resultCode == 0 && outputPointer.value != nullptr) {
        resultCharPtr = outputPointer.value;
        resultString = resultCharPtr.toDartString();
      } else {
        print('FFprobe execution failed or returned null output. Code: $resultCode');
      }
    } finally {
      malloc.free(cmdPointer);
      malloc.free(outputPointer);
      // --- 중요: 네이티브에서 할당한 메모리 해제 ---
      if (resultCharPtr != null) {
        freeProbeOutput(resultCharPtr); // FFI를 통해 네이티브 해제 함수 호출
      }
      // ------------------------------------------
    }
    return resultString;
  }
} 