<?xml version="1.0" encoding="UTF-8"?>
<CURSOR_RULES>
    <ARCHITECTURE>
        Clean Architecture + MVVM pattern with Riverpod
        - core: constants
        - domain: entity, repository, use case
        - data: DTO, data source, repository Implementation
        - presentation: page, widget
    </ARCHITECTURE>

    <STATE_MANAGEMENT>
        In Riverpod, prioritize using Notifier Provider
    </STATE_MANAGEMENT>

    <CODE_QUALITY>
        Write code with high reusability
    </CODE_QUALITY>

    <CRITICAL_FILES>
        Before modifying critical files (pubspec.yaml, project configurations, etc.):
        1. Must explain the purpose of changes
        2. Must describe how to implement the changes
        3. Must ask for confirmation before proceeding
        4. NEVER modify Firebase package versions (firebase_core, firebase_auth, cloud_firestore, firebse_storage)
    </CRITICAL_FILES>

    <FOLDER_STRUCTURE>
        lib/
        ├── core/
        │   └── constants/           # 앱 전반에서 사용되는 상수 정의
        │       ├── app_constants.dart
        │       └── color_constants.dart
        │
        ├── domain/
        │   └── entities/           # 비즈니스 로직의 핵심 엔티티
        │       ├── attempt.dart     # 시도 기록 엔티티
        │       ├── boulder_problem.dart  # 볼더링 문제 엔티티
        │       └── climbing_session.dart # 등반 세션 엔티티
        │
        ├── data/
        │   └── datasources/        # 데이터 소스 구현
        │       ├── camera_service.dart    # 카메라 관련 기능
        │       ├── gallery_service.dart   # 갤러리 접근 및 관리
        │       ├── permission_service.dart # 권한 관리
        │       └── session_storage_service.dart # 세션 저장소
        │
        ├── presentation/
        │   ├── pages/             # 화면 UI 구현
        │   │   ├── camera_screen.dart
        │   │   ├── climbing_history_screen.dart
        │   │   ├── climbing_summary_screen.dart
        │   │   ├── problem_detail_screen.dart
        │   │   ├── problem_list_screen.dart
        │   │   └── video_preview_screen.dart
        │   │
        │   ├── viewmodels/        # MVVM 패턴의 ViewModel
        │   │   ├── camera_view_model.dart
        │   │   ├── problem_list_view_model.dart
        │   │   └── video_player_view_model.dart
        │   │
        │   └── widgets/           # 재사용 가능한 UI 컴포넌트
        │       ├── camera_preview_widget.dart
        │       ├── dialogs.dart
        │       └── filter_buttons.dart
        │
        └── utils/                 # 유틸리티 함수들
            └── format_utils.dart

        각 디렉토리의 역할:
        1. core: 앱의 핵심 상수와 설정을 관리
        2. domain: 비즈니스 로직의 핵심 엔티티와 규칙을 정의
        3. data: 외부 데이터 소스와의 통신을 담당
        4. presentation: UI 관련 코드를 MVVM 패턴에 따라 구성
        5. utils: 앱 전반에서 사용되는 유틸리티 함수들을 포함
    </FOLDER_STRUCTURE>
</CURSOR_RULES> 