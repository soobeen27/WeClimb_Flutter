cmake_minimum_required(VERSION 3.10) # Flutter 기본 CMake 버전 또는 더 높게

project(ffmpeg_bridge_project)

# 네이티브 브릿지 라이브러리 추가
# src/main/jni/ 디렉토리에 있는 C 파일을 컴파일하여 libffmpeg_bridge.so 생성
add_library( ffmpeg_bridge
             SHARED
             src/main/jni/ffmpeg_bridge.c )

# log 라이브러리 링크 (Android Logcat 사용)
find_library( log-lib
              log )

# 브릿지 라이브러리가 log 라이브러리를 사용하도록 링크
# FFmpeg 라이브러리 링크는 Gradle 의존성(aar)을 통해 처리될 것으로 기대하고 우선 생략.
# 만약 링크 에러 발생 시 주석 처리된 부분을 참고하여 수정 필요.
target_link_libraries( ffmpeg_bridge
                       ${log-lib}
                       # --- FFmpeg 라이브러리 링크 (필요시 추가) ---
                       # 예: ${CMAKE_SOURCE_DIR}/src/main/jniLibs/${ANDROID_ABI}/libavcodec.so 
                      ) 