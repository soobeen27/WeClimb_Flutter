#include <jni.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>

// Android Logcat 출력을 위한 헤더
#include <android/log.h>
#define LOG_TAG "FFmpegBridge"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)

// 실제 FFmpeg 헤더 include (프로젝트 설정에 따라 경로 다를 수 있음)
// #include "libavformat/avformat.h"
// #include "libavcodec/avcodec.h"
// ... 등등

#ifdef __cplusplus
extern "C" {
#endif

// Dart의 FFI 바인딩과 일치하는 함수 시그니처

/**
 * FFmpeg 명령어를 실행합니다.
 * command: 실행할 FFmpeg 명령어 문자열
 * 반환값: 성공 시 0, 실패 시 non-zero
 */
int ffmpeg_execute(const char* command) {
    LOGI("Native ffmpeg_execute called with command: %s", command);
    
    // --- TODO: 실제 FFmpeg 명령어 실행 로직 구현 --- 
    // 1. FFmpeg 라이브러리 API 사용: FFmpeg 문서를 참고하여 C API로 명령어 파싱 및 실행
    // 2. CLI 실행 방식 (비권장): fork/exec 계열 함수로 별도 프로세스로 ffmpeg CLI 실행
    //    (이 방식은 앱 패키지에 ffmpeg 실행 파일이 포함되어야 하고, 복잡함)
    // FFmpegKit의 네이티브 소스 코드를 참고하면 API 사용 방식 구현에 도움이 됩니다.
    
    // 임시 반환값 (성공)
    int result = 0; 
    LOGI("ffmpeg_execute returning: %d", result);
    return result;
}

/**
 * FFprobe 명령어를 실행하고 결과를 반환합니다.
 * command: 실행할 FFprobe 명령어 문자열
 * output: 결과를 저장할 문자열 포인터의 주소 (char**). 성공 시 여기에 malloc으로 할당된 메모리 주소 저장.
 * 반환값: 성공 시 0, 실패 시 non-zero.
 */
int ffprobe_execute(const char* command, char** output) {
    LOGI("Native ffprobe_execute called with command: %s", command);
    
    // --- TODO: 실제 FFprobe 명령어 실행 및 결과(JSON) 캡처 로직 구현 --- 
    // 예: FFmpeg 라이브러리 API 사용 또는 ffprobe CLI 실행 후 표준 출력 캡처
    
    // --- 임시 구현 예시 (성공 가정 및 더미 JSON 반환) ---
    // "codec_type":"video" 필드 추가
    const char* json_output_example = "{\"streams\":[{\"codec_type\":\"video\", \"width\":1920, \"height\":1080, \"codec_name\":\"h264\", \"tags\":{\"rotate\":\"90\"}}]}"; 
    *output = (char*)malloc(strlen(json_output_example) + 1);
    if (*output == NULL) {
        LOGE("ffprobe_execute: Failed to allocate memory for output");
        return -1; // 메모리 할당 실패
    }
    strcpy(*output, json_output_example);
    LOGI("ffprobe_execute: Successfully generated dummy output at %p", *output);
    // ---------------------------------------------------
    
    return 0; // 성공
}

/**
 * ffprobe_execute에서 할당된 메모리를 해제합니다.
 * output: 해제할 메모리 포인터
 */
void free_probe_output(char* output) {
    LOGI("Native free_probe_output called for pointer: %p", output);
    if (output != NULL) {
        free(output);
        LOGI("Memory freed successfully.");
    } else {
        LOGI("Pointer was null, nothing to free.");
    }
}

#ifdef __cplusplus
} // extern "C"
#endif 