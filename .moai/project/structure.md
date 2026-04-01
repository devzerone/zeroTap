# ZeroTap - 프로젝트 구조

## 디렉토리 구조

```
zerotap/
├── ZeroTap/                       # macOS SwiftUI 앱 (Xcode 프로젝트)
│   ├── ZeroTap.xcodeproj/
│   ├── ZeroTap/
│   │   ├── App/
│   │   │   ├── ZeroTapApp.swift          # @main 앱 진입점
│   │   │   └── AppDelegate.swift         # 앱 델리게이트
│   │   ├── Views/
│   │   │   ├── ContentView.swift         # 메인 콘텐츠 뷰
│   │   │   ├── Editor/
│   │   │   │   ├── ButtonEditorView.swift    # 버튼 편집기
│   │   │   │   ├── ButtonGridView.swift      # 버튼 그리드
│   │   │   │   ├── ButtonPropertyEditor.swift # 버튼 속성 편집
│   │   │   │   └── IconPickerView.swift      # 아이콘 선택기 (SF Symbols)
│   │   │   ├── Profile/
│   │   │   │   ├── ProfileListView.swift     # 프로필 목록
│   │   │   │   └── ProfileEditView.swift     # 프로필 편집
│   │   │   └── Settings/
│   │   │       ├── SettingsView.swift        # 설정 화면
│   │   │       └── ConnectionView.swift      # 연결 상태
│   │   ├── ViewModels/
│   │   │   ├── EditorViewModel.swift    # 편집기 뷰모델
│   │   │   ├── ProfileViewModel.swift   # 프로필 뷰모델
│   │   │   └── ConnectionViewModel.swift # 연결 뷰모델
│   │   ├── Models/
│   │   │   ├── Button.swift             # 버튼 모델
│   │   │   ├── Profile.swift            # 프로필 모델
│   │   │   ├── Action.swift             # 액션 모델
│   │   │   └── ConnectionState.swift    # 연결 상태 모델
│   │   ├── Services/
│   │   │   ├── WebSocketServer.swift    # WebSocket 서버 (Network.framework)
│   │   │   ├── OBSIntegration.swift     # OBS WebSocket 연동
│   │   │   ├── SpotifyIntegration.swift # Spotify 제어
│   │   │   ├── MediaControl.swift       # 시스템 미디어 제어 (MediaPlayer)
│   │   │   ├── ProfileStore.swift       # 프로필 데이터 영속화 (FileManager + Codable)
│   │   │   └── BonjourService.swift     # LAN 자동 발견 (Bonjour/mDNS)
│   │   ├── Protocol/
│   │   │   ├── Messages.swift           # WebSocket 메시지 타입
│   │   │   └── Events.swift             # 이벤트 정의
│   │   └── Resources/
│   │       ├── Assets.xcassets/         # 앱 아이콘, 이미지
│   │       └── Icons/                   # SF Symbols 커스텀 아이콘
│   └── ZeroTapTests/                    # 테스트 타겟 (XCTest)
│       ├── Services/
│       │   ├── WebSocketServerTests.swift
│       │   ├── OBSIntegrationTests.swift
│       │   └── ProfileStoreTests.swift
│       ├── ViewModels/
│       │   └── EditorViewModelTests.swift
│       └── Models/
│           └── ProfileTests.swift
│
├── ZeroTapWeb/                    # 모바일 웹 React SPA
│   ├── src/
│   │   ├── App.tsx
│   │   ├── main.tsx
│   │   ├── components/
│   │   │   ├── ControlPad.tsx
│   │   │   ├── ButtonGrid.tsx
│   │   │   ├── ControlButton.tsx
│   │   │   ├── ConnectionStatus.tsx
│   │   │   └── ProfileSelector.tsx
│   │   ├── hooks/
│   │   │   ├── useWebSocket.ts
│   │   │   └── useDiscovery.ts
│   │   ├── stores/
│   │   │   └── control-store.ts
│   │   ├── types/
│   │   │   └── index.ts           # 공유 타입 (macOS 앱 Protocol과 동일)
│   │   └── styles/
│   │       └── globals.css
│   ├── index.html
│   ├── vite.config.ts
│   ├── package.json
│   └── tsconfig.json
│
├── Shared/
│   └── Protocol/                  # 공유 프로토콜 명세 (문서)
│       ├── messages.md            # 메시지 타입 명세
│       └── events.md              # 이벤트 명세
│
├── .moai/                         # MoAI 설정
├── CLAUDE.md
└── README.md
```

---

