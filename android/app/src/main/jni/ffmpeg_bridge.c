#include <string.h>
#include <stdio.h>
#include <stdlib.h>

#ifdef __ANDROID__
#include <jni.h>
#include <android/log.h>
#define LOG_TAG "FFmpegBridge"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)
#else // iOS or other platforms
#define LOGI(...) printf("INFO: FFmpegBridge: " __VA_ARGS__); printf("\n")
#define LOGE(...) printf("ERROR: FFmpegBridge: " __VA_ARGS__); printf("\n")
#endif

// --- FFmpeg Core Headers ---
// 이 헤더 파일들의 실제 경로는 네이티브 빌드 설정(CMake/Xcode)에서 
// include 경로를 제대로 지정해주어야 찾을 수 있습니다.
#include "libavformat/avformat.h"
#include "libavcodec/avcodec.h"
#include "libavutil/avutil.h"
#include "libavutil/dict.h"
#include "libavutil/log.h"
#include "libavutil/error.h" // av_strerror 사용 위해 추가
// ---------------------------

#ifdef __cplusplus
extern "C" {
#endif

// --- Global Initialization (Optional but Recommended) ---
// FFmpeg 사용 전 초기화 (앱 시작 시 한 번 호출 고려)
// void initialize_ffmpeg() {
//     avformat_network_init(); // 네트워크 기능 사용하는 경우
//     av_log_set_level(AV_LOG_INFO); // 로그 레벨 설정
//     LOGI("FFmpeg Initialized (Network and Logging)");
// }

// --- FFI Function Implementations ---

/**
 * FFmpeg 명령어를 실행합니다.
 * command: 실행할 FFmpeg 명령어 문자열
 * 반환값: 성공 시 0, 실패 시 non-zero
 */
int ffmpeg_execute(const char* command) {
    LOGI("Native ffmpeg_execute called with command: %s", command);
    
    // --- TODO: 실제 FFmpeg 명령어 실행 로직 구현 --- 
    // 1. 명령어 파싱: command 문자열을 분석하여 FFmpeg 옵션/인자들로 분리.
    //    (FFmpegKit 소스 또는 ffmpeg.c 소스의 opt_* 함수들 참고)
    // 2. 입출력 설정: avformat_open_input, avformat_find_stream_info 등으로 입력 설정.
    //              avformat_alloc_output_context2 등으로 출력 설정.
    // 3. 스트림 처리 루프: av_read_frame으로 패킷 읽기 -> 디코딩 -> 필터링(필요시) -> 인코딩 -> av_write_frame으로 쓰기.
    // 4. 리소스 해제: avformat_close_input, avformat_free_context 등.
    // 5. 결과 반환: 성공 시 0, 실패 시 오류 코드 반환.
    
    int result = -1; // 임시: 아직 구현 안 됨 (오류 코드)
    LOGE("ffmpeg_execute not yet implemented!");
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
    
    AVFormatContext *fmt_ctx = NULL;
    AVDictionaryEntry *tag = NULL;
    char* json_output_str = NULL;
    int ret = -1;
    const char* input_filename = NULL; 

    // --- 수정된 부분: 명령어 끝에서 파일 경로 추출 (간단한 방식) ---
    const char *last_quote = strrchr(command, '"');
    if (last_quote != NULL && last_quote != command) {
        const char *first_quote = last_quote - 1;
        while (first_quote != command && *first_quote != '"') {
            first_quote--;
        }
        if (*first_quote == '"') {
            size_t path_len = last_quote - first_quote - 1;
            if (path_len > 0) {
                // PATH_MAX 대신 충분히 큰 버퍼 사용
                char path_buffer[1024]; 
                if (path_len < sizeof(path_buffer)) {
                   strncpy(path_buffer, first_quote + 1, path_len);
                   path_buffer[path_len] = '\0'; 
                   input_filename = path_buffer;
                   LOGI("Extracted input filename: %s", input_filename);
                } else {
                    LOGE("Extracted path too long.");
                }
            }
        }
    }

    if (input_filename == NULL) {
         LOGE("Could not extract input filename from command: %s", command);
         *output = NULL;
         return -1; 
    }
    // ---------------------------------------------------------

    LOGI("Attempting to open input: %s", input_filename);
    // 1. 입력 열기
    if ((ret = avformat_open_input(&fmt_ctx, input_filename, NULL, NULL)) < 0) {
        char errbuf[AV_ERROR_MAX_STRING_SIZE];
        av_strerror(ret, errbuf, sizeof(errbuf));
        LOGE("Could not open input file %s: %s", input_filename, errbuf);
        *output = NULL;
        return ret;
    }

    // 2. 스트림 정보 읽기
    if ((ret = avformat_find_stream_info(fmt_ctx, NULL)) < 0) {
        LOGE("Could not find stream information");
        avformat_close_input(&fmt_ctx);
        *output = NULL;
        return ret;
    }

    // 3. 정보 추출 및 JSON 문자열 생성 (간단한 예시)
    LOGI("Extracting basic stream information...");
    char temp_buffer[10240]; 
    sprintf(temp_buffer, "{\"streams\":[");
    int first_stream = 1;

    for (unsigned int i = 0; i < fmt_ctx->nb_streams; i++) {
        AVStream *st = fmt_ctx->streams[i];
        AVCodecParameters *par = st->codecpar;

        if (par->codec_type == AVMEDIA_TYPE_VIDEO) {
            if (!first_stream) strcat(temp_buffer, ",");
            first_stream = 0;

            sprintf(temp_buffer + strlen(temp_buffer),
                    "{\"codec_type\":\"video\", \"width\":%d, \"height\":%d",
                    par->width, par->height);

            const AVCodecDescriptor *desc = avcodec_descriptor_get(par->codec_id);
            if (desc && desc->name) {
                sprintf(temp_buffer + strlen(temp_buffer), ", \"codec_name\":\"%s\"", desc->name);
            }

            tag = av_dict_get(st->metadata, "rotate", NULL, 0);
            if (tag) {
                 sprintf(temp_buffer + strlen(temp_buffer), ", \"tags\":{\"rotate\":\"%s\"}", tag->value);
            }
            
            if (par->bit_rate > 0) {
                 sprintf(temp_buffer + strlen(temp_buffer), ", \"bit_rate\":%lld", par->bit_rate);
            }

            strcat(temp_buffer, "}");
        } 
    }
    strcat(temp_buffer, "]}");

    // 4. 결과 문자열 메모리 할당 및 복사
    *output = (char*)malloc(strlen(temp_buffer) + 1);
    if (*output == NULL) {
        LOGE("Failed to allocate memory for ffprobe output");
        avformat_close_input(&fmt_ctx);
        return -1;
    }
    strcpy(*output, temp_buffer);
    LOGI("ffprobe_execute: Successfully generated probe output at %p: %s", *output, *output);

    // 5. 리소스 해제
    avformat_close_input(&fmt_ctx);
    return 0; // 성공
}

/**
 * ffprobe_execute에서 할당된 메모리를 해제합니다.
 * output: 해제할 메모리 포인터
 */
void free_probe_output(char* output) {
    LOGI("Native free_probe_output called for pointer: %p", output);
    if (output != NULL) {
         LOGI("free_probe_output: String value before free: %s", output);
        free(output);
        LOGI("Memory freed successfully.");
    } else {
        LOGI("Pointer was null, nothing to free.");
    }
}

#ifdef __cplusplus
} // extern "C"
#endif 