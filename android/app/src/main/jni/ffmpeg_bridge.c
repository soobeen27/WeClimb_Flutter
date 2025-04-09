#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#include <inttypes.h>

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
#include "libavfilter/avfilter.h" // 필터 사용 위해 추가
#include "libavutil/opt.h"      // 옵션 설정 위해 추가
#include "libavutil/channel_layout.h" // 채널 레이아웃 위해 추가
#include "libavutil/pixdesc.h" // 픽셀 포맷 위해 추가
#include "libavutil/mem.h" // av_malloc_array, av_freep 사용 위해 추가
// ---------------------------

// --- 추가 FFmpeg 헤더 ---
#include "libavfilter/buffersrc.h"
#include "libavfilter/buffersink.h"
#include "libavutil/imgutils.h"
// -----------------------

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

// --- Helper Function (Simple Argument Parser) ---
// 간단하게 특정 옵션 뒤의 값을 찾는 함수 (큰따옴표 안의 값 처리 포함)
// 주의: 매우 기본적인 파서이며, 모든 경우를 처리하지 못함!
const char* get_option_value(const char* command, const char* option_key) {
    const char* key_ptr = strstr(command, option_key);
    if (!key_ptr) return NULL;

    const char* value_ptr = key_ptr + strlen(option_key);
    while (*value_ptr == ' ') { // Skip spaces after key
        value_ptr++;
    }

    if (*value_ptr == '\"') { // Value is quoted
        value_ptr++; // Skip opening quote
        const char* end_quote = strchr(value_ptr, '\"');
        if (!end_quote) return NULL; // No closing quote found
        
        // 따옴표 사이의 문자열을 복사하기 위한 임시 버퍼 (static 주의! 스레드 안전하지 않음)
        // 실제 구현에서는 동적 할당 또는 더 안전한 방법 사용 필요
        static char buffer[1024]; 
        size_t len = end_quote - value_ptr;
        if (len >= sizeof(buffer)) len = sizeof(buffer) - 1;
        strncpy(buffer, value_ptr, len);
        buffer[len] = '\0';
        return buffer;
    } else { // Value is not quoted, find next space
        const char* end_space = strchr(value_ptr, ' ');
        if (!end_space) { // No space found, maybe end of command
           end_space = value_ptr + strlen(value_ptr);
        }
        
        static char buffer[1024];
        size_t len = end_space - value_ptr;
        if (len >= sizeof(buffer)) len = sizeof(buffer) - 1;
        strncpy(buffer, value_ptr, len);
        buffer[len] = '\0';
        return buffer;
    }
}

// --- FFI Function Implementations ---

// Helper to open input and find video stream index
static int open_input_file(const char *filename, AVFormatContext **ifmt_ctx_ptr, int *video_stream_idx) {
    AVFormatContext *ifmt_ctx = NULL;
    int ret;
    if ((ret = avformat_open_input(&ifmt_ctx, filename, NULL, NULL)) < 0) {
        LOGE("Cannot open input file %s", filename); return ret;
    }
    if ((ret = avformat_find_stream_info(ifmt_ctx, NULL)) < 0) {
        LOGE("Cannot find stream information for %s", filename); return ret;
    }
    *video_stream_idx = av_find_best_stream(ifmt_ctx, AVMEDIA_TYPE_VIDEO, -1, -1, NULL, 0);
    if (*video_stream_idx < 0) {
        LOGE("Cannot find video stream in input file %s", filename);
        return AVERROR_STREAM_NOT_FOUND;
    }
    *ifmt_ctx_ptr = ifmt_ctx;
    return 0;
}