## 프로젝트별 역할

### ZeroTap - macOS 네이티브 앱 (Swift/SwiftUI)

macOS에서 실행되는 네이티브 SwiftUI 애플리케이션입니다.

| 계층 | 디렉토리 | 역할 |
|------|----------|------|
| **App** | `ZeroTap/App/` | 앱 진입점과 생명주기 관리. @main 속성으로 앱을 부팅하고, AppDelegate에서 전역 상태 초기화 |
| **Views** | `ZeroTap/Views/` | SwiftUI 선언형 UI. 버튼 편집기, 프로필 관리, 설정 화면 등 사용자 인터페이스 |
| **ViewModels** | `ZeroTap/ViewModels/` | MVVM 뷰모델. ObservableObject로 뷰와 모델 사이의 상태 관리 및 비즈니스 로직 |
| **Models** | `ZeroTap/Models/` | Codable 데이터 모델. 버튼, 프로필, 액션, 연결 상태 등의 구조체 |
| **Services** | `ZeroTap/Services/` | 외부 연동 및 인프라 서비스. WebSocket 서버, OBS/Spotify 연동, 파일 영속화, Bonjour |
| **Protocol** | `ZeroTap/Protocol/` | WebSocket 메시지 타입과 이벤트 정의. 모바일 웹과의 통신 규격 |
| **Resources** | `ZeroTap/Resources/` | 앱 아이콘, 이미지 에셋, SF Symbols 커스텀 아이콘 |

**핵심 책임:**

- Network.framework 기반 WebSocket 서버 역할 수행 (LAN 내 모바일 클라이언트 연결 대기)
- obs-websocket 프로토콜 v5의 Swift 네이티브 구현으로 OBS Studio 연동
- MediaPlayer 프레임워크로 Spotify 및 시스템 미디어 제어
- FileManager + Codable로 JSON 형식 프로필 데이터 영속화
- Bonjour(mDNS)로 LAN 자동 발견 서비스 제공
- SwiftUI 버튼 편집기 UI 제공 (SF Symbols 아이콘 선택기 포함)

### ZeroTapWeb - 모바일 웹 React SPA

모바일 브라우저에서 실행되는 React Single Page Application입니다.

| 모듈 | 역할 |
|------|------|
| `src/components/` | 컨트롤 패드 UI 컴포넌트. 버튼 그리드, 연결 상태 표시, 프로필 선택기 |
| `src/hooks/` | 커스텀 React 훅. WebSocket 연결, LAN 서버 발견 |
| `src/stores/` | Zustand 상태 관리. 버튼 상태, 연결 상태, 프로필 데이터 관리 |
| `src/types/` | TypeScript 타입 정의. macOS 앱 Protocol/Messages.swift와 동일한 구조 |

**핵심 책임:**

- WebSocket 클라이언트로 macOS 네이티브 앱에 연결
- 버튼 탭 이벤트를 WebSocket 메시지로 전송
- 서버로부터 받은 상태 업데이트를 UI에 반영
- 모바일 터치에 최적화된 반응형 UI

### Shared/Protocol - 공유 프로토콜 명세

macOS 앱과 모바일 웹 간의 통신 프로토콜을 문서화합니다.

| 파일 | 역할 |
|------|------|
| `messages.md` | WebSocket 메시지 타입 명세. macOS 앱(Swift)과 모바일 웹(TypeScript) 양쪽에서 참조 |
| `events.md` | 이벤트 타입 명세. 버튼 클릭, 상태 변경, 프로필 전환 등의 이벤트 정의 |

Swift와 TypeScript는 서로 다른 언어이므로, 공유 코드 패키지 대신 프로토콜 명세 문서로 타입 일관성을 관리합니다.

---

## 주요 파일 위치 및 역할

### 진입점

| 파일 | 위치 | 역할 |
|------|------|------|
| 앱 진입점 | `ZeroTap/ZeroTap/App/ZeroTapApp.swift` | @main 속성으로 SwiftUI 앱 부팅, 윈도우 그룹 정의 |
| 앱 델리게이트 | `ZeroTap/ZeroTap/App/AppDelegate.swift` | 앱 생명주기 이벤트 처리, 서비스 초기화 |
| 메인 뷰 | `ZeroTap/ZeroTap/Views/ContentView.swift` | 탭 뷰 또는 네비게이션 뷰로 주요 화면 구성 |
| 모바일 진입점 | `ZeroTapWeb/src/main.tsx` | React 앱 마운트 |

### WebSocket 통신

