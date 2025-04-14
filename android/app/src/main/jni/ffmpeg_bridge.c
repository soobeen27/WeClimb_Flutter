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
#define LOGW(...) __android_log_print(ANDROID_LOG_WARN, LOG_TAG, __VA_ARGS__)
#else // iOS or other platforms
#define LOGI(...) printf("INFO: FFmpegBridge: " __VA_ARGS__); printf("\n")
#define LOGE(...) printf("ERROR: FFmpegBridge: " __VA_ARGS__); printf("\n")
#define LOGW(...) printf("WARN: FFmpegBridge: " __VA_ARGS__); printf("\n")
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

// Helper function to determine if we should apply transpose
static int should_apply_transpose(AVStream* stream, AVCodecContext* dec_ctx) {
    AVDictionaryEntry* rotate_tag = av_dict_get(stream->metadata, "rotate", NULL, 0);
    if (rotate_tag) {
        int rotation = atoi(rotate_tag->value);
        if (rotation == 90 || rotation == 270) return 1;
    }
    return dec_ctx->width > dec_ctx->height ? 1 : 0;
}

// Function to generate filter string (transpose-aware)
static const char* generate_filter_string(int crop_w, int crop_h, int crop_x, int crop_y, int rotated) {
    static char filter_str[256];
    if (rotated) {
        // 회전 시 좌표 변환:
        // 1920x1080 -> 1080x1920 회전 시
        // 1:1 비율: 1080x1080
        // 4:5 비율: 1080x1350
        int rotated_y;
        int rotated_h;
        
        // 원본 크롭 너비에 따라 회전 후 크기 결정
        if (crop_w == 864) {  // 4:5 비율 (864x1080 입력)
            rotated_h = 1350;
            rotated_y = (1920 - 1350) / 2;  // 중앙 정렬
        } else {  // 1:1 비율
            rotated_h = 1080;
            rotated_y = (1920 - 1080) / 2;
        }
        
        snprintf(filter_str, sizeof(filter_str), 
                "transpose=1,crop=1080:%d:0:%d",
                rotated_h, rotated_y);
        LOGI("Generated rotated filter: %s (ratio: 1080x%d)", filter_str, rotated_h);
    } else {
        snprintf(filter_str, sizeof(filter_str),
                "crop=%d:%d:%d:%d",
                crop_w, crop_h, crop_x, crop_y);
        LOGI("Generated normal filter: %s", filter_str);
    }
    return filter_str;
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

// Function to handle decoding a packet into a frame
static int decode_packet(AVCodecContext *dec_ctx, const AVPacket *pkt, AVFrame *frame) {
    int ret = avcodec_send_packet(dec_ctx, pkt);
    if (ret < 0) {
        LOGE("Error sending a packet for decoding: %s", av_err2str(ret));
        return ret;
    }
    while (ret >= 0) {
        ret = avcodec_receive_frame(dec_ctx, frame);
        if (ret == AVERROR(EAGAIN) || ret == AVERROR_EOF) {
            return 0; // Need more input or EOF
        } else if (ret < 0) {
            LOGE("Error during decoding: %s", av_err2str(ret));
            return ret;
        }
        return 1; 
    }
    return 0;
}

// Function to handle filtering a frame
static int filter_frame(AVFilterContext *buffersrc_ctx, AVFilterContext *buffersink_ctx, AVFrame *frame, AVFrame *filt_frame) {
    int ret = av_buffersrc_add_frame_flags(buffersrc_ctx, frame, AV_BUFFERSRC_FLAG_KEEP_REF);
    if (ret < 0) {
        LOGE("Error while feeding the filtergraph: %s", av_err2str(ret));
        return ret;
    }
    while (1) {
        ret = av_buffersink_get_frame(buffersink_ctx, filt_frame);
        if (ret == AVERROR(EAGAIN) || ret == AVERROR_EOF) {
            return 0; 
        }
        if (ret < 0) {
            LOGE("Error while getting frame from filtergraph: %s", av_err2str(ret));
            return ret;
        }
        return 1; 
    }
    return 0;
}

// Function to handle encoding a frame and writing the packet
static int encode_write_frame(AVFormatContext *ofmt_ctx, AVCodecContext *enc_ctx, AVFrame *frame, int out_stream_idx) {
    int ret = avcodec_send_frame(enc_ctx, frame); 
    if (ret < 0) {
        LOGE("Error sending a frame for encoding: %s", av_err2str(ret));
        return ret;
    }
    while (ret >= 0) {
        AVPacket *pkt = av_packet_alloc();
        if (!pkt) return AVERROR(ENOMEM);
        ret = avcodec_receive_packet(enc_ctx, pkt);
        if (ret == AVERROR(EAGAIN) || ret == AVERROR_EOF) {
            av_packet_free(&pkt);
            return 0; 
        }
        if (ret < 0) {
            LOGE("Error during encoding: %s", av_err2str(ret));
            av_packet_free(&pkt);
            return ret;
        }
        pkt->stream_index = out_stream_idx;
        // 타임스탬프 조정 필요!
        av_packet_rescale_ts(pkt, enc_ctx->time_base, ofmt_ctx->streams[out_stream_idx]->time_base);
        ret = av_interleaved_write_frame(ofmt_ctx, pkt);
        av_packet_free(&pkt);
        if (ret < 0) {
            LOGE("Error while writing output packet: %s", av_err2str(ret));
            return ret;
        }
    }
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
    int audio_stream_index = -1; 
    int out_video_stream_idx = -1;
    int out_audio_stream_idx = -1;
    const AVCodec *decoder = NULL;
    const AVCodec *encoder = NULL;
    AVStream *in_video_stream = NULL;
    AVStream *out_stream = NULL;

    // 필수 파라미터 체크
    if (!input_filename || strlen(input_filename) == 0 || 
        !output_filename || strlen(output_filename) == 0 ||
        !video_codec_name || !audio_codec_name) { 
        LOGE("Required argument is NULL or empty!");
        return AVERROR(EINVAL); 
    }

    // 입력 열기
    if ((ret = avformat_open_input(&ifmt_ctx, input_filename, NULL, NULL)) < 0) {
        LOGE("Cannot open input file"); goto end;
    }
    if ((ret = avformat_find_stream_info(ifmt_ctx, NULL)) < 0) {
        LOGE("Cannot find stream information"); goto end;
    }
    video_stream_index = av_find_best_stream(ifmt_ctx, AVMEDIA_TYPE_VIDEO, -1, -1, NULL, 0);
    if (video_stream_index < 0) {
        LOGE("Cannot find video stream in input file %s", input_filename);
        ret = AVERROR_STREAM_NOT_FOUND;
        goto end;
    }
    in_video_stream = ifmt_ctx->streams[video_stream_index];
    AVCodecParameters *in_codecpar = in_video_stream->codecpar;

    // 출력 컨텍스트 할당
    avformat_alloc_output_context2(&ofmt_ctx, NULL, NULL, output_filename);
    if (!ofmt_ctx) { LOGE("Could not create output context"); ret = AVERROR_UNKNOWN; goto end; }

    // 스트림 설정 및 코덱 초기화
    int current_out_idx = 0;
    for (unsigned int i = 0; i < ifmt_ctx->nb_streams; i++) {
        AVStream *current_out_stream = NULL;
        AVStream *current_in_stream = ifmt_ctx->streams[i];
        AVCodecParameters *current_in_codecpar = current_in_stream->codecpar;

        if (current_in_codecpar->codec_type == AVMEDIA_TYPE_VIDEO && i == video_stream_index) {
            out_video_stream_idx = current_out_idx++;
            out_stream = avformat_new_stream(ofmt_ctx, NULL);
            if (!out_stream) { LOGE("Failed allocating output video stream"); ret = AVERROR_UNKNOWN; goto end; }
            
            // 디코더 설정
            decoder = avcodec_find_decoder(current_in_codecpar->codec_id);
            if (!decoder) { LOGE("Failed to find video decoder"); ret = AVERROR_DECODER_NOT_FOUND; goto end; }
            dec_ctx = avcodec_alloc_context3(decoder);
            if (!dec_ctx) { LOGE("Failed to allocate video decoder context"); ret = AVERROR(ENOMEM); goto end; }
            avcodec_parameters_to_context(dec_ctx, current_in_codecpar);
            if ((ret = avcodec_open2(dec_ctx, decoder, NULL)) < 0) { LOGE("Failed to open video decoder"); goto end; }

            // 인코더 설정
            encoder = avcodec_find_encoder_by_name(video_codec_name);
            if (!encoder) { LOGE("Failed to find video encoder '%s'", video_codec_name); ret = AVERROR_ENCODER_NOT_FOUND; goto end; }
            enc_ctx = avcodec_alloc_context3(encoder);
            if (!enc_ctx) { LOGE("Failed to allocate video encoder context"); ret = AVERROR(ENOMEM); goto end; }
            
            // 인코더 파라미터 설정
            enc_ctx->height = dec_ctx->height;
            enc_ctx->width = dec_ctx->width;
            enc_ctx->sample_aspect_ratio = dec_ctx->sample_aspect_ratio;
            enc_ctx->pix_fmt = AV_PIX_FMT_YUV420P;
            if (dec_ctx->framerate.num > 0 && dec_ctx->framerate.den > 0) {
                enc_ctx->time_base = av_inv_q(dec_ctx->framerate);
            } else {
                enc_ctx->time_base = in_video_stream->time_base;
            }
            out_stream->time_base = enc_ctx->time_base;
            enc_ctx->gop_size = 12;
            if (ofmt_ctx->oformat->flags & AVFMT_GLOBALHEADER) enc_ctx->flags |= AV_CODEC_FLAG_GLOBAL_HEADER;
            
            // --- 수정: 코덱별 옵션 설정 ---
            if (video_codec_name && strcmp(video_codec_name, "mpeg4") == 0) {
                // MPEG4 인코더 설정 개선
                enc_ctx->profile = FF_PROFILE_MPEG4_SIMPLE;
                enc_ctx->flags |= AV_CODEC_FLAG_QSCALE;  // VBR 모드 활성화
                enc_ctx->flags |= AV_CODEC_FLAG_GLOBAL_HEADER;
                enc_ctx->qmin = 2;
                enc_ctx->qmax = 31;
                enc_ctx->qcompress = 0.5;
                enc_ctx->global_quality = 5 * FF_QP2LAMBDA;  // 품질 설정
                enc_ctx->time_base = (AVRational){1, 30};  // 30fps
                enc_ctx->framerate = (AVRational){30, 1};
                enc_ctx->gop_size = 30;
                enc_ctx->max_b_frames = 0;
                enc_ctx->pix_fmt = AV_PIX_FMT_YUV420P;

                // 입력된 필터 문자열에서 크기 파싱
                int crop_width, crop_height, crop_x, crop_y;
                if (vf_filter_desc && sscanf(vf_filter_desc, "crop=%d:%d:%d:%d", 
                    &crop_width, &crop_height, &crop_x, &crop_y) == 4) {
                    
                    int rotated = should_apply_transpose(in_video_stream, dec_ctx);
                    // 회전 후의 실제 크기 계산
                    int effective_width = rotated ? dec_ctx->height : dec_ctx->width;
                    int effective_height = rotated ? dec_ctx->width : dec_ctx->height;

                    LOGI("Input dimensions: %dx%d, Rotated: %s, Effective: %dx%d",
                         dec_ctx->width, dec_ctx->height,
                         rotated ? "yes" : "no", effective_width, effective_height);

                    // 크롭 크기 계산
                    if (rotated) {
                        if (effective_height >= effective_width) {
                            // 세로 영상
                            if (crop_width == 864) {  // 4:5 비율
                                crop_width = 1080;
                                crop_height = 1350;
                                crop_x = 0;
                                crop_y = (effective_height - crop_height) / 2;
                            } else {  // 1:1 비율
                                crop_width = 1080;
                                crop_height = 1080;
                                crop_x = 0;
                                crop_y = (effective_height - crop_height) / 2;
                            }
                        } else {
                            // 가로 영상
                            if (crop_width == 864) {  // 4:5 비율
                                crop_height = effective_height;
                                crop_width = (effective_height * 4.0 / 5.0);
                                crop_x = (effective_width - crop_width) / 2;
                                crop_y = 0;
                            } else {  // 1:1 비율
                                crop_width = effective_height;
                                crop_height = effective_height;
                                crop_x = (effective_width - crop_width) / 2;
                                crop_y = 0;
                            }
                        }
                    }

                    // 크롭 크기와 위치가 회전 후 해상도 내에 있는지 확인
                    if (crop_width > 0 && crop_height > 0 &&
                        crop_x >= 0 && crop_y >= 0 &&
                        crop_width <= effective_width && crop_height <= effective_height) {

                        enc_ctx->width = crop_width;
                        enc_ctx->height = crop_height;
                        enc_ctx->bit_rate = 0;  // VBR 모드에서는 비트레이트 설정 안 함

                        char filter_str[256];
                        if (rotated) {
                            snprintf(filter_str, sizeof(filter_str), 
                                    "transpose=1,crop=%d:%d:%d:%d",
                                    crop_width, crop_height, crop_x, crop_y);
                        } else {
                            snprintf(filter_str, sizeof(filter_str),
                                    "crop=%d:%d:%d:%d",
                                    crop_width, crop_height, crop_x, crop_y);
                        }
                        vf_filter_desc = filter_str;
                        
                        LOGI("Applied filter: %s", vf_filter_desc);
                        LOGI("Output dimensions: %dx%d", enc_ctx->width, enc_ctx->height);
                    } else {
                        LOGE("Invalid crop area: crop %dx%d at (%d,%d), input %dx%d",
                             crop_width, crop_height, crop_x, crop_y, effective_width, effective_height);
                        ret = AVERROR(EINVAL);
                        goto end;
                    }
                } else {
                    LOGE("Failed to parse crop dimensions from filter: %s", vf_filter_desc);
                    ret = AVERROR(EINVAL);
                    goto end;
                }
            } else if (video_codec_name && strcmp(video_codec_name, "h264_mediacodec") == 0) {
                // H264 하드웨어 인코더 설정
                LOGI("Using h264_mediacodec hardware encoder");
                
                // 기본 품질 설정
                enc_ctx->profile = FF_PROFILE_H264_HIGH;
                enc_ctx->level = 41; // Level 4.1
                enc_ctx->flags |= AV_CODEC_FLAG_GLOBAL_HEADER;
                enc_ctx->bit_rate = 8000000; // 8Mbps
                enc_ctx->time_base = (AVRational){1, 30};
                enc_ctx->framerate = (AVRational){30, 1};
                enc_ctx->gop_size = 30;
                enc_ctx->max_b_frames = 0; // B 프레임 없음 (하드웨어 인코더 호환성)
                enc_ctx->pix_fmt = AV_PIX_FMT_YUV420P;
                
                // 코덱 프라이빗 데이터 설정 (옵션)
                AVDictionary *codec_options = NULL;
                av_dict_set(&codec_options, "preset", "medium", 0);
                av_dict_set(&codec_options, "tune", "zerolatency", 0);
                
                // 입력된 필터 문자열에서 크기 파싱
                int crop_width, crop_height, crop_x, crop_y;
                if (vf_filter_desc && sscanf(vf_filter_desc, "crop=%d:%d:%d:%d", 
                    &crop_width, &crop_height, &crop_x, &crop_y) == 4) {
                    
                    int rotated = should_apply_transpose(in_video_stream, dec_ctx);
                    // 회전 후의 실제 크기 계산
                    int effective_width = rotated ? dec_ctx->height : dec_ctx->width;
                    int effective_height = rotated ? dec_ctx->width : dec_ctx->height;

                    LOGI("Input dimensions: %dx%d, Rotated: %s, Effective: %dx%d",
                         dec_ctx->width, dec_ctx->height,
                         rotated ? "yes" : "no", effective_width, effective_height);

                    // 크롭 크기 계산
                    if (rotated) {
                        if (effective_height >= effective_width) {
                            // 세로 영상
                            if (crop_width == 864) {  // 4:5 비율
                                crop_width = 1080;
                                crop_height = 1350;
                                crop_x = 0;
                                crop_y = (effective_height - crop_height) / 2;
                            } else {  // 1:1 비율
                                crop_width = 1080;
                                crop_height = 1080;
                                crop_x = 0;
                                crop_y = (effective_height - crop_height) / 2;
                            }
                        } else {
                            // 가로 영상
                            if (crop_width == 864) {  // 4:5 비율
                                crop_height = effective_height;
                                crop_width = (effective_height * 4.0 / 5.0);
                                crop_x = (effective_width - crop_width) / 2;
                                crop_y = 0;
                            } else {  // 1:1 비율
                                crop_width = effective_height;
                                crop_height = effective_height;
                                crop_x = (effective_width - crop_width) / 2;
                                crop_y = 0;
                            }
                        }
                    }

                    // 크롭 크기와 위치가 회전 후 해상도 내에 있는지 확인
                    if (crop_width > 0 && crop_height > 0 &&
                        crop_x >= 0 && crop_y >= 0 &&
                        crop_width <= effective_width && crop_height <= effective_height) {

                        enc_ctx->width = crop_width;
                        enc_ctx->height = crop_height;

                        char filter_str[256];
                        if (rotated) {
                            snprintf(filter_str, sizeof(filter_str), 
                                    "transpose=1,crop=%d:%d:%d:%d",
                                    crop_width, crop_height, crop_x, crop_y);
                        } else {
                            snprintf(filter_str, sizeof(filter_str),
                                    "crop=%d:%d:%d:%d",
                                    crop_width, crop_height, crop_x, crop_y);
                        }
                        vf_filter_desc = filter_str;
                        
                        LOGI("Applied filter: %s", vf_filter_desc);
                        LOGI("Output dimensions: %dx%d", enc_ctx->width, enc_ctx->height);
                    } else {
                        LOGE("Invalid crop area: crop %dx%d at (%d,%d), input %dx%d",
                             crop_width, crop_height, crop_x, crop_y, effective_width, effective_height);
                        ret = AVERROR(EINVAL);
                        goto end;
                    }
                } else {
                    LOGE("Failed to parse crop dimensions from filter: %s", vf_filter_desc);
                    ret = AVERROR(EINVAL);
                    goto end;
                }
                
                // 인코더와 옵션 연결
                if ((ret = avcodec_open2(enc_ctx, encoder, &codec_options)) < 0) { 
                    char errbuf[256];
                    av_strerror(ret, errbuf, sizeof(errbuf));
                    LOGE("Failed to open encoder '%s': %s", 
                        video_codec_name ? video_codec_name : "(null)", errbuf); 
                    av_dict_free(&codec_options);
                    goto end; 
                }
                
                av_dict_free(&codec_options);
                
                // 인코더가 이미 열렸으므로 아래의 avcodec_open2 호출을 건너뛰기 위해 플래그 설정
                encoder = NULL;
            } else {
                // 다른 코덱의 경우 비트레이트 설정
                enc_ctx->bit_rate = 6000000;
                LOGI("Setting fixed encoder bitrate: %" PRId64, enc_ctx->bit_rate);
            }

            // 인코더를 필터 설정 전에 미리 열기 (h264_mediacodec은 이미 열려있으므로 건너뜀)
            if (encoder && (ret = avcodec_open2(enc_ctx, encoder, NULL)) < 0) { 
                char errbuf[256];
                av_strerror(ret, errbuf, sizeof(errbuf));
                LOGE("Failed to open encoder '%s' (profile: %d, flags: %d, global_quality: %d): %s", 
                     video_codec_name ? video_codec_name : "(null)", enc_ctx->profile, 
                     enc_ctx->flags, enc_ctx->global_quality, errbuf); 
                goto end; 
            }
            // 최종 파라미터를 출력 스트림에 미리 복사 (필터 후 업데이트 안 함)
            if ((ret = avcodec_parameters_from_context(out_stream->codecpar, enc_ctx)) < 0) {
                 LOGE("Failed to copy initial encoder parameters to output stream"); goto end;
            }
        } else if (current_in_codecpar->codec_type == AVMEDIA_TYPE_AUDIO && strcmp(audio_codec_name, "copy") == 0) {
            audio_stream_index = i;
            out_audio_stream_idx = current_out_idx++; 
            current_out_stream = avformat_new_stream(ofmt_ctx, NULL);
            if (!current_out_stream) { LOGE("Failed allocating output audio stream"); ret = AVERROR_UNKNOWN; goto end; }
            ret = avcodec_parameters_copy(current_out_stream->codecpar, current_in_codecpar);
            if (ret < 0) { LOGE("Failed to copy audio codec parameters"); goto end; }
            current_out_stream->codecpar->codec_tag = 0;
        } else {
            // 다른 스트림 무시
        }
    }
    av_dump_format(ofmt_ctx, 0, output_filename, 1);

    // 필터그래프 설정
    if (vf_filter_desc && strlen(vf_filter_desc) > 0) {
        LOGI("Initializing filter graph: %s", vf_filter_desc);
        filter_graph = avfilter_graph_alloc();
        if (!filter_graph) { /* ... */ goto end; }
        char args[512];
        const AVFilter *buffersrc = avfilter_get_by_name("buffer");
        snprintf(args, sizeof(args), "video_size=%dx%d:pix_fmt=%d:time_base=%d/%d:pixel_aspect=%d/%d",
                 dec_ctx->width, dec_ctx->height, dec_ctx->pix_fmt, in_video_stream->time_base.num, 
                 in_video_stream->time_base.den, dec_ctx->sample_aspect_ratio.num, dec_ctx->sample_aspect_ratio.den);
        if ((ret = avfilter_graph_create_filter(&buffersrc_ctx, buffersrc, "in", args, NULL, filter_graph)) < 0) { goto end_filter_cleanup; }
        const AVFilter *buffersink = avfilter_get_by_name("buffersink");
        if ((ret = avfilter_graph_create_filter(&buffersink_ctx, buffersink, "out", NULL, NULL, filter_graph)) < 0) { goto end_filter_cleanup; }
        
        // 출력(Sink) 필터 설정 시 인코더 픽셀 포맷 사용
        enum AVPixelFormat pix_fmts[] = { enc_ctx->pix_fmt, AV_PIX_FMT_NONE }; 
        if ((ret = av_opt_set_int_list(buffersink_ctx, "pix_fmts", pix_fmts, AV_PIX_FMT_NONE, AV_OPT_SEARCH_CHILDREN)) < 0) { 
             LOGE("Cannot set output pixel format for filter sink"); goto end_filter_cleanup; 
        }
        
        AVFilterInOut *outputs = avfilter_inout_alloc();
        AVFilterInOut *inputs = avfilter_inout_alloc();
        if (!outputs || !inputs) { /* ... */ goto end_filter_cleanup; }
        outputs->name = av_strdup("in"); outputs->filter_ctx = buffersrc_ctx; outputs->pad_idx = 0; outputs->next = NULL;
        inputs->name = av_strdup("out"); inputs->filter_ctx = buffersink_ctx; inputs->pad_idx = 0; inputs->next = NULL;
        
        if ((ret = avfilter_graph_parse_ptr(filter_graph, vf_filter_desc, &inputs, &outputs, NULL)) < 0) { /*...*/ goto end_filter_cleanup; }
        if ((ret = avfilter_graph_config(filter_graph, NULL)) < 0) { /*...*/ goto end_filter_cleanup; }
        avfilter_inout_free(&inputs); avfilter_inout_free(&outputs);
        LOGI("Filter graph configured successfully.");
    } else {
        LOGI("No filter graph needed.");
    }

    // 출력 파일 열기 및 헤더 쓰기
    if (!(ofmt_ctx->oformat->flags & AVFMT_NOFILE)) {
        if ((ret = avio_open(&ofmt_ctx->pb, output_filename, AVIO_FLAG_WRITE)) < 0) { goto end; }
    }
    if ((ret = avformat_write_header(ofmt_ctx, NULL)) < 0) { goto end; }

    // 프레임/패킷 처리 루프
    LOGI("Starting processing loop...");
    packet = av_packet_alloc();
    frame = av_frame_alloc();
    filt_frame = av_frame_alloc();
    if (!packet || !frame || !filt_frame) { /*...*/ goto end; }

    while (1) {
        ret = av_read_frame(ifmt_ctx, packet);
        if (ret == AVERROR_EOF) { 
            LOGI("Reached end of input file");
            ret = 0; 
            break; 
        }
        if (ret < 0) { 
            LOGE("Error reading frame: %s", av_err2str(ret));
            break; 
        }

        AVStream *current_in_stream = ifmt_ctx->streams[packet->stream_index];

        if (packet->stream_index == video_stream_index) {
            if (out_video_stream_idx < 0) { 
                av_packet_unref(packet); 
                continue; 
            }
            
            int decoded = decode_packet(dec_ctx, packet, frame);
            if (decoded < 0) {
                LOGE("Error decoding packet: %s", av_err2str(decoded));
                break;
            }
            
            if (decoded == 1) {
                AVFrame *frame_to_process = frame;
                if (filter_graph) {
                    int filtered = filter_frame(buffersrc_ctx, buffersink_ctx, frame, filt_frame);
                    if (filtered < 0) {
                        LOGE("Error filtering frame: %s", av_err2str(filtered));
                        break;
                    }
                    if (filtered == 1) { 
                        frame_to_process = filt_frame; 
                    } else { 
                        frame_to_process = NULL; 
                    }
                }
                
                if (frame_to_process) {
                    frame_to_process->pts = av_rescale_q_rnd(
                        packet->pts, 
                        current_in_stream->time_base,
                        enc_ctx->time_base,
                        AV_ROUND_NEAR_INF|AV_ROUND_PASS_MINMAX
                    );
                    
                    ret = encode_write_frame(ofmt_ctx, enc_ctx, frame_to_process, out_video_stream_idx);
                    if (ret < 0) {
                        LOGE("Error encoding/writing frame: %s", av_err2str(ret));
                        break;
                    }
                }
                
                if (frame_to_process == filt_frame) {
                    av_frame_unref(filt_frame);
                }
            }
            av_frame_unref(frame);
        } else if (packet->stream_index == audio_stream_index && out_audio_stream_idx >= 0) {
            AVStream *out_audio_stream = ofmt_ctx->streams[out_audio_stream_idx];
            av_packet_rescale_ts(packet, current_in_stream->time_base, out_audio_stream->time_base);
            packet->stream_index = out_audio_stream_idx;
            ret = av_interleaved_write_frame(ofmt_ctx, packet);
            if (ret < 0) { LOGE("Error muxing audio packet"); break; }
        }
        av_packet_unref(packet);
    }
    LOGI("Main processing loop finished.");

    // 플러싱
    LOGI("Flushing...");
    if (dec_ctx) {
        int decoded = 1;
        ret = decode_packet(dec_ctx, NULL, frame); // Send NULL packet
        while(ret >= 0 && decoded > 0) {
            AVFrame *frame_to_process = frame;
            if (filter_graph) {
                int filtered = filter_frame(buffersrc_ctx, buffersink_ctx, frame, filt_frame);
                if (filtered > 0) frame_to_process = filt_frame;
                else if (filtered < 0) { LOGE("Error flushing filter"); break; }
                else frame_to_process = NULL;
            }
            if (frame_to_process) {
                encode_write_frame(ofmt_ctx, enc_ctx, frame_to_process, out_video_stream_idx);
            }
            if (frame_to_process == filt_frame) av_frame_unref(filt_frame);
            av_frame_unref(frame);
            if (ret == AVERROR_EOF) break;
            ret = decode_packet(dec_ctx, NULL, frame); // 계속 받기 시도
            decoded = (ret > 0); // 프레임 받았는지 여부
        }
    }
    if (filter_graph) {
        int filtered = 1;
        ret = filter_frame(buffersrc_ctx, buffersink_ctx, NULL, filt_frame);
        while (ret >= 0 && filtered > 0) {
            encode_write_frame(ofmt_ctx, enc_ctx, filt_frame, out_video_stream_idx);
            av_frame_unref(filt_frame);
            ret = filter_frame(buffersrc_ctx, buffersink_ctx, NULL, filt_frame);
            filtered = (ret > 0);
        }
    }
    if (enc_ctx) {
        ret = encode_write_frame(ofmt_ctx, enc_ctx, NULL, out_video_stream_idx);
        while (ret == 0) {
            LOGI("Draining encoder...");
            ret = encode_write_frame(ofmt_ctx, enc_ctx, NULL, out_video_stream_idx);
            if (ret == AVERROR(EAGAIN)) { ret = 0; continue; } // EAGAIN이면 계속 시도
            if (ret == AVERROR_EOF || ret < 0) break; // EOF거나 에러면 종료
        }
    }
    LOGI("Flushing completed.");

    // 트레일러 작성
    ret = av_write_trailer(ofmt_ctx);
    if (ret < 0) LOGE("Error writing trailer"); else LOGI("Output trailer written.");

end_filter_cleanup: 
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

    if (ret < 0 && ret != AVERROR_EOF) { /* ... 에러 로그 ... */ }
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

/**
 * FFmpeg 명령어를 문자열로 받아 실행합니다.
 * command: 실행할 FFmpeg 명령어 문자열
 * 반환값: 성공 시 0, 실패 시 non-zero.
 */
int ffmpeg_execute_command_string(const char* command) {
    LOGI("Native ffmpeg_execute_command_string called with command: %s", command ? command : "(null)");
    
    if (!command || strlen(command) == 0) {
        LOGE("ffmpeg_execute_command_string: Command is NULL or empty!");
        return AVERROR(EINVAL);
    }

    // 명령어에 "ffmpeg" 접두어 추가 (필요한 경우)
    char full_command[4096];
    // 우리는 이미 ffmpeg 바이너리로 링크되어 있으므로 'ffmpeg'를 실행할 준비가 되어 있음
    if (strncmp(command, "ffmpeg ", 7) != 0) {
        // 명령어에 "ffmpeg" 접두어 추가
        snprintf(full_command, sizeof(full_command), "ffmpeg %s", command);
    } else {
        // 이미 "ffmpeg"가 포함된 경우 그대로 사용
        snprintf(full_command, sizeof(full_command), "%s", command);
    }
    
    LOGI("Executing system command: %s", full_command);
    
    // 시스템 명령어 실행
    int ret = system(full_command);
    
    if (ret != 0) {
        LOGE("ffmpeg command execution failed with system() return code: %d", ret);
    } else {
        LOGI("ffmpeg command execution succeeded");
    }
    
    return ret;
}

#ifdef __cplusplus
} // extern "C"
#endif
