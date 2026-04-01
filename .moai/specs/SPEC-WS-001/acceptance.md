# SPEC-WS-001: 인수 기준

## AC-001: 서버 시작 및 상태 전이

**Given** WebSocketServer 인스턴스가 생성되어 있고
**When** `start()` 메서드를 호출하면
**Then** 서버 상태가 `disconnected` → `connecting` → `connected`로 전이되어야 한다

## AC-002: Bonjour 서비스 등록

**Given** 서버가 `connected` 상태이고
**When** LAN 내 기기에서 Bonjour 탐색을 수행하면
**Then** `_zerotap._tcp` 서비스 타입으로 "ZeroTap - {이름}"이 발견되어야 한다

## AC-003: 클라이언트 연결 수락

**Given** 서버가 실행 중이고
**When** 모바일 웹 클라이언트가 WebSocket 연결을 요청하면
**Then** 서버가 연결을 수락하고 `connection:ack` 메시지를 전송해야 한다

## AC-004: 메시지 수신 및 라우팅

**Given** 클라이언트가 연결되어 있고
**When** 클라이언트가 `{"type":"button:press","payload":{"buttonId":"test-123"}}` 메시지를 전송하면
**Then** `messageReceived` 퍼블리셔가 `Message` 객체를 방출해야 한다

## AC-005: 메시지 브로드캐스트

**Given** 2개 이상의 클라이언트가 연결되어 있고
**When** 서버가 `profile:sync` 메시지를 브로드캐스트하면
**Then** 모든 연결된 클라이언트가 동일한 메시지를 수신해야 한다

## AC-006: 클라이언트 연결 해제

**Given** 클라이언트가 연결되어 있고
**When** 클라이언트 연결이 끊기면
**Then** `clientDisconnected` 퍼블리셔가 해당 클라이언트 ID를 방출하고, 서버가 리소스를 정리해야 한다

## AC-007: 최대 연결 수 제한

**Given** 5개의 클라이언트가 이미 연결되어 있고
**When** 6번째 클라이언트가 연결을 요청하면
**Then** 서버가 연결을 거부해야 한다

## AC-008: 잘못된 메시지 처리

**Given** 클라이언트가 연결되어 있고
**When** 유효하지 않은 JSON 데이터가 수신되면
**Then** 에러를 로그로 출력하고 연결을 유지해야 한다 (연결을 끊지 않음)

## AC-009: 서버 중지

**Given** 서버가 실행 중이고 클라이언트가 연결되어 있고
**When** `stop()` 메서드를 호출하면
**Then** 모든 클라이언트 연결이 해제되고 Bonjour 서비스가 해제되고 상태가 `disconnected`로 전이되어야 한다

## AC-010: 포트 충돌 처리

**Given** 포트 9000이 이미 사용 중이고
**When** 서버를 시작하면
**Then** 자동으로 포트 9001을 시도하고 성공 시 해당 포트로 서비스해야 한다

## AC-011: 메시지 인코딩/디코딩 테스트

**Given** `Message` 구조체가 정의되어 있고
**When** JSON 인코딩 후 디코딩을 수행하면
**Then** 원본과 동일한 값을 유지해야 한다 (round-trip)
