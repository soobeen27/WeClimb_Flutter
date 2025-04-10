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
const char* get_option_value(const char* command, const char* option_key) {
    const char* key_ptr = strstr(command, option_key);
    if (!key_ptr) return NULL;
    const char* value_ptr = key_ptr + strlen(option_key);
    while (*value_ptr == ' ') value_ptr++;
    if (*value_ptr == '\"') {
        value_ptr++;
        const char* end_quote = strchr(value_ptr, '\"');
        if (!end_quote) return NULL;
        static char buffer[1024];
        size_t len = end_quote - value_ptr;
        if (len >= sizeof(buffer)) len = sizeof(buffer) - 1;
        strncpy(buffer, value_ptr, len);
        buffer[len] = '\0';
        return buffer;
    } else {
        const char* end_space = strchr(value_ptr, ' ');
        if (!end_space) end_space = value_ptr + strlen(value_ptr);
        static char buffer[1024];
        size_t len = end_space - value_ptr;
        if (len >= sizeof(buffer)) len = sizeof(buffer) - 1;
        strncpy(buffer, value_ptr, len);
        buffer[len] = '\0';
        return buffer;
    }
}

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

// Function to handle decoding a packet into a frame
static int decode_packet(AVCodecContext *dec_ctx, const AVPacket *pkt, AVFrame *frame) {
    // ... (implementation as before) ...
}

// Function to handle filtering a frame
static int filter_frame(AVFilterContext *buffersrc_ctx, AVFilterContext *buffersink_ctx, AVFrame *frame, AVFrame *filt_frame) {
    // ... (implementation as before) ...
}

// Function to handle encoding a frame and writing the packet
static int encode_write_frame(AVFormatContext *ofmt_ctx, AVCodecContext *enc_ctx, AVFrame *frame, int out_stream_idx) {
    // ... (implementation as before) ...
}

