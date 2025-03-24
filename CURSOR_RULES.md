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
        │   ├── entities/           # 비즈니스 로직의 핵심 엔티티
        │   │   ├── attempt.dart     # 시도 기록 엔티티
        │   │   ├── boulder_problem.dart  # 볼더링 문제 엔티티
        │   │   ├── climbing_session.dart # 등반 세션 엔티티
        │   │   └── climb_record.dart     # 등반 기록 엔티티 
        │   │
        │   └── repositories/       # 레포지토리 인터페이스 
        │       └── climb_record_repository.dart
        │
        ├── data/
        │   ├── datasources/        # 데이터 소스 구현
        │   │   ├── camera_service.dart    
        │   │   ├── gallery_service.dart   
        │   │   ├── permission_service.dart
        │   │   └── session_storage_service.dart
        │   │
        │   ├── dtos/              # Data Transfer Objects
        │   │   └── climb_record_dto.dart
        │   │
        │   └── repositories/      # 레포지토리 구현 (추가)
        │       └── climb_record_repository_impl.dart
        │
        ├── presentation/
        │   ├── pages/            
        │   │   ├── camera_screen.dart
        │   │   ├── climbing_history_screen.dart
        │   │   ├── climbing_summary_screen.dart
        │   │   ├── problem_detail_screen.dart
        │   │   ├── problem_list_screen.dart
        │   │   └── video_preview_screen.dart
        │   │
        │   ├── viewmodels/       
        │   │   ├── camera_view_model.dart
        │   │   ├── problem_list_view_model.dart
        │   │   ├── video_player_view_model.dart
        │   │   └── climbing_history_view_model.dart 
        │   │
        │   └── widgets/          
        │       ├── camera_preview_widget.dart
        │       ├── dialogs.dart
        │       └── filter_buttons.dart
        │
        └── utils/                
            └── format_utils.dart

        각 디렉토리의 역할:
        1. core: 앱의 핵심 상수와 설정을 관리
        2. domain: 비즈니스 로직의 핵심 엔티티와 규칙을 정의
        3. data: 외부 데이터 소스와의 통신을 담당
        4. presentation: UI 관련 코드를 MVVM 패턴에 따라 구성
        5. utils: 앱 전반에서 사용되는 유틸리티 함수들을 포함
    </FOLDER_STRUCTURE>
</CURSOR_RULES> 