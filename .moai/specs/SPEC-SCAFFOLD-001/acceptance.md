# SPEC-SCAFFOLD-001: 인수 기준

## AC-001: macOS 앱 빌드 성공

**Given** macOS 앱 프로젝트가 생성되어 있고
**When** `cd ZeroTap && swift build` 를 실행하면
**Then** 빌드가 에러 없이 성공해야 한다

## AC-002: macOS 앱 테스트 실행

**Given** macOS 앱 테스트 타겟이 구성되어 있고
**When** `cd ZeroTap && swift test` 를 실행하면
**Then** 테스트가 실행되고 (빈 테스트라도) 에러 없이 완료되어야 한다

## AC-003: 모바일 웹 빌드 성공

**Given** ZeroTapWeb 프로젝트에 의존성이 설치되어 있고
**When** `cd ZeroTapWeb && pnpm build` 를 실행하면
**Then** Vite 빌드가 에러 없이 성공하고 dist/ 디렉토리가 생성되어야 한다

## AC-004: 디렉토리 구조 일치

**Given** 프로젝트 스캐폴딩이 완료되고
**When** 프로젝트 루트의 디렉토리 구조를 확인하면
**Then** 다음이 존재해야 한다:
- `ZeroTap/Package.swift`
- `ZeroTap/Sources/ZeroTap/App/ZeroTapApp.swift`
- `ZeroTap/Sources/ZeroTap/Views/ContentView.swift`
- `ZeroTap/Sources/ZeroTap/Models/Button.swift`
- `ZeroTap/Sources/ZeroTap/Models/Profile.swift`
- `ZeroTap/Sources/ZeroTap/Protocol/Messages.swift`
- `ZeroTap/Tests/ZeroTapTests/ZeroTapTests.swift`
- `ZeroTapWeb/package.json`
- `ZeroTapWeb/src/main.tsx`
- `ZeroTapWeb/src/App.tsx`
- `ZeroTapWeb/src/types/index.ts`
- `Shared/Protocol/messages.md`
- `Shared/Protocol/events.md`

## AC-005: Swift 모델 Codable 준수

**Given** Button.swift와 Profile.swift 모델이 생성되어 있고
**When** 모델 타입을 확인하면
**Then** 모든 모델이 `Codable`, `Sendable`, `Identifiable` 프로토콜을 준수해야 한다

## 엣지 케이스

- Xcode 없는 환경에서 `swift build` 가능해야 함 (SPM 기반)
- Node.js/pnpm 없는 환경에서 ZeroTapWeb 빌드 실패는 허용 (설치 가이드 필요)
