# 프로젝트 가이드

## 이 문서의 목적
이 가이드는 개발자들이 프로젝트를 쉽게 이해하고 기여할 수 있도록 안내합니다. 주요 기능, 구현 패턴, 코드 규칙 등을 포함합니다.

## 시작하기

### 개발 환경 설정
1. Flutter SDK 설치 (3.7.0 이상)
2. Android Studio 또는 VS Code 설치
3. 필요한 의존성 설치: `flutter pub get`
4. 에뮬레이터 또는 실제 기기 연결
5. 애플리케이션 실행: `flutter run`

### 브랜치 관리
- `main`: 안정된 릴리스 버전
- `develop`: 개발 중인 기능 통합
- `feature/`: 새로운 기능 개발
- `bugfix/`: 버그 수정
- `release/`: 출시 준비

## 코드 작성 가이드

### 코드 스타일
- [Flutter 공식 스타일 가이드](https://dart.dev/guides/language/effective-dart/style) 준수
- 클래스, 메서드, 변수 이름에 의미 있는 명명 사용
- 충분한 주석 작성 (특히 복잡한 로직의 경우)

### 아키텍처 패턴
- **MVVM (Model-View-ViewModel)**: 
  - **Model**: 비즈니스 로직 및 데이터 처리 (`domain`, `data` 계층)
  - **View**: UI 요소 (`presentation` 계층)
  - **ViewModel**: 뷰와 모델 사이의 중재자 (`presentation/pages/(page)/viewmodel`)

### 폴더 구조 준수
- 새로운 파일은 정해진 폴더 구조에 맞게 생성
- 기능별로 적절한 계층에 코드 배치
- 관련 코드는 함께 그룹화

## 기능 개발 프로세스

### 새로운 기능 추가
1. 이슈 또는 기능 요청 확인
2. 개발 브랜치 생성 (`feature/기능명`)
3. 기능 구현 및 테스트
4. 코드 리뷰 요청
5. 승인 후 `develop` 브랜치에 병합

### 버그 수정
1. 버그 재현 및 이슈 확인
2. 버그 수정 브랜치 생성 (`bugfix/버그설명`)
3. 수정 구현 및 테스트
4. 코드 리뷰 요청
5. 승인 후 해당 브랜치에 병합

## 테스트 전략

### 단위 테스트
- 비즈니스 로직, 유틸리티 함수, 리포지토리 등 테스트
- `test/` 디렉토리에 해당 테스트 파일 작성
- 테스트 실행: `flutter test`

### 위젯 테스트
- UI 컴포넌트 및 상호작용 테스트
- 가능한 경우 모든 주요 위젯에 대한 테스트 작성
- 테스트 실행: `flutter test widget_test.dart`

### 통합 테스트
- 여러 컴포넌트 간의 상호작용 테스트
- E2E 테스트를 통한 사용자 시나리오 검증
- 테스트 실행: `flutter test integration_test/`

## 빌드 및 배포

### 안드로이드 빌드
```bash
flutter build apk --release
```
또는 앱 번들 생성
```bash
flutter build appbundle --release
```

### iOS 빌드
```bash
flutter build ios --release
```
이후 Xcode를 통해 Archive 및 배포

## 추가 자료

### 문서
- [Flutter 공식 문서](https://flutter.dev/docs)
- [Dart 언어 가이드](https://dart.dev/guides)
- [프로젝트 구조 문서](PROJECT_STRUCTURE.md)
- [코드 참조 및 예시](CODE_REFERENCES.md)
- [작업 목록 및 기능 제안](TODO_AND_FEATURES.md)

### 연락처
- 프로젝트 관리자: 이메일 또는 연락처 정보
- 기술 리드: 이메일 또는 연락처 정보

## 코드 리뷰 체크리스트

- [ ] 코드가 프로젝트 스타일 가이드를 준수하는가?
- [ ] 적절한 테스트가 작성되었는가?
- [ ] 코드가 최적화되어 있는가?
- [ ] 적절한 에러 처리가 있는가?
- [ ] 코드가 중복되지 않고 재사용 가능한가?
- [ ] 주석이 명확하고 충분한가?
- [ ] UI가 디자인 가이드라인을 준수하는가?
- [ ] 모든 문자열이 다국어 지원을 위해 준비되어 있는가?

## 자주 묻는 질문 (FAQ)

### Q: FFmpeg 통합 관련 문제가 있을 때 어떻게 해야 하나요?
A: `android/app/src/main/jni/` 경로에 있는 네이티브 코드와 `CMakeLists.txt` 파일을 확인하세요. 또한 필요한 라이브러리가 `android/app/src/main/jniLibs/`에 있는지 확인하세요.

### Q: 카메라 모듈이 일부 기기에서 작동하지 않아요.
A: 최신 버전의 camera 플러그인이 있는지 확인하고, 해당 기기에서 필요한 권한이 제대로 설정되어 있는지 확인하세요. 기기별 호환성 이슈는 이슈 트래커에 기록해주세요. 