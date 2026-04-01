# 이벤트 타입 명세

ZeroTap 시스템 내부 및 외부 앱 연동 이벤트 정의입니다.

## 내부 이벤트

| 이벤트 | 발생 조건 | 데이터 |
|--------|-----------|--------|
| `profile:created` | 새 프로필 생성 시 | Profile |
| `profile:updated` | 프로필 수정 시 | Profile |
| `profile:deleted` | 프로필 삭제 시 | profileId |
| `profile:switched` | 활성 프로필 전환 시 | profileId |
| `button:added` | 버튼 추가 시 | ButtonItem |
| `button:updated` | 버튼 수정 시 | ButtonItem |
| `button:deleted` | 버튼 삭제 시 | buttonId |
| `button:pressed` | 버튼 누름 시 | buttonId |
| `button:released` | 버튼 뗌 시 | buttonId |
| `connection:established` | 모바일 클라이언트 연결 시 | clientId |
| `connection:lost` | 모바일 클라이언트 연결 끊김 시 | clientId |

## OBS 이벤트

| 이벤트 | 발생 조건 | 데이터 |
|--------|-----------|--------|
| `obs:connected` | OBS WebSocket 연결 성공 | - |
| `obs:disconnected` | OBS WebSocket 연결 끊김 | reason |
| `obs:sceneChanged` | 씬 전환 | sceneName |
| `obs:recordingStarted` | 녹화 시작 | - |
| `obs:recordingStopped` | 녹화 중지 | - |
| `obs:streamStarted` | 스트리밍 시작 | - |
| `obs:streamStopped` | 스트리밍 중지 | - |
| `obs:sourceToggled` | 소스 표시/숨김 전환 | sourceName, enabled |

## 미디어 이벤트

| 이벤트 | 발생 조건 | 데이터 |
|--------|-----------|--------|
| `media:playPause` | 재생/일시정지 | state |
| `media:trackChanged` | 트랙 변경 | trackName, artist |
| `media:volumeChanged` | 볼륨 변경 | volume (0-100) |