int ffmpeg_execute(
    const char* input_filename, 
    const char* output_filename, 
    const char* vf_filter_desc, // NULL 가능
    const char* video_codec_name, 
    const char* audio_codec_name
    // TODO: 추가 파라미터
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
    int audio_stream_index = -1; 
    int out_video_stream_idx = -1;
    int out_audio_stream_idx = -1;
    const AVCodec *decoder = NULL;
    const AVCodec *encoder = NULL;
    AVStream *in_video_stream = NULL;
    AVStream *out_stream = NULL; 
    AVStream *in_stream = NULL; // 루프에서 사용할 입력 스트림 포인터

    // --- 1. 명령어 파싱 불필요 ---

    // --- 필수 파라미터 체크 --- 
    if (!input_filename || strlen(input_filename) == 0 || 
        !output_filename || strlen(output_filename) == 0 ||
        !video_codec_name || !audio_codec_name) { 
        LOGE("Required argument is NULL or empty!");
        return AVERROR(EINVAL); 
    }

    // --- 2. 입력 파일 열기 --- 
    if ((ret = avformat_open_input(&ifmt_ctx, input_filename, NULL, NULL)) < 0) {
        LOGE("Cannot open input file"); goto end;
    }
    if ((ret = avformat_find_stream_info(ifmt_ctx, NULL)) < 0) {
        LOGE("Cannot find stream information"); goto end;
    }
    video_stream_index = av_find_best_stream(ifmt_ctx, AVMEDIA_TYPE_VIDEO, -1, -1, NULL, 0);
    if (video_stream_index < 0) { LOGE("Cannot find video stream"); ret = AVERROR_STREAM_NOT_FOUND; goto end; }
    in_video_stream = ifmt_ctx->streams[video_stream_index];
    AVCodecParameters *in_codecpar = in_video_stream->codecpar;

    // --- 3. 출력 파일 설정 --- 
    avformat_alloc_output_context2(&ofmt_ctx, NULL, NULL, output_filename);
    if (!ofmt_ctx) { LOGE("Could not create output context"); ret = AVERROR_UNKNOWN; goto end; }

    // --- 4. 스트림 설정 및 코덱 초기화 --- 
    int current_out_idx = 0;
    for (unsigned int i = 0; i < ifmt_ctx->nb_streams; i++) {
        AVStream *st = ifmt_ctx->streams[i];
        AVCodecParameters *par = st->codecpar;
        if (par->codec_type == AVMEDIA_TYPE_VIDEO && i == video_stream_index) {
            decoder = avcodec_find_decoder(par->codec_id);
            if (!decoder) { LOGE("Failed to find decoder"); ret = AVERROR_DECODER_NOT_FOUND; goto end; }
            dec_ctx = avcodec_alloc_context3(decoder);
            if (!dec_ctx) { LOGE("Failed to allocate decoder context"); ret = AVERROR(ENOMEM); goto end; }
            avcodec_parameters_to_context(dec_ctx, par);
            if ((ret = avcodec_open2(dec_ctx, decoder, NULL)) < 0) { LOGE("Failed to open decoder"); goto end; }
            encoder = avcodec_find_encoder_by_name(video_codec_name);
            if (!encoder) { LOGE("Failed to find encoder '%s'", video_codec_name); ret = AVERROR_ENCODER_NOT_FOUND; goto end; }
            enc_ctx = avcodec_alloc_context3(encoder);
            if (!enc_ctx) { LOGE("Failed to allocate encoder context"); ret = AVERROR(ENOMEM); goto end; }
            enc_ctx->height = dec_ctx->height; 
            enc_ctx->width = dec_ctx->width;   
            enc_ctx->sample_aspect_ratio = dec_ctx->sample_aspect_ratio; 
            enc_ctx->pix_fmt = AV_PIX_FMT_YUV420P; 
            if (dec_ctx->framerate.num > 0 && dec_ctx->framerate.den > 0) {
                 enc_ctx->time_base = av_inv_q(dec_ctx->framerate);
            } else { enc_ctx->time_base = in_video_stream->time_base; } 
            out_stream = avformat_new_stream(ofmt_ctx, NULL);
            if (!out_stream) { LOGE("Failed allocating output stream"); ret = AVERROR_UNKNOWN; goto end; }
            out_stream->time_base = enc_ctx->time_base; 
            if (ofmt_ctx->oformat->flags & AVFMT_GLOBALHEADER) enc_ctx->flags |= AV_CODEC_FLAG_GLOBAL_HEADER;
            if ((ret = avcodec_open2(enc_ctx, encoder, NULL)) < 0) { 
                LOGE("Failed to open encoder '%s' (pix_fmt: %d, time_base: %d/%d, profile: %d)", 
                     video_codec_name ? video_codec_name : "(null)", enc_ctx->pix_fmt, enc_ctx->time_base.num, enc_ctx->time_base.den, enc_ctx->profile);
                goto end; 
            }
            if ((ret = avcodec_parameters_from_context(out_stream->codecpar, enc_ctx)) < 0) {
                 LOGE("Failed to copy initial encoder parameters to output stream"); goto end;
            }

            // --- 추가: MPEG4 프로파일 설정 (Simple Profile) --- 
            if (video_codec_name && strcmp(video_codec_name, "mpeg4") == 0) { 
                enc_ctx->profile = FF_PROFILE_MPEG4_SIMPLE; 
                LOGI("Setting MPEG4 profile to Simple");
            }
            // --------------------------------------------
        } else if (par->codec_type == AVMEDIA_TYPE_AUDIO && strcmp(audio_codec_name, "copy") == 0) {
            out_audio_stream_idx = current_out_idx++;
            out_stream = avformat_new_stream(ofmt_ctx, NULL);
            if (!out_stream) { LOGE("Failed allocating output stream"); ret = AVERROR_UNKNOWN; goto end; }
            out_stream->time_base = st->time_base;
            av_packet_rescale_ts(st->index, st->time_base, out_stream->time_base);
            out_stream->index = current_out_idx;
            out_stream->id = st->id;
            out_stream->codecpar->sample_rate = st->codecpar->sample_rate;
            out_stream->codecpar->channel_layout = st->codecpar->channel_layout;
            out_stream->codecpar->channels = st->codecpar->channels;
            out_stream->codecpar->format = st->codecpar->format;
        }
    }
    av_dump_format(ofmt_ctx, 0, output_filename, 1);

    // --- 5. 필터그래프 설정 --- 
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
        if (ret < 0) { LOGE("Cannot create buffer source filter"); goto end_filter_cleanup; } 

        // 출력(Sink) 필터 설정
        const AVFilter *buffersink = avfilter_get_by_name("buffersink");
        if ((ret = avfilter_graph_create_filter(&buffersink_ctx, buffersink, "out", NULL, NULL, filter_graph)) < 0) { goto end_filter_cleanup; }
        enum AVPixelFormat pix_fmts[] = { enc_ctx->pix_fmt, AV_PIX_FMT_NONE }; 
        if ((ret = av_opt_set_int_list(buffersink_ctx, "pix_fmts", pix_fmts, AV_PIX_FMT_NONE, AV_OPT_SEARCH_CHILDREN)) < 0) { 
             LOGE("Cannot set output pixel format for filter sink"); goto end_filter_cleanup; 
        }

        // 필터 문자열 파싱 및 연결
        AVFilterInOut *outputs = avfilter_inout_alloc();
        AVFilterInOut *inputs = avfilter_inout_alloc();
        if (!outputs || !inputs) { LOGE("Cannot allocate filter in/out"); ret = AVERROR(ENOMEM); goto end_filter_cleanup; } 
        outputs->name = av_strdup("in"); outputs->filter_ctx = buffersrc_ctx; outputs->pad_idx = 0; outputs->next = NULL;
        inputs->name = av_strdup("out"); inputs->filter_ctx = buffersink_ctx; inputs->pad_idx = 0; inputs->next = NULL;

        if ((ret = avfilter_graph_parse_ptr(filter_graph, vf_filter_desc, &inputs, &outputs, NULL)) < 0) { 
            LOGE("Error parsing filter description: %d", ret);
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
            avfilter_inout_free(&inputs); 
            avfilter_inout_free(&outputs); 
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
    } else {
        LOGI("No filter graph needed.");
    }

    // --- 6. 출력 파일 열기 --- 
    if (!(ofmt_ctx->oformat->flags & AVFMT_NOFILE)) {
        if ((ret = avio_open(&ofmt_ctx->pb, output_filename, AVIO_FLAG_WRITE)) < 0) { goto end; }
    }
    if ((ret = avformat_write_header(ofmt_ctx, NULL)) < 0) { goto end; }

    // --- 7. 프레임/패킷 처리 루프 --- 
    LOGI("Starting processing loop...");
    packet = av_packet_alloc();
    frame = av_frame_alloc();
    filt_frame = av_frame_alloc();
    if (!packet || !frame || !filt_frame) { LOGE("Cannot allocate packet/frame"); ret = AVERROR(ENOMEM); goto end; }

    while (1) {
        ret = av_read_frame(ifmt_ctx, packet);
        if (ret < 0) { 
            if (ret != AVERROR_EOF) LOGE("Error reading frame: %s", av_err2str(ret));
            break;
        }

        in_stream = ifmt_ctx->streams[packet->stream_index];
        AVStream *out_stream = NULL;
        int current_out_stream_idx = -1;

        if (packet->stream_index == video_stream_index) {
             if (out_video_stream_idx < 0) { av_packet_unref(packet); continue; }
            current_out_stream_idx = out_video_stream_idx;
            out_stream = ofmt_ctx->streams[current_out_stream_idx];

            int decoded = decode_packet(dec_ctx, packet, frame);
            if (decoded < 0) goto end; 
            if (decoded == 1) { 
                AVFrame *frame_to_process = frame;
                if (filter_graph) { 
                    int filtered = filter_frame(buffersrc_ctx, buffersink_ctx, frame, filt_frame);
                    if (filtered < 0) goto end; 
                    if (filtered == 1) { frame_to_process = filt_frame; }
                    else { frame_to_process = NULL; }
                } 
                if (frame_to_process) {
                    frame_to_process->pts = av_rescale_q_rnd(packet->pts, in_stream->time_base, enc_ctx->time_base, AV_ROUND_NEAR_INF|AV_ROUND_PASS_MINMAX);
                    frame_to_process->duration = av_rescale_q_rnd(packet->duration, in_stream->time_base, enc_ctx->time_base, AV_ROUND_NEAR_INF|AV_ROUND_PASS_MINMAX);
                    frame_to_process->pict_type = AV_PICTURE_TYPE_NONE;
                    ret = encode_write_frame(ofmt_ctx, enc_ctx, frame_to_process, current_out_stream_idx);
                    if (ret < 0) goto end; 
                }
                if (frame_to_process == filt_frame) av_frame_unref(filt_frame);
                av_frame_unref(frame);
            }
        } 
        else if (packet->stream_index == audio_stream_index && strcmp(audio_codec_name, "copy") == 0) {
             if (out_audio_stream_idx < 0) { av_packet_unref(packet); continue; }
             current_out_stream_idx = out_audio_stream_idx;
             out_stream = ofmt_ctx->streams[current_out_stream_idx];
             av_packet_rescale_ts(packet, in_stream->time_base, out_stream->time_base);
             packet->stream_index = current_out_stream_idx;
             packet->pos = -1;
             ret = av_interleaved_write_frame(ofmt_ctx, packet);
             if (ret < 0) { LOGE("Error muxing audio packet"); goto end; }
        } 
        av_packet_unref(packet); 
    }
    LOGI("Main processing loop finished.");

    // --- 8. 플러싱 --- 
    LOGI("Flushing...");
    if (dec_ctx) decode_packet(dec_ctx, NULL, frame); 
    if (filter_graph) filter_frame(buffersrc_ctx, buffersink_ctx, NULL, filt_frame);
    if (enc_ctx) encode_write_frame(ofmt_ctx, enc_ctx, NULL, out_video_stream_idx);

    // --- 9. 트레일러 작성 --- 
    av_write_trailer(ofmt_ctx);
    LOGI("Output trailer written.");

end_filter_cleanup: 
    LOGI("Cleaning up filter graph resources if any..."); 
    if (filter_graph) avfilter_graph_free(&filter_graph); 
end: 
    LOGI("Cleaning up resources...");
    av_packet_free(&packet);
    av_frame_free(&frame);
    av_frame_free(&filt_frame);
    if (dec_ctx) avcodec_free_context(&dec_ctx);
    if (enc_ctx) avcodec_free_context(&enc_ctx);
    if (ifmt_ctx) avformat_close_input(&ifmt_ctx);
    if (ofmt_ctx && !(ofmt_ctx->oformat->flags & AVFMT_NOFILE)) avio_closep(&ofmt_ctx->pb);
    if (ofmt_ctx) avformat_free_context(ofmt_ctx);

    if (ret < 0 && ret != AVERROR_EOF && ret != AVERROR_PATCHWELCOME) {
        char errbuf[AV_ERROR_MAX_STRING_SIZE];
        av_strerror(ret, errbuf, sizeof(errbuf));
        LOGE("Error occurred during ffmpeg_execute: %s", errbuf);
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
