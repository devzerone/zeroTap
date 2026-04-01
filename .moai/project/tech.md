# ZeroTap - 기술 스택

## 기술 스택 개요

ZeroTap은 macOS 네이티브 앱(Swift/SwiftUI)과 모바일 웹 앱(React)을 개발하는 프로젝트입니다. macOS 앱은 Swift와 Apple 네이티브 프레임워크로 구현하여 최고의 성능과 시스템 통합을 제공하며, 모바일 웹은 React SPA로 브라우저에서 즉시 사용 가능합니다.

| 계층 | macOS 앱 기술 | 모바일 웹 기술 |
|------|--------------|----------------|
| 언어 | Swift 5.9+ | TypeScript 5.x |
| UI 프레임워크 | SwiftUI (macOS 14+ Sonoma) | React 18.x |
| 빌드 도구 | Xcode 15+ | Vite 5.x |
| 통신 | Network.framework (WebSocket) | 브라우저 WebSocket API |
| 상태 관리 | Combine + @Observable | Zustand 4.x |
| 패키지 매니저 | Swift Package Manager | pnpm 8.x+ |
| 테스트 | XCTest | Vitest |

---

## 기술 선택 이유

### Swift/SwiftUI

**선택 이유:**

- macOS 시스템 프레임워크(MediaPlayer, Network, Bonjour)에 직접 접근하여 외부 앱 제어와 네트워크 서비스를 네이티브 수준에서 구현 가능
- App Sandbox와 Hardened Runtime 등 macOS 보안 모델과 완벽하게 통합
- 50MB 이하 메모리 사용, 0.5초 이내 시작, 10MB 이하 설치 크기로 크리에이터 환경에 부하를 주지 않음
- SF Symbols 5,000개 이상의 아이콘을 버튼에 즉시 사용 가능
- SwiftUI의 선언형 패러다임으로 빠르고 일관된 macOS UI 개발
- Swift Concurrency(async/await, Actor)로 안전하고 효율적인 비동기 처리

**이전 기술(Electron) 대비 장점:**

- 메모리 사용량: 200MB+ (Electron) -> 50MB 이하 (SwiftUI)
- 앱 시작 속도: 3~5초 (Electron) -> 0.5초 이내 (SwiftUI)
- 설치 크기: 200MB+ (Electron) -> 10MB 이하 (SwiftUI)
- 시스템 통합: 간접(Node.js) -> 직접(네이티브 프레임워크)

### Network.framework

**선택 이유:**

- Apple의 최신 네트워킹 프레임워크로 WebSocket 서버를 네이티브 수준에서 구현 가능
- NWListener로 TCP/UDP 서버를 쉽게 생성하고 NWConnection으로 클라이언트를 관리
- Bonjour 서비스 타입 등록이 내장되어 있어 LAN 자동 발견과 통합이 용이
- 기존 BSD 소켓이나 C 기반 라이브러리 대비 Swift 친화적인 API
- 자동 재연결, 타임아웃, 에러 처리 등 네트워크 안정성 기능 내장

**대안 검토:**

- SwiftNIO: 고성능 서버 프레임워크지만 LAN 내 소규모 연결에는 과도한 복잡도
- URLSessionWebSocketTask: 클라이언트용으로 설계되어 서버 구현에 부적합
- Starscream/CocoaAsyncSocket: 서드파티 의존성을 최소화하기 위해 Apple 네이티브 프레임워크 우선 채택

### SwiftUI

**선택 이유:**

- macOS 14+ Sonoma에서 안정적이고 풍부한 UI 컴포넌트 제공
- @Observable 매크로와 SwiftUI 반응성으로 상태 관리가 간결
- SF Symbols와 Asset Catalog가 완벽하게 통합되어 아이콘 선택기 구현이 용이
- macOS 네이티브 컨트롤(사이드바, 툴바, 시트)을 자동으로 렌더링
- Preview 캔버스로 실시간 UI 개발 가능

### React (모바일 웹)

**선택 이유:**

- 모바일 브라우저에서 즉시 실행 가능한 SPA로 앱 설치가 필요 없음
- 컴포넌트 기반 아키텍처로 버튼 그리드, 상태 표시 등 UI 요소의 재사용성이 높음
- 훅(Hook) 패턴으로 WebSocket 연결, 상태 관리를 선언적으로 처리
- Vite의 빠른 개발 서버와 HMR로 모바일 웹 개발 생산성 향상

### Combine

**선택 이유:**