| 파일 | 위치 | 역할 |
|------|------|------|
| 서버 | `ZeroTap/ZeroTap/Services/WebSocketServer.swift` | Network.framework 기반 WebSocket 서버, NWConnection/NWListener로 클라이언트 관리 |
| 메시지 타입 | `ZeroTap/ZeroTap/Protocol/Messages.swift` | Codable 메시지 구조체, 송수신 메시지 타입 정의 |
| 이벤트 정의 | `ZeroTap/ZeroTap/Protocol/Events.swift` | 버튼 클릭, 상태 변경 등 이벤트 열거형 |
| 클라이언트 | `ZeroTapWeb/src/hooks/useWebSocket.ts` | 브라우저 WebSocket API로 연결, 재연결 로직 |

### 외부 앱 연동

| 파일 | 위치 | 역할 |
|------|------|------|
| OBS 연동 | `ZeroTap/ZeroTap/Services/OBSIntegration.swift` | obs-websocket 프로토콜 v5의 Swift 구현. Network.framework로 OBS에 직접 연결 |
| Spotify 연동 | `ZeroTap/ZeroTap/Services/SpotifyIntegration.swift` | MediaPlayer 프레임워크 및 Spotify 로컬 API로 음악 제어 |
| 미디어 제어 | `ZeroTap/ZeroTap/Services/MediaControl.swift` | MPRemoteCommandCenter로 시스템 미디어 키 제어 |
| Bonjour 서비스 | `ZeroTap/ZeroTap/Services/BonjourService.swift` | NSNetService로 LAN 자동 발견 서비스 등록 |

### 데이터 관리

| 파일 | 위치 | 역할 |
|------|------|------|
| 프로필 저장소 | `ZeroTap/ZeroTap/Services/ProfileStore.swift` | FileManager + Codable로 JSON 파일 영속화. Actor로 스레드 안전 보장 |
| 버튼 모델 | `ZeroTap/ZeroTap/Models/Button.swift` | 버튼 데이터 구조체 (Codable, Identifiable) |
| 프로필 모델 | `ZeroTap/ZeroTap/Models/Profile.swift` | 프로필 데이터 구조체 (Codable, Identifiable) |
| 액션 모델 | `ZeroTap/ZeroTap/Models/Action.swift` | 버튼 액션 열거형 (OBS, Spotify, 미디어 등) |
| 모바일 상태 | `ZeroTapWeb/src/stores/control-store.ts` | Zustand 기반 모바일 컨트롤 상태 관리 |

---

## 아키텍처 패턴

### MVVM (Model-View-ViewModel)

SwiftUI의 선언형 UI 패러다임에 맞춰 MVVM 아키텍처를 적용합니다.

```
┌─────────────────────────────────────────────────────────┐
│                      SwiftUI Views                      │
│  ContentView, ButtonEditorView, ProfileListView, ...    │
│  - @StateObject / @ObservedObject로 ViewModel 관찰       │
│  - 선언형 UI 바인딩 ($viewModel.property)                │
└──────────────────────┬──────────────────────────────────┘
                       │ @Published 속성 변경 통지
                       ▼
┌─────────────────────────────────────────────────────────┐
│                    ViewModels                            │
│  EditorViewModel, ProfileViewModel, ConnectionViewModel  │
│  - ObservableObject 준수                                 │
│  - 비즈니스 로직 처리                                     │
│  - Combine 퍼블리셔로 상태 변경 방출                       │
└──────────────────────┬──────────────────────────────────┘
                       │ 메서드 호출
                       ▼
┌─────────────────────────────────────────────────────────┐
│                     Models                               │
│  Button, Profile, Action, ConnectionState                │
│  - Codable 구조체 (JSON 직렬화/역직렬화)                  │
│  - Identifiable (SwiftUI 리스트 식별)                     │
│  - Sendable (Swift Concurrency 안전성)                    │
└──────────────────────┬──────────────────────────────────┘
                       │ 의존
                       ▼
┌─────────────────────────────────────────────────────────┐
│                     Services                             │
│  WebSocketServer, OBSIntegration, ProfileStore, ...      │
│  - Actor 기반 스레드 안전 서비스                           │
│  - async/await 비동기 처리                                │
│  - 외부 시스템 연동                                       │
└─────────────────────────────────────────────────────────┘
```

### Client-Server 아키텍처

