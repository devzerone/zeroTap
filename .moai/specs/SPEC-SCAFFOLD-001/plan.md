# SPEC-SCAFFOLD-001: 구현 계획

## 작업 분해

### Task 1: macOS SwiftUI 프로젝트 스캐폴딩
- Swift Package Manager 프로젝트 생성 (Package.swift)
- MVVM 디렉토리 구조 생성
- 진입점 파일(placeholder) 작성
- XCTest 타겟 구성
- 빌드 검증

### Task 2: 모바일 웹 React 프로젝트 스캐폴딩
- Vite + React + TypeScript 프로젝트 초기화
- 필수 디렉토리 생성
- Zustand, lucide-react 의존성 설치
- 진입점 파일(placeholder) 작성
- 빌드 검증

### Task 3: 공유 프로토콜 명세 생성
- Shared/Protocol/ 디렉토리 생성
- messages.md 초안 작성
- events.md 초안 작성

### Task 4: 통합 빌드 검증
- macOS 앱 빌드 확인
- 모바일 웹 빌드 확인

## 기술 스펙

### macOS 앱
- **도구**: Swift Package Manager (Package.swift)
- **언어**: Swift 5.9+
- **UI**: SwiftUI (macOS 14+)
- **테스트**: XCTest
- **의존성**: 없음 (Apple 프레임워크만 사용)

### 모바일 웹
- **도구**: Vite 5.x
- **언어**: TypeScript 5.x
- **UI**: React 18.x
- **상태관리**: Zustand 4.x
- **아이콘**: lucide-react
- **패키지매니저**: pnpm

## 위험 분석

| 위험 | 확률 | 영향 | 대응 |
|------|------|------|------|
| Xcode 버전 호환성 | 낮음 | 중간 | Package.swift로 Xcode 프로젝트 대신 SPM 사용 |
| pnpm 설치 필요 | 중간 | 낮음 | 설치 가이드 제공 |

## MX 태그 계획

이 SPEC은 스캐폴딩만 생성하므로 @MX 태그 대상이 없습니다.
실제 비즈니스 로직 구현 SPEC에서 태그를 추가합니다.
