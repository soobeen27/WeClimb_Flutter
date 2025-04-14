import 'dart:ffi';
import 'dart:io' show Platform;
import 'package:ffi/ffi.dart';
import 'dart:convert' show utf8;

// --- FFmpeg 실행 관련 (수정) ---
typedef FFmpegExecuteNative = Int32 Function(
    Pointer<Utf8> inputFile,
    Pointer<Utf8> outputFile,
    Pointer<Utf8> filterDesc, // 필터 문자열 (NULL 가능)
    Pointer<Utf8> videoCodec, // 비디오 코덱 이름
    Pointer<Utf8> audioCodec, // 오디오 코덱 이름
    // TODO: 비트레이트 등 다른 옵션 추가 (int, double 등)
);
typedef FFmpegExecuteDart = int Function(
    Pointer<Utf8> inputFile,
    Pointer<Utf8> outputFile,
    Pointer<Utf8> filterDesc,
    Pointer<Utf8> videoCodec,
    Pointer<Utf8> audioCodec,
);

// --- FFprobe 실행 관련 ---
typedef FFprobeExecuteNative = Int32 Function(Pointer<Utf8> command, Pointer<Pointer<Utf8>> output);
typedef FFprobeExecuteDart = int Function(Pointer<Utf8> command, Pointer<Pointer<Utf8>> output);

// --- FFprobe 메모리 해제 관련 ---
typedef FreeProbeOutputNative = Void Function(Pointer<Utf8> output); // C 함수 시그니처: void free_probe_output(char* output)
typedef FreeProbeOutputDart = void Function(Pointer<Utf8> output);  // Dart 함수 시그니처

// --- FFmpeg 명령어 문자열 실행 관련 (추가) ---
typedef FFmpegExecuteCommandStringNative = Int32 Function(Pointer<Utf8> command);
typedef FFmpegExecuteCommandStringDart = int Function(Pointer<Utf8> command);

class FFmpegBindings {
  late final DynamicLibrary _lib;
  late final FFmpegExecuteDart execute; // 타입 변경됨
  late final FFprobeExecuteDart probeExecute;
  late final FreeProbeOutputDart freeProbeOutput; // 해제 함수 포인터 추가
  late final FFmpegExecuteCommandStringDart executeCommandString; // 추가

  FFmpegBindings() {
    _lib = _loadLibrary();
    execute = _lib.lookupFunction<FFmpegExecuteNative, FFmpegExecuteDart>('ffmpeg_execute'); // 시그니처 변경됨
    probeExecute = _lib.lookupFunction<FFprobeExecuteNative, FFprobeExecuteDart>('ffprobe_execute');
    freeProbeOutput = _lib.lookupFunction<FreeProbeOutputNative, FreeProbeOutputDart>('free_probe_output'); // 함수 찾기
    // 명령어 문자열 실행 함수 찾기 (네이티브에 'ffmpeg_execute_command_string' 함수 필요)
    executeCommandString = _lib.lookupFunction<FFmpegExecuteCommandStringNative, FFmpegExecuteCommandStringDart>('ffmpeg_execute_command_string'); // 추가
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

  // FFmpeg 명령어 실행 래퍼 (수정)
  int executeCommand({
    required String inputFile,
    required String outputFile,
    String? filterDesc,
    required String videoCodec,
    required String audioCodec,
    // TODO: 추가 파라미터 전달
  }) {
    final inputFilePtr = inputFile.toNativeUtf8();
    final outputFilePtr = outputFile.toNativeUtf8();
    // filterDesc가 null이면 nullptr 전달, 아니면 변환
    final filterDescPtr = filterDesc?.toNativeUtf8() ?? nullptr.cast<Utf8>(); 
    final videoCodecPtr = videoCodec.toNativeUtf8();
    final audioCodecPtr = audioCodec.toNativeUtf8();

    try {
      final result = execute(
          inputFilePtr, outputFilePtr, filterDescPtr, videoCodecPtr, audioCodecPtr);
      return result;
    } finally {
      // 할당된 모든 포인터 해제
      malloc.free(inputFilePtr);
      malloc.free(outputFilePtr);
      // filterDescPtr은 NULL일 수 있으므로 체크 후 해제
      if (filterDescPtr.address != nullptr.address) malloc.free(filterDescPtr); 
      malloc.free(videoCodecPtr);
      malloc.free(audioCodecPtr);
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
        resultString = resultCharPtr.toDartString(); // 원래 방식으로 되돌림
      } else {
        print('FFprobe execution failed or returned null output. Code: $resultCode');
      }
    } finally {
      malloc.free(cmdPointer);
      malloc.free(outputPointer);
      if (resultCharPtr != null) {
        freeProbeOutput(resultCharPtr);
      }
    }
    return resultString;
  }

  // FFmpeg 명령어 문자열 실행 래퍼 (추가)
  int executeCommandStringWrapper(String command) {
    final commandPtr = command.toNativeUtf8();
    try {
      print("Executing FFmpeg command string: $command");
      final result = executeCommandString(commandPtr);
      return result;
    } finally {
      malloc.free(commandPtr);
    }
  }
} 