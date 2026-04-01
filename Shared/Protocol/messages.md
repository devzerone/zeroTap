# WebSocket 메시지 프로토콜 명세

ZeroTap macOS 앱과 모바일 웹 간의 통신 프로토콜입니다.

## 메시지 형식

모든 메시지는 JSON 형식으로 송수신됩니다.

```json
{
  "type": "message:type",
  "payload": { "key": "value" },
  "timestamp": 1712000000.0
}
```

## 서버 -> 클라이언트 (macOS -> 모바일)

### connection:ack

연결 승인 메시지

```json
{
  "type": "connection:ack",
  "payload": {
    "serverName": "ZeroTap macOS",
    "version": "1.0.0"
  }
}
```

### profile:sync

프로필 데이터 전체 동기화

```json
{
  "type": "profile:sync",
  "payload": {
    "profile": "{ ... Profile JSON ... }"
  }
}
```

### profile:updated

프로필 변경 사항 통지

### button:state

버튼 상태 업데이트 (예: OBS 녹화 상태)

```json
{
  "type": "button:state",
  "payload": {
    "buttonId": "uuid-string",
    "state": "active"
  }
}
```

## 클라이언트 -> 서버 (모바일 -> macOS)

### connection:hello

클라이언트 연결 인사

```json
{
  "type": "connection:hello",
  "payload": {
    "clientName": "iPhone Safari",
    "version": "1.0.0"
  }
}
```

### button:press / button:release

버튼 누름 / 뗌 이벤트

```json
{
  "type": "button:press",
  "payload": {
    "buttonId": "uuid-string"
  }
}
```

### profile:switch

프로필 전환 요청

```json
{
  "type": "profile:switch",
  "payload": {
    "profileId": "uuid-string"
  }
}
```

## 연결 수명 주기

1. 클라이언트가 Bonjour 자동 발견으로 macOS 앱 IP:PORT 확인
2. WebSocket 연결 요청
3. 서버가 `connection:ack` 응답
4. 클라이언트가 `connection:hello` 전송
5. 서버가 `profile:sync`로 현재 프로필 전송
6. 이후 양방향 메시지 통신
7. 연결 끊김 시 서버가 리소스 정리