- Apple의 공식 반응형 프레임워크로 SwiftUI와 자연스럽게 통합
- @Published 속성 래퍼로 ViewModel의 상태 변경을 View에 자동 통지
- Publisher/Subscriber 패턴으로 WebSocket 메시지 스트림과 이벤트 스트림을 선언적으로 처리
- 외부 의존성 없이 Apple 생태계 내에서 반응형 프로그래밍 구현

---

## 개발 환경 요구사항

### 필수 요구사항

| 도구 | 버전 | 용도 |
|------|------|------|
| macOS | 14 Sonoma 이상 | SwiftUI 및 시스템 프레임워크 지원 |
| Xcode | 15 이상 | Swift 5.9+, SwiftUI, 빌드, 테스트 |
| Node.js | 18.x LTS 이상 | 모바일 웹 개발 환경 |
| pnpm | 8.x 이상 | 모바일 웹 패키지 매니저 |

### 권장 요구사항

| 도구 | 버전 | 용도 |
|------|------|------|
| Xcode | 16 이상 | 최신 SwiftUI 기능, 향상된 Preview |
| Safari / Chrome | 최신 | 모바일 웹 디버깅 |
| OBS Studio | 30.x 이상 | OBS 연동 테스트 (obs-websocket v5) |

### 개발 환경 설정

```bash
# 1. Xcode 설치 (Mac App Store 또는 Apple Developer)
# Xcode 15 이상 필요

# 2. Command Line Tools 설치
xcode-select --install

# 3. Node.js 설치 (nvm 사용 권장, 모바일 웹 개발용)
nvm install 18
nvm use 18

# 4. pnpm 설치 (모바일 웹 개발용)
npm install -g pnpm

# 5. 모바일 웹 의존성 설치
cd ZeroTapWeb
pnpm install

# 6. macOS 앱은 Xcode에서 프로젝트 열기
open ../ZeroTap/ZeroTap.xcodeproj

# 7. 모바일 웹 개발 서버 시작
pnpm dev
```

---

## 아키텍처 패턴

### MVVM (Model-View-ViewModel)

SwiftUI의 데이터 흐름에 최적화된 MVVM 패턴을 적용합니다.

| 구성요소 | 기술 | 역할 |
|----------|------|------|
| **Model** | Swift struct (Codable, Sendable) | 데이터 구조와 비즈니스 규칙 |
| **View** | SwiftUI View 프로토콜 | 선언형 UI, @StateObject/@ObservedObject로 ViewModel 관찰 |
| **ViewModel** | ObservableObject (Combine) | View와 Model 사이의 상태 관리, 비즈니스 로직 처리 |

### Repository Pattern (ProfileStore)

FileManager + Codable을 활용한 데이터 영속화 패턴입니다.

| 구성요소 | 기술 | 역할 |
|----------|------|------|
| **ProfileStore** | Actor | 프로필 데이터의 CRUD 연산, JSON 파일 I/O, 스레드 안전 보장 |
| **FileManager** | Apple Foundation | 앱 지원 디렉토리에 JSON 파일 저장 |
| **Codable** | Swift 표준 프로토콜 | Profile, Button 모델의 JSON 직렬화/역직렬화 |

### Observer Pattern (Combine)

상태 변경을 반응적으로 처리하는 패턴입니다.

| 구성요소 | 기술 | 역할 |
|----------|------|------|
| **@Published** | Combine | ViewModel 속성 변경 시 View에 자동 통지 |
| **PassthroughSubject** | Combine | WebSocket 메시지 수신 시 이벤트 방출 |
| **@StateObject** | SwiftUI | ViewModel의 생명주기를 View와 연결 |

### Client-Server (WebSocket)

macOS 앱이 서버, 모바일 웹이 클라이언트인 LAN 통신 패턴입니다.

| 구성요소 | 기술 | 역할 |
|----------|------|------|
| **WebSocketServer** | Network.framework (NWListener) | LAN 내 WebSocket 서버, 다중 클라이언트 관리 |
| **BonjourService** | NSNetService | mDNS로 LAN 자동 발견 서비스 등록 |
| **useWebSocket** | 브라우저 WebSocket API | 모바일 웹에서 macOS 앱으로 WebSocket 연결 |

---

## Swift Concurrency 적용

### async/await

네트워크 및 파일 I/O 작업에 async/await를 적용하여 콜백 지옥을 방지합니다.

- WebSocket 서버의 클라이언트 연결 처리: `func handleConnection(_ connection: NWConnection) async`
- OBS 연동 명령 전송: `func sendCommand(_ command: OBSCommand) async throws -> OBSResponse`
- 프로필 저장/로드: `func saveProfile(_ profile: Profile) async throws`

