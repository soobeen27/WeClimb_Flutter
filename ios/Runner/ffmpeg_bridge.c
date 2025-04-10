#ifdef __cplusplus
extern "C" {
#endif

int ffmpeg_execute(/*... params ...*/) {
    // ... (로그 출력 및 변수 선언) ...

    // ... (파싱 및 필수 파라미터 체크) ...

    // ... (입력 열기 및 스트림/디코더 설정) ...
    AVStream *in_video_stream = ifmt_ctx->streams[video_stream_index];
    // ... (디코더 설정 완료) ...

    // --- 5. 출력 스트림 및 인코더 설정 --- 
    AVStream *out_stream = avformat_new_stream(ofmt_ctx, NULL);
    // ... 
    const AVCodec *encoder = avcodec_find_encoder_by_name(video_codec_name);
    // ... 
    enc_ctx = avcodec_alloc_context3(encoder);
    // ...

    // --- 인코더 파라미터 설정 --- 
    enc_ctx->height = dec_ctx->height; 
    enc_ctx->width = dec_ctx->width;   
    enc_ctx->sample_aspect_ratio = dec_ctx->sample_aspect_ratio; 
    enc_ctx->pix_fmt = AV_PIX_FMT_YUV420P; 
    if (dec_ctx->framerate.num > 0 && dec_ctx->framerate.den > 0) {
         enc_ctx->time_base = av_inv_q(dec_ctx->framerate);
    } else { enc_ctx->time_base = in_video_stream->time_base; } 
    out_stream->time_base = enc_ctx->time_base; 
    enc_ctx->gop_size = 12; 
    if (ofmt_ctx->oformat->flags & AVFMT_GLOBALHEADER) enc_ctx->flags |= AV_CODEC_FLAG_GLOBAL_HEADER;
    
    // --- 수정: 코덱별 옵션 설정 ---
    if (video_codec_name && strcmp(video_codec_name, "mpeg4") == 0) {
        enc_ctx->profile = FF_PROFILE_MPEG4_SIMPLE; 
        LOGI("Setting MPEG4 profile to Simple");
        
        // ******* 중요: qscale 옵션 사용을 위한 플래그 설정 *******
        enc_ctx->flags |= AV_CODEC_FLAG_QSCALE;
        LOGI("Setting AV_CODEC_FLAG_QSCALE for fixed quality mode");

        // qscale 값 직접 설정 (1-31 범위, 낮을수록 고품질)
        enc_ctx->global_quality = 10 * FF_QP2LAMBDA; // 품질 값 설정
        LOGI("Setting global_quality: %d", enc_ctx->global_quality);
        
        // mpeg4 특정 옵션 설정
        ret = av_opt_set(enc_ctx->priv_data, "qscale", "10", 0); 
        if (ret < 0) {
            char errbuf[256];
            av_strerror(ret, errbuf, sizeof(errbuf));
            LOGE("Failed to set qscale option: %s", errbuf);
        }
        ret = av_opt_set(enc_ctx->priv_data, "qmin", "2", 0); 
        if (ret < 0) {
            char errbuf[256];
            av_strerror(ret, errbuf, sizeof(errbuf));
            LOGE("Failed to set qmin option: %s", errbuf);
        }
        ret = av_opt_set(enc_ctx->priv_data, "qmax", "31", 0); 
        if (ret < 0) {
            char errbuf[256];
            av_strerror(ret, errbuf, sizeof(errbuf));
            LOGE("Failed to set qmax option: %s", errbuf);
        }
        // bit_rate는 qscale과 충돌하므로 설정 안 함
    } else {
        // 다른 코덱 (예: h264_videotoolbox) 비트레이트 설정
        enc_ctx->bit_rate = 6000000; 
        LOGI("Setting fixed encoder bitrate: %lld", enc_ctx->bit_rate);
    }
    
    // --- 인코더 열기 --- 
    if ((ret = avcodec_open2(enc_ctx, encoder, NULL)) < 0) { 
        char errbuf[256];
        av_strerror(ret, errbuf, sizeof(errbuf));
        LOGE("Failed to open encoder '%s' (profile: %d, flags: %d, global_quality: %d): %s", 
             video_codec_name ? video_codec_name : "(null)", enc_ctx->profile, 
             enc_ctx->flags, enc_ctx->global_quality, errbuf);
        goto end; 
    }
    // ... (이하 필터 설정 등) ...
}

// ... (ffprobe_execute, free_probe_output) ...

#ifdef __cplusplus
} // extern "C"
#endif 