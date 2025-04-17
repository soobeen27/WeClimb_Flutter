cmake_minimum_required(VERSION 3.10) # Flutter 기본 CMake 버전 또는 더 높게

project(ffmpeg_bridge_project)

# 네이티브 브릿지 라이브러리 추가
# src/main/jni/ 디렉토리에 있는 C 파일을 컴파일하여 libffmpeg_bridge.so 생성
add_library( ffmpeg_bridge
             SHARED
             src/main/jni/ffmpeg_bridge.c )

# 프로젝트 내부에 복사한 FFmpeg 헤더 파일 경로 지정
target_include_directories( ffmpeg_bridge PRIVATE
                           ${CMAKE_SOURCE_DIR}/src/main/cpp/include 
                          )

# log 라이브러리 링크 (Android Logcat 사용)
find_library( log-lib
              log )

# --- 라이브러리 직접 경로 지정 ---
# .so 파일의 전체 경로를 직접 지정
set(JNI_LIBS_DIR ${CMAKE_SOURCE_DIR}/src/main/jniLibs/${ANDROID_ABI})

# find_library 호출들 삭제
# find_library( avformat-lib ... )
# find_library( avcodec-lib ... )
# find_library( avutil-lib ... )
# find_library( avfilter-lib ... )

# 찾은 라이브러리들을 링크 -> .so 파일 전체 경로 직접 사용
target_link_libraries( ffmpeg_bridge
                       ${log-lib}
                       # 각 .so 파일의 전체 경로를 직접 추가
                       ${JNI_LIBS_DIR}/libavformat.so
                       ${JNI_LIBS_DIR}/libavcodec.so
                       ${JNI_LIBS_DIR}/libavutil.so
                       ${JNI_LIBS_DIR}/libavfilter.so 
                       # --- 필요시 여기에 다른 .so 파일 경로 추가 ---
                       # 예: ${JNI_LIBS_DIR}/libswscale.so
                       #     ${JNI_LIBS_DIR}/libswresample.so
                       #     ${JNI_LIBS_DIR}/libavdevice.so
                      )
# --------------------------------

# 찾은 라이브러리들을 링크
target_link_libraries( ffmpeg_bridge
                       ${log-lib}
                       ${avformat-lib}
                       ${avcodec-lib}
                       ${avutil-lib}
                       ${avfilter-lib} # <-- avfilter-lib 링크 추가
                       # find_library로 찾은 다른 라이브러리 변수 추가
                      )
# ------------------------------------ 