```
+---------------------------+         WebSocket (LAN)         +---------------------------+
|   macOS Native App        |  <-------------------------->  |   Mobile Web App          |
|   (Server)                |                                 |   (Client)                |
|                           |                                 |                           |
|  +---------------------+  |         1. Bonjour 자동 발견     |  +---------------------+  |
|  | WebSocket Server    |  |  <---------------------------  |  | WebSocket Client    |  |
|  | (Network.framework) |  |         2. 프로필 데이터        |  | (브라우저 WebSocket) |  |
|  +---------------------+  |  -------------------------->  |  +---------------------+  |
|           |               |         3. 버튼 클릭 이벤트      |           |               |
|  +--------v--------+     |  <---------------------------  |  +--------v--------+     |
|  | External APIs    |     |         4. 상태 업데이트         |  | UI (React)       |     |
|  | - OBS (WebSocket)|     |  -------------------------->  |  | - 버튼 그리드     |     |
|  | - Spotify (MP)   |     |                                 |  | - 상태 표시       |     |
|  | - Media (MP)     |     |                                 |  +-----------------+     |
|  +-----------------+      |                                 |                           |
+---------------------------+                                 +---------------------------+
```

**통신 흐름:**

1. macOS 네이티브 앱이 Bonjour 서비스를 등록하고 WebSocket 서버를 시작 (Network.framework NWListener)
2. 모바일 웹이 Bonjour 자동 발견으로 macOS 앱을 찾고 WebSocket 클라이언트로 연결 요청
3. macOS 앱이 프로필 데이터(버튼 레이아웃)를 모바일에 전송
4. 모바일에서 버튼을 탭하면 클릭 이벤트가 macOS로 전송
5. macOS가 해당 액션을 외부 앱 API로 실행 (OBS, Spotify, MediaPlayer)
6. 실행 결과(상태 변경)를 모바일에 실시간으로 통지

### 독립 프로젝트 구조

```
+-------------------+         프로토콜 명세 (문서)          +-------------------+
|   ZeroTap         |  Shared/Protocol/messages.md         |   ZeroTapWeb      |
|   (Swift/SwiftUI) |  Shared/Protocol/events.md           |   (React/Vite)    |
|                   |  <-------------------------------->  |                   |
|  - Xcode 빌드     |  타입 일관성은 문서 기반으로 관리       |  - npm/pnpm 빌드   |
|  - XCTest 테스트  |                                      |  - Vitest 테스트   |
+-------------------+                                      +-------------------+
```

**프로젝트 관계:**

- ZeroTap(macOS 앱)과 ZeroTapWeb(모바일 웹)은 완전히 독립적인 프로젝트
- Shared/Protocol 디렉토리의 명세 문서로 통신 타입 일관성 유지
- 양쪽은 WebSocket 프로토콜로만 통신 (직접적인 코드 의존성 없음)

---

## 빌드 및 개발 명령어

### macOS 네이티브 앱

```bash
# Xcode에서 열기
open ZeroTap/ZeroTap.xcodeproj

# 또는 xcodebuild로 빌드
cd ZeroTap
xcodebuild -scheme ZeroTap -configuration Debug build

# 테스트 실행
xcodebuild test -scheme ZeroTap -destination 'platform=macOS'

# 릴리즈 빌드
xcodebuild -scheme ZeroTap -configuration Release archive
```

### 모바일 웹

```bash
# 의존성 설치
cd ZeroTapWeb
pnpm install

# 개발 모드 실행 (Vite 개발 서버)
pnpm dev

# 프로덕션 빌드
pnpm build

# 빌드 결과 미리보기
pnpm preview
```

---

## 테스트 구조

### macOS 앱 테스트 (XCTest)

```
ZeroTapTests/
├── Services/
│   ├── WebSocketServerTests.swift     # WebSocket 서버 연결/해제/메시지 송수신 테스트
│   ├── OBSIntegrationTests.swift      # OBS 연동 명령 생성 및 응답 파싱 테스트
│   └── ProfileStoreTests.swift        # 프로필 저장/로드/가져오기/내보내기 테스트
├── ViewModels/
│   └── EditorViewModelTests.swift     # 편집기 상태 관리 및 버튼 CRUD 테스트
└── Models/
    └── ProfileTests.swift             # 프로필 모델 Codable 인코딩/디코딩 테스트
```

**테스트 원칙:**

- Swift Concurrency 테스트를 위해 XCTest의 async 지원 활용
- Actor 기반 서비스는 비동기 컨텍스트에서 테스트
- FileManager 테스트는 임시 디렉토리 사용 (테스트 격리)
- 네트워크 서비스는 Mock 객체로 단위 테스트, 통합 테스트는 실제 환경에서 수행
