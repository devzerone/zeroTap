# SPEC-WS-001: 구현 계획

## 아키텍처

```
┌──────────────────────────────────────────────────┐
│                  WebSocketServer                  │
│                   (Actor)                         │
│                                                  │
│  ┌─────────────┐  ┌─────────────┐               │
│  │ NWListener   │  │ Bonjour     │               │
│  │ (TCP/WS)     │  │ Service     │               │
│  └──────┬───────┘  └─────────────┘               │
│         │                                        │
│    새 연결 수락                                   │
│         │                                        │
│  ┌──────▼───────┐  ┌─────────────┐               │
│  │ Client       │  │ Client      │  ... (max 5)  │
│  │ Connection 1 │  │ Connection 2│               │
│  └──────────────┘  └─────────────┘               │
│                                                  │
│  Combine Publishers:                             │
│  - messageReceived: PassthroughSubject<Message>  │
│  - clientConnected: PassthroughSubject<UUID>     │
│  - clientDisconnected: PassthroughSubject<UUID>  │
│  - serverStateChanged: @Published ConnectionState│
└──────────────────────────────────────────────────┘
```

## 작업 분해

### Task 1: ClientConnection 구현
- `NWConnection` 래핑
- WebSocket 프레임 읽기/쓰기
- heartbeat 타임아웃 관리
- 연결 상태 추적

### Task 2: WebSocketServer 구현
- `NWListener` 생성 및 WebSocket 프로토콜 지원
- Bonjour 서비스 등록 (`_zerotap._tcp`)
- 클라이언트 목록 관리 (최대 5개)
- 메시지 라우팅 (수신 → PassthroughSubject 방출)
- 브로드캐스트 및 개별 전송
- 포트 충돌 시 자동 포트 변경

### Task 3: 메시지 프로토콜 개선
- `Message.payload` 타입 검토 (필요시 확장)
- 수신 메시지 디코딩 에러 처리
- 송신 메시지 인코딩

### Task 4: 단위 테스트
- 메시지 인코딩/디코딩 테스트
- 서버 시작/중지 상태 전이 테스트
- 클라이언트 연결/해제 시뮬레이션
- 다중 클라이언트 메시지 라우팅 테스트

## 기술 스펙

### Network.framework WebSocket 핸드셰이크

```swift
// NWListener 생성
let parameters = NWParameters.tcp
let wsOptions = NWProtocolWebSocket.Options()
parameters.defaultProtocolStack.applicationProtocols.insert(wsOptions, at: 0)

// Bonjour 등록
let listener = try NWListener(using: parameters, on: NWEndpoint.Port(rawValue: port)!)
listener.service = NWListener.Service(
    name: "ZeroTap - \(Host.current().localizedName ?? "Mac")",
    type: "_zerotap._tcp",
    domain: "local."
)
```

### 메시지 송수신 패턴

```swift
// 수신: WebSocket 프레임 → JSON → Message
func receiveMessage(on connection: NWConnection) {
    connection.receiveMessage { [weak self] content, context, isComplete, error in
        guard let content else { return }
        let message = try? JSONDecoder().decode(Message.self, from: content)
        self?.messageReceived.send(message)
    }
}

// 송신: Message → JSON → WebSocket 프레임
func send(_ message: Message, to connection: NWConnection) {
    let data = try? JSONEncoder().encode(message)
    let metadata = NWProtocolWebSocket.Metadata(opcode: .text)
    let context = NWConnection.ContentContext(identifier: "msg", metadata: [metadata])
    connection.send(content: data, contentContext: context, isComplete: true)
}
```

## MX 태그 계획

| 파일 | 타겟 | 태그 |
|------|------|------|
| WebSocketServer.swift | start/stop 메서드 | @MX:ANCHOR (서버 수명주기 핵심) |
| WebSocketServer.swift | 최대 연결 수 상수 | @MX:NOTE |
| ClientConnection.swift | heartbeat 타임아웃 | @MX:NOTE |

## 위험 분석

| 위험 | 확률 | 영향 | 대응 |
|------|------|------|------|
| Network.framework WebSocket API 복잡도 | 중간 | 중간 | Apple 공식 샘플 코드 참조, 단순 래핑 |
| 포트 충돌 | 낮음 | 낮음 | 자동 포트 변경 로직 |
| heartbeat 구현 | 낮음 | 낮음 | NWConnection 상태 콜백 활용 |
