<?xml version="1.0" encoding="UTF-8"?>

<CURSOR_RULES>
<ARCHITECTURE>
Clean Architecture + MVVM pattern with Riverpod - core: constants, dependency injection container(with riverpod) - domain: entity, repository, use case - data: DTO, data source, repository Implementation - presentation: page, widget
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
        │   └── constants/          # 앱 전반에서 사용되는 상수 정의
        │
        ├── domain/
        │   ├── entity/             # 비즈니스 로직의 핵심 엔티티
        │   ├── repository/         #레포지토리 추상체
        |   └── usecase/            #유스케이스 추상체 및 구현체
        |
        ├── data/
        │   ├── datasources/        # 데이터 소스 구현
        │   ├── repositoryImpl/     # 레포지토리 구현체
        │   └── dto/                # dto
        |
        ├── presentation/
        │   ├── pages/
        |   |   └── (page)/        # 화면 UI 구현 + ViewModel
        |   |       └── widgets/   # 해당 페이지 내에서 사용하는 위젯
        │   └── widgets/           # 재사용 가능한 UI 컴포넌트
        │
        └── utils/                 # 유틸리티 함수들

        각 디렉토리의 역할:
        1. core: 앱의 핵심 상수와 설정을 관리
        2. domain: 비즈니스 로직의 핵심 엔티티와 규칙을 정의
        3. data: 외부 데이터 소스와의 통신을 담당
        4. presentation: UI 관련 코드를 MVVM 패턴에 따라 구성
        5. utils: 앱 전반에서 사용되는 유틸리티 함수들을 포함
    </FOLDER_STRUCTURE>

</CURSOR_RULES>
