---
id: SPEC-WS-001
version: "1.0.0"
status: draft
created: "2026-04-01"
updated: "2026-04-01"
author: zerone
priority: high
issue_number: 0
---

# SPEC-WS-001: Network.framework 기반 WebSocket 서버

## HISTORY

| 날짜 | 버전 | 변경 내용 | 작성자 |
|------|------|-----------|--------|
| 2026-04-01 | 1.0.0 | 최초 작성 | zerone |

---

## 개요

macOS 네이티브 앱에서 Network.framework(NWListener/NWConnection)를 사용하여 LAN 내 WebSocket 서버를 구현합니다. 모바일 웹 클라이언트의 연결·해제·메시지 송수신을 처리하고, Bonjour(mDNS)로 자동 발견 서비스를 제공합니다.

---

## 요구사항

### REQ-001: WebSocket 서버 시작/중지

**Type**: Event-driven
**EARS**: When 사용자가 앱을 시작하면, 시스템은 LAN 내에서 WebSocket 서버를 시작해야 한다.

**상세**:
- `NWListener`를 사용해 TCP 기반 WebSocket 서버 생성
- 기본 포트: 9000 (설정 가능)
- `ws://` 프로토콜 사용 (LAN 전용, MVP에서는 WSS 불필요)
- 서버 시작 시 Bonjour 서비스 `_zerotap._tcp` 등록
- 서버 중지 시 모든 클라이언트 연결 해제 및 Bonjour 등록 해제
- 서버 상태 변경을 Combine 퍼블리셔로 통지

### REQ-002: 클라이언트 연결 관리

**Type**: Event-driven
**EARS**: When 모바일 클라이언트가 WebSocket 연결을 요청하면, 시스템은 연결을 수락하고 고유 클라이언트 ID를 할당해야 한다.

**상세**:
- 다중 클라이언트 동시 연결 지원 (최대 5개)
- 연결 수락 시 `connection:ack` 메시지 전송
- 클라이언트로부터 `connection:hello` 수신 시 클라이언트 정보 저장
- 연결 해제 시 클라이언트 리소스 정리
- 비정상 연결 해제 감지 (heartbeat timeout: 30초)
- 클라이언트 연결/해제 이벤트를 Combine 퍼블리셔로 통지

### REQ-003: 메시지 송수신

**Type**: Ubiquitous
**EARS**: The 시스템은 JSON 형식의 메시지를 송수신해야 한다.

**상세**:
- 수신: WebSocket 프레임을 JSON으로 디코딩 → `ClientMessageType`별 라우팅
- 송신: `ServerMessageType` → JSON 인코딩 → WebSocket 프레임 전송
- 모든 수신 메시지에 대해 `Message` 구조체로 디코딩 (기존 `Protocol/Messages.swift` 타입 사용)
- 디코딩 실패 시 에러 로그 출력 (연결은 유지)
- 수신 메시지를 `PassthroughSubject<Message, Never>`로 방출
- 특정 클라이언트 또는 전체 클라이언트에게 메시지 브로드캐스트

### REQ-004: Bonjour 자동 발견

**Type**: State-driven
**EARS**: While 서버가 실행 중이면, 시스템은 Bonjour 서비스를 통해 LAN 내에서 자동 발견 가능해야 한다.

**상세**:
- NWListener의 `service` 옵션으로 Bonjour 등록
- 서비스 타입: `_zerotap._tcp`
- 서비스 이름: "ZeroTap - {macOS 사용자 이름}"
- 서버 중지 시 Bonjour 서비스 자동 해제

### REQ-005: 서버 상태 관리

**Type**: Ubiquitous
**EARS**: The 시스템은 서버 상태를 `ConnectionState` 열거형으로 관리해야 한다.

**상세**:
- 상태: `disconnected`, `connecting`, `connected`, `error`
- `@Published` 속성으로 SwiftUI 뷰에 자동 반영
- 에러 발생 시 에러 메시지 포함
- 서버 포트 충돌 시 자동으로 다음 포트(9001, 9002...) 시도

---

## 영향 범위

### 생성 파일

| 파일 | 설명 |
|------|------|
| `Sources/ZeroTap/Services/WebSocketServer.swift` | WebSocket 서버 핵심 구현 (NWListener 기반) |
| `Sources/ZeroTap/Services/ClientConnection.swift` | 개별 클라이언트 연결 관리 |
| `Tests/ZeroTapTests/Services/WebSocketServerTests.swift` | 서버 단위 테스트 |
| `Tests/ZeroTapTests/Services/ClientConnectionTests.swift` | 클라이언트 연결 테스트 |
| `Tests/ZeroTapTests/Protocol/MessageCodingTests.swift` | 메시지 인코딩/디코딩 테스트 |

### 수정 파일

| 파일 | 변경 내용 |
|------|-----------|
| `Sources/ZeroTap/Protocol/Messages.swift` | payload 타입을 `[String: String]` → `[String: any Codable]`으로 확장 필요성 검토 |

### 제약사항

- 외부 의존성 없음 (Network.framework, Foundation만 사용)
- Actor 기반 스레드 안전 보장
- Swift Concurrency (async/await) 사용
- `sendable` 준수
- macOS 14+ (Sonoma) 대상

### 의존성

- 기존 `Protocol/Messages.swift`의 `Message`, `ConnectionState` 타입 사용
- Combine 프레임워크 (Publisher/PassthroughSubject)