int ffmpeg_execute(
    const char* input_filename, 
    const char* output_filename, 
    const char* vf_filter_desc, 
    const char* video_codec_name, 
    const char* audio_codec_name
) {
    LOGI("Native ffmpeg_execute called with:");
    LOGI("  Input: %s", input_filename ? input_filename : "(null)");
    LOGI("  Output: %s", output_filename ? output_filename : "(null)");
    LOGI("  VCodec: %s", video_codec_name ? video_codec_name : "(null)");
    LOGI("  ACodec: %s", audio_codec_name ? audio_codec_name : "(null)");
    LOGI("  Filter: %s", vf_filter_desc ? vf_filter_desc : "none");

    int ret = 0;
    AVFormatContext *ifmt_ctx = NULL, *ofmt_ctx = NULL;
    AVCodecContext *dec_ctx = NULL, *enc_ctx = NULL;
    AVFilterGraph *filter_graph = NULL;
    AVFilterContext *buffersrc_ctx = NULL, *buffersink_ctx = NULL;
    AVPacket *packet = NULL;
    AVFrame *frame = NULL, *filt_frame = NULL;
    int video_stream_index = -1;

    // --- 1. 명령어 파싱 불필요 ---

    // --- 필수 파라미터 체크 --- 
    if (!input_filename || strlen(input_filename) == 0 || 
        !output_filename || strlen(output_filename) == 0 ||
        !video_codec_name || !audio_codec_name) { // 코덱 이름은 필수라고 가정
        LOGE("Required argument is NULL or empty!");
        return AVERROR(EINVAL); 
    }

    // --- 2. 입력 파일 열기 --- 
    // open_input_file 헬퍼 함수 사용 또는 직접 구현
    if ((ret = avformat_open_input(&ifmt_ctx, input_filename, NULL, NULL)) < 0) {
        LOGE("Cannot open input file"); goto end;
    }
    if ((ret = avformat_find_stream_info(ifmt_ctx, NULL)) < 0) {
        LOGE("Cannot find stream information"); goto end;
    }
    video_stream_index = av_find_best_stream(ifmt_ctx, AVMEDIA_TYPE_VIDEO, -1, -1, NULL, 0);
    if (video_stream_index < 0) { LOGE("Cannot find video stream"); ret = AVERROR_STREAM_NOT_FOUND; goto end; }
    AVStream *in_video_stream = ifmt_ctx->streams[video_stream_index];
    AVCodecParameters *in_codecpar = in_video_stream->codecpar;

    // --- 3. 출력 파일 설정 --- 
    avformat_alloc_output_context2(&ofmt_ctx, NULL, NULL, output_filename);
    if (!ofmt_ctx) { LOGE("Could not create output context"); ret = AVERROR_UNKNOWN; goto end; }

    // --- 4. 디코더 설정 --- 
    const AVCodec *decoder = avcodec_find_decoder(in_codecpar->codec_id);
    if (!decoder) { LOGE("Failed to find decoder"); ret = AVERROR_DECODER_NOT_FOUND; goto end; }
    dec_ctx = avcodec_alloc_context3(decoder);
    if (!dec_ctx) { LOGE("Failed to allocate decoder context"); ret = AVERROR(ENOMEM); goto end; }
    avcodec_parameters_to_context(dec_ctx, in_codecpar);
    if ((ret = avcodec_open2(dec_ctx, decoder, NULL)) < 0) { LOGE("Failed to open decoder"); goto end; }

    // --- 5. 출력 스트림 및 인코더 설정 --- 
    AVStream *out_stream = avformat_new_stream(ofmt_ctx, NULL);
    if (!out_stream) { LOGE("Failed allocating output stream"); ret = AVERROR_UNKNOWN; goto end; }
    const AVCodec *encoder = avcodec_find_encoder_by_name(video_codec_name);
    if (!encoder) { LOGE("Failed to find encoder '%s'", video_codec_name); ret = AVERROR_ENCODER_NOT_FOUND; goto end; }
    enc_ctx = avcodec_alloc_context3(encoder);
    if (!enc_ctx) { LOGE("Failed to allocate encoder context"); ret = AVERROR(ENOMEM); goto end; }

    // --- 인코더 파라미터 설정 --- 
    enc_ctx->height = dec_ctx->height; 
    enc_ctx->width = dec_ctx->width;   
    enc_ctx->sample_aspect_ratio = dec_ctx->sample_aspect_ratio; 
    enc_ctx->pix_fmt = AV_PIX_FMT_YUV420P; 
    
    // --- 수정: 타임베이스를 디코더 프레임레이트 기준으로 변경 ---
    if (dec_ctx->framerate.num > 0 && dec_ctx->framerate.den > 0) {
         enc_ctx->time_base = av_inv_q(dec_ctx->framerate);
         LOGI("Setting encoder timebase from decoder framerate: %d/%d", enc_ctx->time_base.num, enc_ctx->time_base.den);
    } else {
         // 프레임레이트 정보 없을 시 기본값 설정 (예: 1/25)
         enc_ctx->time_base = (AVRational){1, 25};
         // 기본값을 사용할 때는 입력 스트림의 타임베이스를 사용하는 것이 더 안전할 수 있음
         // enc_ctx->time_base = in_video_stream->time_base;
         LOGE("Decoder framerate not available, setting default timebase: %d/%d", enc_ctx->time_base.num, enc_ctx->time_base.den);
    }
    // -------------------------------------------------
    out_stream->time_base = enc_ctx->time_base; // 출력 스트림과 일치
    
    enc_ctx->bit_rate = 6000000; 
    LOGI("Setting fixed encoder bitrate: %lld", enc_ctx->bit_rate);
    enc_ctx->gop_size = 12; 
    LOGI("Setting fixed GOP size: %d", enc_ctx->gop_size);

    if (ofmt_ctx->oformat->flags & AVFMT_GLOBALHEADER) enc_ctx->flags |= AV_CODEC_FLAG_GLOBAL_HEADER;
    
    // --- 인코더 열기 --- 
    if ((ret = avcodec_open2(enc_ctx, encoder, NULL)) < 0) { 
        LOGE("Failed to open encoder '%s' (bitrate: %lld, pix_fmt: %d, time_base: %d/%d, gop: %d)", 
             video_codec_name, enc_ctx->bit_rate, enc_ctx->pix_fmt, enc_ctx->time_base.num, enc_ctx->time_base.den, enc_ctx->gop_size); 
        goto end; 
    }
    avcodec_parameters_from_context(out_stream->codecpar, enc_ctx);
    // TODO: 오디오 스트림 처리
    av_dump_format(ofmt_ctx, 0, output_filename, 1);

    // --- 6. 필터그래프 설정 --- 
    if (vf_filter_desc && strlen(vf_filter_desc) > 0) {
        LOGI("Initializing filter graph: %s", vf_filter_desc);
        filter_graph = avfilter_graph_alloc();
        if (!filter_graph) { LOGE("Cannot allocate filter graph"); ret = AVERROR(ENOMEM); goto end; }
        
        // 입력(Source) 필터 설정
        char args[512];
        const AVFilter *buffersrc = avfilter_get_by_name("buffer");
        snprintf(args, sizeof(args),
                "video_size=%dx%d:pix_fmt=%d:time_base=%d/%d:pixel_aspect=%d/%d",
                dec_ctx->width, dec_ctx->height, dec_ctx->pix_fmt,
                in_video_stream->time_base.num, in_video_stream->time_base.den,
                dec_ctx->sample_aspect_ratio.num, dec_ctx->sample_aspect_ratio.den);
        ret = avfilter_graph_create_filter(&buffersrc_ctx, buffersrc, "in", args, NULL, filter_graph);
        if (ret < 0) { LOGE("Cannot create buffer source filter"); goto end_filter_cleanup; } // end -> end_filter_cleanup

        // 출력(Sink) 필터 설정
        const AVFilter *buffersink = avfilter_get_by_name("buffersink");
        ret = avfilter_graph_create_filter(&buffersink_ctx, buffersink, "out", NULL, NULL, filter_graph);
        if (ret < 0) { LOGE("Cannot create buffer sink filter"); goto end_filter_cleanup; } // end -> end_filter_cleanup
        enum AVPixelFormat pix_fmts[] = { enc_ctx->pix_fmt, AV_PIX_FMT_NONE };
        ret = av_opt_set_int_list(buffersink_ctx, "pix_fmts", pix_fmts, AV_PIX_FMT_NONE, AV_OPT_SEARCH_CHILDREN);
        if (ret < 0) { LOGE("Cannot set output pixel format for filter"); goto end_filter_cleanup; } // end -> end_filter_cleanup

        // 필터 문자열 파싱 및 연결
        AVFilterInOut *outputs = avfilter_inout_alloc();
        AVFilterInOut *inputs = avfilter_inout_alloc();
        if (!outputs || !inputs) { LOGE("Cannot allocate filter in/out"); ret = AVERROR(ENOMEM); goto end_filter_cleanup; } // 메모리 체크 추가
        outputs->name = av_strdup("in"); outputs->filter_ctx = buffersrc_ctx; outputs->pad_idx = 0; outputs->next = NULL;
        inputs->name = av_strdup("out"); inputs->filter_ctx = buffersink_ctx; inputs->pad_idx = 0; inputs->next = NULL;

        if ((ret = avfilter_graph_parse_ptr(filter_graph, vf_filter_desc, &inputs, &outputs, NULL)) < 0) { 
            LOGE("Error parsing filter description: %d", ret);
            // 에러 시 inputs/outputs 메모리 해제 필요
            avfilter_inout_free(&inputs);
            avfilter_inout_free(&outputs);
            goto end_filter_cleanup; 
        }
        
        // --- 수정: config 함수 반환값 확인 및 로그 강화 ---
        ret = avfilter_graph_config(filter_graph, NULL);
        if (ret < 0) { 
            char errbuf[AV_ERROR_MAX_STRING_SIZE];
            av_strerror(ret, errbuf, sizeof(errbuf));
            LOGE("Error configuring filter graph: %s (%d)", errbuf, ret); 
            avfilter_inout_free(&inputs); // 해제 추가
            avfilter_inout_free(&outputs); // 해제 추가
            goto end_filter_cleanup; 
        }
        LOGI("Filter graph configured successfully.");
        // ----------------------------------------------

        avfilter_inout_free(&inputs);
        avfilter_inout_free(&outputs);
        
        // --- 수정: buffersink_ctx 유효성 검사 추가 ---
        if (!buffersink_ctx) {
             LOGE("Buffersink context is NULL after configuring graph!");
             ret = AVERROR_UNKNOWN; 
             goto end_filter_cleanup;
        }
        // -------------------------------------------

        // 인코더 파라미터 재설정
        enc_ctx->height = av_buffersink_get_h(buffersink_ctx);
        enc_ctx->width = av_buffersink_get_w(buffersink_ctx);
        // enc_ctx->pix_fmt = av_buffersink_get_format(buffersink_ctx); 
        LOGI("Encoder params potentially updated after filter: %dx%d, fmt %d", enc_ctx->width, enc_ctx->height, enc_ctx->pix_fmt);
    } else {
        LOGI("No filter graph needed.");
    }

    // --- 7. 출력 파일 열기 --- 
    if (!(ofmt_ctx->oformat->flags & AVFMT_NOFILE)) {
        ret = avio_open(&ofmt_ctx->pb, output_filename, AVIO_FLAG_WRITE);
        if (ret < 0) { LOGE("Could not open output file '%s'", output_filename); goto end; }
    }
    ret = avformat_write_header(ofmt_ctx, NULL);
    if (ret < 0) { LOGE("Error occurred when opening output file"); goto end; }

    // --- 8. 프레임/패킷 처리 루프 --- 
    LOGI("Starting processing loop...");
    packet = av_packet_alloc();
    frame = av_frame_alloc();
    filt_frame = av_frame_alloc();
    if (!packet || !frame || !filt_frame) { LOGE("Cannot allocate packet/frame"); ret = AVERROR(ENOMEM); goto end; }

    // TODO: 실제 프레임 처리 루프 구현 (디코딩->필터링->인코딩->쓰기)
    LOGE("Actual processing loop not yet implemented!");
    ret = AVERROR_PATCHWELCOME;
    goto end; // 임시로 바로 종료

    // --- 9. 플러싱 (루프 구현 후 필요) --- 
    // --- 10. 트레일러 작성 (루프 구현 후 필요) ---

end_filter_cleanup: 
    LOGI("Cleaning up filter graph resources if any..."); // 로그 추가
    if (filter_graph) avfilter_graph_free(&filter_graph); 
    // 주의: inputs, outputs는 위에서 해제했거나 여기서 해야 할 수 있음
    goto end; // 원래의 end 레이블로 이동하여 전체 정리

end: 
    LOGI("Cleaning up resources...");
    // ... (리소스 해제 로직 - 이전과 유사) ...
    av_packet_free(&packet);
    av_frame_free(&frame);
    av_frame_free(&filt_frame);
    if (dec_ctx) avcodec_free_context(&dec_ctx);
    if (enc_ctx) avcodec_free_context(&enc_ctx);
    if (ifmt_ctx) avformat_close_input(&ifmt_ctx);
    if (ofmt_ctx && !(ofmt_ctx->oformat->flags & AVFMT_NOFILE)) avio_closep(&ofmt_ctx->pb);
    if (ofmt_ctx) avformat_free_context(ofmt_ctx);

    if (ret < 0 && ret != AVERROR_EOF && ret != AVERROR_PATCHWELCOME) {
        // ... (에러 로그) ...
    }
    LOGI("ffmpeg_execute finished with code: %d", ret);
    return ret;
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
                 sprintf(temp_buffer + strlen(temp_buffer), ", \"bit_rate\":%"PRId64"", par->bit_rate);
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