### Actor

공유 가변 상태의 스레드 안전을 보장하기 위해 Actor를 사용합니다.

- `actor WebSocketServer`: 다중 클라이언트 연결 목록의 스레드 안전 관리
- `actor ProfileStore`: 파일 I/O 작업의 직렬화 보장
- `actor OBSIntegration`: OBS 연결 상태의 스레드 안전 관리

### Sendable

네트워크를 통해 전송되는 모든 데이터 모델에 Sendable을 준수합니다.

- `struct Button: Codable, Sendable, Identifiable`
- `struct Profile: Codable, Sendable, Identifiable`
- `enum Action: Codable, Sendable`

---

## OBS 연동 기술

### obs-websocket 프로토콜 v5 Swift 구현

OBS Studio의 공식 WebSocket 프로토콜을 Swift로 직접 구현합니다.

| 구성요소 | 기술 | 설명 |
|----------|------|------|
| **OBSWebSocketClient** | Network.framework (NWConnection) | OBS에 WebSocket 클라이언트로 연결 |
| **메시지 인코딩** | JSONEncoder / JSONDecoder | obs-websocket v5 JSON 메시지 포맷 처리 |
| **인증** | SHA-256 (CryptoKit) | obs-websocket v5 챌린지-응답 인증 |
| **이벤트 수신** | async stream (AsyncStream) | OBS 이벤트(씬 전환, 녹화 상태 등)를 비동기 스트림으로 수신 |

**지원 명령:**

- 씬 전환: `SetCurrentProgramScene`
- 소스 토글: `SetSceneItemEnabled`
- 녹화 제어: `StartRecord`, `StopRecord`
- 스트림 제어: `StartStream`, `StopStream`
- 소스 속성: `SetInputVolume`, `SetInputMute`

---

## 보안

### macOS 앱 보안

| 항목 | 설명 |
|------|------|
| **App Sandbox** | macOS 앱 샌드박스 활성화. 파일 시스템 접근을 앱 컨테이너로 제한 |
| **Network Entitlements** | Incoming/Outgoing 네트워크 연결 권한 명시적 선언 |
| **Hardened Runtime** | macOS 보안 요구사항 충족. 코드 서명 필수 |
| **로컬 전용 통신** | WebSocket 서버는 localhost 또는 LAN IP에만 바인딩. 외부 인터넷 노출 없음 |
| **입력 검증** | 모든 수신 WebSocket 메시지에 대해 JSON 스키마 검증 수행 |

### 네트워크 보안

| 항목 | 설명 |
|------|------|
| **연결 제한** | 동일 LAN 내의 기기만 연결 가능 |
| **메시지 검증** | Codable 디코딩 실패 시 연결을 끊지 않고 에러 메시지 응답 |
| **HTTPS/WSS** | LAN 환경이므로 MVP에서는 선택적. v2에서 인증서 기반 WSS 도입 고려 |

---

## 핵심 프레임워크 및 의존성

### macOS 앱 (Apple 프레임워크)

| 프레임워크 | 용도 |
|-----------|------|
| **SwiftUI** | 전체 UI 구성. 버튼 편집기, 프로필 관리, 설정 화면 |
| **Network.framework** | WebSocket 서버 (NWListener/NWConnection). LAN 내 모바일 클라이언트 연결 관리 |
| **Combine** | 반응형 프로그래밍. ViewModel 상태 변경 통지, 이벤트 스트림 처리 |
| **MediaPlayer** | 시스템 미디어 제어. MPRemoteCommandCenter로 재생/일시정지, 볼륨 조절 |
| **Foundation** | FileManager (JSON 영속화), Codable (직렬화), JSONEncoder/JSONDecoder |
| **CryptoKit** | OBS WebSocket 인증. SHA-256 챌린지-응답 처리 |
| **Bonjour (NSNetService)** | LAN 자동 발견. mDNS 서비스 등록으로 모바일 웹에서 macOS 앱 자동 탐색 |
| **XCTest** | 단위 테스트, 통합 테스트 프레임워크 |
| **SF Symbols** | Apple 시스템 아이콘. 5,000개 이상의 아이콘을 버튼에 사용 |

**Swift Package Manager 의존성:**

최소한의 외부 의존성을 유지하며, 필요한 경우에만 SPM 패키지를 추가합니다.

| 패키지 | 용도 | 필요성 |
|--------|------|--------|
| (외부 의존성 최소화) | Apple 네이티브 프레임워크로 대부분의 기능을 구현 | 핵심 기능은 모두 Apple 프레임워크로 커버 가능 |

