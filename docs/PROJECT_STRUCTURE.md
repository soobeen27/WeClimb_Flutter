# 카메라 연습 프로젝트 구조

## 프로젝트 개요
이 프로젝트는 클라이밍 관련 비디오 촬영 및 처리 애플리케이션입니다. 카메라 기능, 비디오 프로세싱, 사용자 인터페이스 등을 구현합니다.

## 디렉토리 구조
```
lib/
├── core/                  # 앱 전반에서 사용되는 상수 및 설정
│   └── constants/         # 앱 상수 정의
│
├── domain/                # 비즈니스 로직 및 규칙
│   ├── entity/            # 비즈니스 엔티티 모델
│   ├── repository/        # 레포지토리 인터페이스
│   └── usecase/           # 유스케이스 구현
│
├── data/                  # 데이터 관련 구현
│   ├── datasources/       # 데이터 소스 구현
│   ├── repositoryImpl/    # 레포지토리 구현체
│   └── dto/               # 데이터 전송 객체
│
├── presentation/          # UI 관련 코드
│   ├── pages/             # 화면 구현
│   │   └── (page)/        # 각 페이지 구현
│   │       └── widgets/   # 페이지별 위젯
│   └── widgets/           # 공통 UI 컴포넌트
│
├── utils/                 # 유틸리티 기능
│
└── ffmpeg_integration/    # FFmpeg 관련 통합 코드
```

## 주요 기능 및 구성 요소

### 1. 카메라 기능
- **데이터 소스**: `data/data_source/camera/camera_datasource.dart`
  - 카메라 초기화, 컨트롤러 접근, 비율 변경, 미리보기 제어
  - 녹화 기능 (시작/중지), 썸네일 생성

### 2. 비디오 처리
- **인터페이스**: `ffmpeg_integration/video_processor.dart`
  - 비디오 크롭, 썸네일 생성 기능
  - 다양한 비디오 처리 옵션 제공
- **구현**: `data/repository_impl/video/video_processor_repository_impl.dart`
  - 비디오 처리 리포지토리 구현

### 3. UI 컴포넌트
- **페이지**: 
  - 홈 페이지: `presentation/pages/home_page/home_page.dart`
  - 카메라 스크린: `presentation/pages/camera_page/camera_screen.dart`
  - 로그인 페이지: `presentation/pages/onboarding_page/login_page/login_page.dart`
  - 사용자 페이지: `presentation/pages/user_page/user_page.dart`
  - 클라이밍장 검색: `presentation/pages/gym_search_page/gym_search_page.dart`

### 4. 유틸리티
- **포맷 유틸**: `utils/format_utils.dart`
  - 시간 포맷, 문제 정보 포맷 등 기능 제공

### 5. 상수
- **앱 상수**: `core/constants/app_constants.dart`
  - 앱 전반에서 사용되는 상수 정의

## 주요 파일 및 기능 정리

### 핵심 파일
| 파일 경로 | 주요 기능 |
|----------|----------|
| `main.dart` | 앱 시작점, Firebase 초기화, 카메라 초기화 |
| `ffmpeg_integration/video_processor.dart` | 비디오 처리 인터페이스 |
| `data/data_source/camera/camera_datasource.dart` | 카메라 기능 인터페이스 |
| `utils/format_utils.dart` | 포맷 변환 유틸리티 |

### 네이티브 코드 통합
- **Android**: 
  - `android/app/CMakeLists.txt` - FFmpeg 라이브러리 통합
  - `android/app/src/main/AndroidManifest.xml` - 카메라 권한 설정

## 의존성 목록
- Firebase (auth, core, firestore, storage)
- 상태 관리: flutter_riverpod
- 미디어: camera, video_player, video_thumbnail
- UI: flutter_svg, carousel_slider
- 유틸리티: path_provider, shared_preferences, url_launcher

## 주요 기능별 코드 흐름

### 1. 카메라 초기화 및 사용
1. `main.dart`에서 카메라 초기화
2. `CameraDataSource` 인터페이스를 통한 카메라 접근
3. `presentation/pages/camera_page/camera_screen.dart`에서 카메라 UI 구현

### 2. 비디오 처리 흐름
1. 카메라로 비디오 녹화
2. `VideoProcessor` 인터페이스를 통한 비디오 처리
3. 처리된 비디오 저장 및 표시

### 3. 사용자 인증 흐름
1. `presentation/pages/onboarding_page/login_page/login_page.dart`에서 로그인 UI
2. Firebase 인증 서비스를 통한 사용자 인증
3. 인증 후 홈 화면으로 이동

## 확장 및 업데이트 계획
- [ ] 추가 비디오 처리 기능 구현
- [ ] UI 개선 및 사용자 경험 향상
- [ ] 성능 최적화
- [ ] 새로운 기능 추가 계획 