---
id: SPEC-SCAFFOLD-001
version: "1.0.0"
status: draft
created: "2026-04-01"
updated: "2026-04-01"
author: zerone
priority: high
issue_number: 0
---

# SPEC-SCAFFOLD-001: 기본 프로젝트 폴더구조 생성

## HISTORY

| 날짜 | 버전 | 변경 내용 | 작성자 |
|------|------|-----------|--------|
| 2026-04-01 | 1.0.0 | 최초 작성 | zerone |

---

## 개요

ZeroTap 프로젝트의 macOS 네이티브 앱(Swift/SwiftUI)과 모바일 웹(React SPA)에 대한 기본 폴더구조와 프로젝트 스캐폴딩을 생성합니다. 실제 비즈니스 로직은 포함하지 않으며, 빌드 가능한 최소 구조만 만듭니다.

---

## 요구사항

### REQ-001: macOS SwiftUI 프로젝트 생성

**Type**: Ubiquitous
**EARS**: The ZeroTap macOS 앱은 Xcode 프로젝트 구조를 가져야 한다.

**상세**:
- Swift Package Manager 기반 Xcode 프로젝트 생성
- macOS 14+ (Sonoma) deployment target
- MVVM 아키텍처 디렉토리 구조:
  - `ZeroTap/App/` - 앱 진입점
  - `ZeroTap/Views/` - SwiftUI 뷰
  - `ZeroTap/ViewModels/` - 뷰모델
  - `ZeroTap/Models/` - 데이터 모델
  - `ZeroTap/Services/` - 외부 연동 서비스
  - `ZeroTap/Protocol/` - WebSocket 메시지 타입
  - `ZeroTap/Resources/` - 에셋
- `ZeroTapTests/` - XCTest 타겟

### REQ-002: 모바일 웹 React 프로젝트 생성

**Type**: Ubiquitous
**EARS**: The ZeroTapWeb 모바일 웹은 Vite + React + TypeScript 프로젝트 구조를 가져야 한다.

**상세**:
- Vite + React + TypeScript 프로젝트 생성 (ZeroTapWeb/)
- 필수 디렉토리:
  - `src/components/` - UI 컴포넌트
  - `src/hooks/` - 커스텀 훅
  - `src/stores/` - Zustand 상태 관리
  - `src/types/` - TypeScript 타입
  - `src/styles/` - 스타일
- pnpm 기반 패키지 관리
- Zustand, lucide-react 의존성 포함

### REQ-003: 공유 프로토콜 명세 디렉토리

**Type**: Ubiquitous
**EARS**: The Shared 디렉토리는 프로토콜 명세 문서를 포함해야 한다.

**상세**:
- `Shared/Protocol/` 디렉토리 생성
- `messages.md` - WebSocket 메시지 타입 명세 (초안)
- `events.md` - 이벤트 명세 (초안)

### REQ-004: 최소 빌드 검증

**Type**: State-driven
**EARS**: The 프로젝트가 생성된 후 각 프로젝트가 독립적으로 빌드되어야 한다.

**상세**:
- macOS 앱: `xcodebuild build` 성공
- 모바일 웹: `pnpm build` 성공
- 각 프로젝트의 진입점 파일에 빈 구조(placeholder) 구현

---

## 영향 범위

### 생성 파일

**macOS 앱 (ZeroTap/)**:
- `ZeroTap/Package.swift` - SPM 매니페스트
- `ZeroTap/Sources/ZeroTap/App/ZeroTapApp.swift` - @main 진입점
- `ZeroTap/Sources/ZeroTap/Views/ContentView.swift` - 메인 뷰
- `ZeroTap/Sources/ZeroTap/Models/Button.swift` - 버튼 모델 (Codable)
- `ZeroTap/Sources/ZeroTap/Models/Profile.swift` - 프로필 모델 (Codable)
- `ZeroTap/Sources/ZeroTap/Protocol/Messages.swift` - 메시지 타입
- `ZeroTap/Tests/ZeroTapTests/ZeroTapTests.swift` - 테스트 진입점

**모바일 웹 (ZeroTapWeb/)**:
- `ZeroTapWeb/package.json` - 패키지 설정
- `ZeroTapWeb/vite.config.ts` - Vite 설정
- `ZeroTapWeb/tsconfig.json` - TypeScript 설정
- `ZeroTapWeb/index.html` - HTML 진입점
- `ZeroTapWeb/src/main.tsx` - React 진입점
- `ZeroTapWeb/src/App.tsx` - 루트 컴포넌트
- `ZeroTapWeb/src/types/index.ts` - 공유 타입

**공유 (Shared/)**:
- `Shared/Protocol/messages.md` - 메시지 명세
- `Shared/Protocol/events.md` - 이벤트 명세

### 제약사항

- 외부 의존성 최소화 (macOS 앱은 Apple 프레임워크만 사용)
- 모든 Swift 모델은 `Codable, Sendable, Identifiable` 준수
- 모바일 웹은 React 18, Vite 5, TypeScript 5, Zustand 4 사용
