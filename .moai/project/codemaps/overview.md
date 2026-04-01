# ZeroTap - 아키텍처 개요

## 프로젝트 비전

ZeroTap은 macOS 네이티브 앱(Swift/SwiftUI)과 모바일 웹(React SPA)에서 동작하는 소프트웨어 기반 스트림덱입니다.

## 아키텍처 목표

- **네이티브 성능**: Swift/SwiftUI로 macOS 최고 성능 보장 (시작 0.5초, 메모리 50MB)
- **크로스 플랫폼**: macOS 네이티브 앱 + 모바일 웹(React) 동시 지원
- **실시간 동기화**: LAN 내 Network.framework 기반 WebSocket으로 초저지연 통신
- **확장성**: 외부 앱(OBS, Spotify 등) 연동 서비스 아키텍처
- **단순성**: MVP 범위 내 최소 기능으로 빠른 출시

## 시스템 경계

```
┌─────────────────────┐     WebSocket (LAN)      ┌─────────────────┐
│   macOS 네이티브 앱   │◄───────────────────────►│   모바일 웹      │
│   (Swift/SwiftUI)   │                          │   (React SPA)   │
│                     │                          │                 │
│  - Network.framework│                          │  - WebSocket API│
│  - SwiftUI UI       │                          │  - React 컴포넌트│
│  - OBS 연동 서비스   │                          │  - 터치 최적화   │
│  - MediaPlayer 제어  │                          │                 │
│  - Bonjour 자동발견  │                          │                 │
└─────────────────────┘                          └─────────────────┘
        │
        │ Network.framework / API
        ▼
┌─────────────────┐
│   외부 앱        │
│  - OBS Studio   │
│  - Spotify      │
│  - 시스템 미디어  │
└─────────────────┘
```

## 아키텍처 패턴

- **macOS 앱**: MVVM (Model-View-ViewModel)
- **모바일 웹**: React 컴포넌트 + Zustand 상태 관리
- **통신**: Client-Server (WebSocket)
- **비동기**: Swift Concurrency (async/await, Actor)

## 핵심 설계 원칙

1. **네이티브 우선**: macOS에서 최고의 성능과 사용자 경험 제공
2. **프로토콜 명세 공유**: Swift Codable 타입과 TypeScript 타입이 동일한 JSON 스키마 사용
3. **단방향 데이터 흐름**: 상태 변경은 항상 macOS 앱 -> 모바일 웹 방향
4. **로컬 우선**: 인터넷 없이 LAN 내에서 완전 동작 (Bonjour 자동 발견)

## 상태

- 아키텍처 설계 완료 (Swift/SwiftUI 네이티브)
- 실제 코드 구현 전 (codemaps는 코드 구현 후 상세 생성 예정)