### 모바일 웹 (ZeroTapWeb)

| 패키지 | 버전 | 용도 |
|--------|------|------|
| `react` | 18.x | UI 라이브러리. 모바일 컨트롤 패드 UI를 컴포넌트 기반으로 구성 |
| `react-dom` | 18.x | React DOM 렌더러. React 컴포넌트를 모바일 브라우저 DOM에 마운트 |
| `zustand` | 4.x | 상태 관리. 모바일 앱의 버튼 상태, 연결 상태, 현재 프로필 등을 경량 스토어로 관리 |
| `lucide-react` | 최신 | 아이콘 라이브러리. 모바일 버튼에 표시할 아이콘 제공 |
| `vite` | 5.x | 빌드 도구. 모바일 웹의 개발 서버, HMR, 프로덕션 최적화 빌드 |
| `typescript` | 5.x | 타입 안전성. 프로토콜 명세를 기반으로 WebSocket 통신 코드의 타입 안전성 보장 |

---

## WebSocket 프로토콜 설계

### 메시지 형식

모든 WebSocket 메시지는 JSON 형식으로 송수신됩니다. macOS 앱(Swift Codable)과 모바일 웹(TypeScript) 양쪽에서 동일한 구조를 사용합니다.

```swift
// ZeroTap/ZeroTap/Protocol/Messages.swift

// 기본 메시지 구조
struct BaseMessage: Codable, Sendable {
    let type: String
    let payload: Payload
    let timestamp: TimeInterval
}

// 서버 -> 클라이언트 메시지
enum ServerMessage: Codable, Sendable {
    case profileSync(Profile)
    case profileUpdated(Profile)
    case buttonState(buttonId: String, state: ButtonState)
    case connectionAck(serverName: String, version: String)
}

// 클라이언트 -> 서버 메시지
enum ClientMessage: Codable, Sendable {
    case buttonPress(buttonId: String)
    case buttonRelease(buttonId: String)
    case profileSwitch(profileId: String)
    case connectionHello(clientName: String, version: String)
}
```

```typescript
// ZeroTapWeb/src/types/index.ts
// macOS 앱 Protocol/Messages.swift와 동일한 구조

interface BaseMessage {
    type: string;
    payload: unknown;
    timestamp: number;
}

type ServerMessage =
    | { type: 'profile:sync'; payload: Profile }
    | { type: 'profile:updated'; payload: Profile }
    | { type: 'button:state'; payload: { buttonId: string; state: ButtonState } }
    | { type: 'connection:ack'; payload: { serverName: string; version: string } };

type ClientMessage =
    | { type: 'button:press'; payload: { buttonId: string } }
    | { type: 'button:release'; payload: { buttonId: string } }
    | { type: 'profile:switch'; payload: { profileId: string } }
    | { type: 'connection:hello'; payload: { clientName: string; version: string } };
```

### 연결 수명 주기

```
1. 모바일 웹이 Bonjour 자동 발견으로 macOS 앱의 IP와 포트를 확인
2. 모바일 웹이 WebSocket 연결 요청
3. macOS 앱(Network.framework NWListener)이 연결 승인 (connection:ack)
4. 모바일 웹이 인사 메시지 전송 (connection:hello)
5. macOS 앱이 현재 프로필 데이터 전송 (profile:sync)
6. 이후 양방향 메시지 통신 (버튼 이벤트, 상태 업데이트)
7. 연결 끊김 시 macOS 앱이 리소스 정리
```

---

## 성능 목표

| 지표 | 목표값 | 측정 방법 |
|------|--------|----------|
| 앱 시작 속도 | 0.5초 이내 | 앱 아이콘 클릭 -> 메인 화면 표시까지의 시간 |
| 메모리 사용량 | 50MB 이하 | Activity Monitor에서 측정한 실제 메모리 사용량 |
| 앱 설치 크기 | 10MB 이하 | .app 번들 크기 |
| 버튼 입력 지연 | 100ms 이하 | 모바일 버튼 탭 -> macOS 외부 앱 반응까지의 시간 |
| WebSocket 메시지 전송 | 10ms 이하 | LAN 내 메시지 전송 지연 |
| 모바일 웹 초기 로딩 | 3초 이내 | First Contentful Paint 기준 |
| 프로필 동기화 | 500ms 이내 | 프로필 데이터 전체 전송 완료 시간 |
| WebSocket 연결 유지 | 99% 이상 | 1시간 이상 연결 안정성 |
