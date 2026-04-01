import CommonCrypto
import Foundation
import Network
import Combine
import os

/// 클라이언트 이벤트 종류
enum ClientEventKind: Sendable {
    case connected
    case disconnected
    case rejected
}

/// 클라이언트 이벤트
struct ClientEvent: Sendable {
    let clientId: UUID
    let kind: ClientEventKind
}

/// WebSocket 서버
/// @MX:ANCHOR: ZeroTap의 핵심 네트워크 서비스
/// @MX:REASON: 모바일 클라이언트와의 통신을 담당하는 메인 진입점
actor WebSocketServer {

    /// 최대 클라이언트 연결 수
    static let maxClients = 5

    /// 설정된 포트
    let configuredPort: UInt16

    /// 서버 상태
    /// @MX:NOTE: ConnectionState(disconnected/connecting/connected/error) 사용
    private(set) var state: ConnectionState = .disconnected

    /// 실제 할당된 포트 (port: 0 사용 시 자동 할당)
    private(set) var actualPort: UInt16 = 0

    /// 연결된 클라이언트 수
    private(set) var clientCount: Int = 0

    /// Bonjour 서비스 이름
    /// @MX:NOTE: 서버 시작 시 설정, 중지 시 nil
    private(set) var bonjourServiceName: String?

    /// Bonjour 서비스 타입
    /// @MX:NOTE: "_zerotap._tcp" 고정값
    let bonjourServiceType: String = "_zerotap._tcp"

    /// 클라이언트 정보 저장소
    /// @MX:NOTE: connection:hello 메시지로 수신한 클라이언트 정보
    private var clientInfo: [UUID: [String: String]] = [:]

    /// NWListener
    private var listener: NWListener?

    /// 연결된 클라이언트 연결 목록
    private var connections: [UUID: NWConnection] = [:]

    /// 클라이언트별 수신 버퍼
    private var receiveBuffers: [UUID: Data] = [:]

    /// WebSocket 핸드셰이크 상태 추적
    private var handshakeCompleted: Set<UUID> = []

    /// 클라이언트별 하트비트 타이머
    private var heartbeatTasks: [UUID: Task<Void, Never>] = [:]

    /// 하트비트 타임아웃 (초)
    /// @MX:NOTE: 테스트를 위해 외부에서 설정 가능
    var heartbeatTimeout: TimeInterval = 30.0

    /// 하트비트 타임아웃 설정 (테스트용)
    func setHeartbeatTimeout(_ timeout: TimeInterval) {
        self.heartbeatTimeout = timeout
    }

    /// 로거
    private let logger = Logger(subsystem: "com.zerotap.app", category: "WebSocketServer")

    // Combine 퍼블리셔 (nonisolated 접근용)
    // @MX:NOTE: nonisolated(unsafe)를 사용하여 Swift 6 동시성 호환
    private nonisolated(unsafe) let stateSubject = PassthroughSubject<ConnectionState, Never>()
    private nonisolated(unsafe) let clientEventSubject = PassthroughSubject<ClientEvent, Never>()
    private nonisolated(unsafe) let messageSubject = PassthroughSubject<Message, Never>()

    /// 서버 상태 변경 퍼블리셔
    nonisolated var statePublisher: AnyPublisher<ConnectionState, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    /// 클라이언트 이벤트 퍼블리셔
    nonisolated var clientEventPublisher: AnyPublisher<ClientEvent, Never> {
        clientEventSubject.eraseToAnyPublisher()
    }

    /// 메시지 수신 퍼블리셔
    nonisolated var messagePublisher: AnyPublisher<Message, Never> {
        messageSubject.eraseToAnyPublisher()
    }

    /// 기본 초기화 (포트 9000)
    init() {
        self.configuredPort = 9000
    }

    /// 포트 지정 초기화
    /// - Parameter port: 리스닝 포트 (0 = 자동 할당)
    init(port: UInt16) {
        self.configuredPort = port
    }

    /// 서버 시작
    func start() async throws {
        guard state == .disconnected else { return }

        state = .connecting
        stateSubject.send(.connecting)

        let parameters = NWParameters.tcp
        let listener: NWListener
        if configuredPort == 0 {
            listener = try NWListener(using: parameters)
        } else {
            listener = try NWListener(
                using: parameters,
                on: NWEndpoint.Port(rawValue: configuredPort)!
            )
        }

        self.listener = listener

        // 새 연결 수락 핸들러
        listener.newConnectionHandler = { [weak self] connection in
            Task { [weak self] in
                await self?.handleNewConnection(connection)
            }
        }

        // 리스너 시작
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            var resumed = false
            listener.stateUpdateHandler = { [weak self] (listenerState: NWListener.State) in
                guard !resumed else { return }
                switch listenerState {
                case .ready:
                    resumed = true
                    if let port = listener.port {
                        Task { [weak self] in
                            await self?.setActualPort(port.rawValue)
                        }
                    }
                    continuation.resume()
                case .failed(let error):
                    resumed = true
                    continuation.resume(throwing: error)
                case .cancelled:
                    resumed = true
                    continuation.resume(throwing: NSError(domain: "WebSocketServer", code: -1, userInfo: [NSLocalizedDescriptionKey: "리스너 취소됨"]))
                default:
                    break
                }
            }
            listener.start(queue: .global())
        }

        // Bonjour 서비스 등록
        let hostName = Host.current().localizedName ?? "Mac"
        let serviceName = "ZeroTap - \(hostName)"
        listener.service = NWListener.Service(
            name: serviceName,
            type: "_zerotap._tcp",
            domain: "local."
        )
        self.bonjourServiceName = serviceName

        state = .connected
        stateSubject.send(.connected)
    }

    /// 서버 중지
    func stop() async throws {
        guard state == .connected || state == .connecting else { return }

        // 모든 하트비트 타이머 취소
        for (_, task) in heartbeatTasks {
            task.cancel()
        }
        heartbeatTasks.removeAll()

        // 모든 클라이언트 연결 종료
        for (_, connection) in connections {
            connection.cancel()
        }
        connections.removeAll()
        receiveBuffers.removeAll()
        handshakeCompleted.removeAll()
        clientInfo.removeAll()
        clientCount = 0

        listener?.cancel()
        listener = nil
        bonjourServiceName = nil

        state = .disconnected
        stateSubject.send(.disconnected)
    }

    /// 모든 클라이언트에게 메시지 브로드캐스트
    /// @MX:NOTE: 모든 연결된 클라이언트에게 동일한 메시지를 WebSocket 프레임으로 전송
    func broadcast(_ message: Message) {
        guard let payload = try? JSONEncoder().encode(message) else { return }
        let frame = WebSocketFrame(opcode: .text, payload: payload, isMasked: false)
        let frameData = frame.serialize()

        for (_, connection) in connections {
            sendFrameData(frameData, to: connection)
        }
    }

    /// 특정 클라이언트의 정보 조회
    func getClientInfo(clientId: UUID) -> [String: String]? {
        return clientInfo[clientId]
    }

    // MARK: - 내부 메서드

    /// 실제 포트 설정
    private func setActualPort(_ port: UInt16) {
        self.actualPort = port
    }

    /// 새 연결 처리
    private func handleNewConnection(_ connection: NWConnection) {
        let clientId = UUID()

        // 최대 클라이언트 수 확인
        if clientCount >= Self.maxClients {
            clientEventSubject.send(ClientEvent(clientId: clientId, kind: .rejected))
            connection.cancel()
            return
        }

        connections[clientId] = connection
        receiveBuffers[clientId] = Data()
        clientCount += 1

        connection.start(queue: .global())

        // HTTP 핸드셰이크 데이터 수신 대기
        receiveHandshake(connection: connection, clientId: clientId)
    }

    /// HTTP 핸드셰이크 수신
    private func receiveHandshake(connection: NWConnection, clientId: UUID) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 4096) { [weak self] content, _, isComplete, error in
            guard let self = self, let content = content, error == nil else {
                if error != nil {
                    Task { [weak self] in
                        await self?.handleDisconnection(clientId: clientId)
                    }
                }
                return
            }

            Task { [weak self] in
                await self?.processHandshakeData(content, connection: connection, clientId: clientId)
            }
        }
    }

    /// 핸드셰이크 데이터 처리
    private func processHandshakeData(_ data: Data, connection: NWConnection, clientId: UUID) {
        var buffer = receiveBuffers[clientId] ?? Data()
        buffer.append(data)
        receiveBuffers[clientId] = buffer

        // HTTP 요청 완료 확인 (\r\n\r\n)
        guard let requestStr = String(data: buffer, encoding: .utf8),
              requestStr.contains("\r\n\r\n") else {
            // 아직 불완전 - 계속 수신
            receiveHandshake(connection: connection, clientId: clientId)
            return
        }

        // WebSocket 핸드셰이크 응답 전송
        let secWebSocketKey = extractHeaderValue(from: requestStr, header: "Sec-WebSocket-Key")
        let acceptValue = computeWebSocketAccept(key: secWebSocketKey)

        let response = "HTTP/1.1 101 Switching Protocols\r\n"
            + "Upgrade: websocket\r\n"
            + "Connection: Upgrade\r\n"
            + "Sec-WebSocket-Accept: \(acceptValue)\r\n\r\n"

        guard let responseData = response.data(using: .utf8) else { return }
        sendRawData(responseData, to: connection)

        handshakeCompleted.insert(clientId)

        // 버퍼 초기화 (핸드셰이크 완료 후)
        receiveBuffers[clientId] = Data()

        // 클라이언트 연결 이벤트 발생
        clientEventSubject.send(ClientEvent(clientId: clientId, kind: .connected))

        // connection:ack 메시지 전송
        let ackMessage = Message(type: ServerMessageType.connectionAck.rawValue)
        sendServerMessage(ackMessage, to: connection)

        // 하트비트 타이머 시작
        startHeartbeatTimer(clientId: clientId)

        // WebSocket 프레임 수신 시작
        receiveWebSocketFrame(connection: connection, clientId: clientId)
    }

    /// WebSocket 프레임 수신 루프
    private func receiveWebSocketFrame(connection: NWConnection, clientId: UUID) {
        connection.receive(minimumIncompleteLength: 2, maximumLength: 65536) { [weak self] content, _, _, error in
            guard let self = self else { return }

            if error != nil {
                Task { [weak self] in
                    await self?.handleDisconnection(clientId: clientId)
                }
                return
            }

            guard let content = content else { return }

            Task { [weak self] in
                await self?.processWebSocketData(content, connection: connection, clientId: clientId)
            }
        }
    }

    /// WebSocket 데이터 처리
    private func processWebSocketData(_ data: Data, connection: NWConnection, clientId: UUID) {
        var buffer = receiveBuffers[clientId] ?? Data()
        buffer.append(data)
        receiveBuffers[clientId] = buffer

        // 프레임 파싱 시도
        guard let frame = try? WebSocketFrame.parse(buffer) else {
            // 데이터가 부족하면 계속 수신
            receiveWebSocketFrame(connection: connection, clientId: clientId)
            return
        }

        // 버퍼에서 소비된 프레임 데이터 제거
        let frameSize = calculateFrameSize(frame)
        if buffer.count >= frameSize {
            receiveBuffers[clientId] = Data(buffer[frameSize...])
        }

        switch frame.opcode {
        case .text:
            do {
                let message = try JSONDecoder().decode(Message.self, from: frame.payload)
                messageSubject.send(message)

                // 하트비트 타이머 리셋
                resetHeartbeatTimer(clientId: clientId)

                // connection:hello 메시지 특별 처리
                if message.type == ClientMessageType.connectionHello.rawValue {
                    clientInfo[clientId] = message.payload
                }
            } catch {
                // JSON 디코드 실패 시 로깅, 연결은 유지
                logger.error("메시지 디코드 실패: \(error.localizedDescription)")
            }
        case .close:
            handleDisconnection(clientId: clientId)
            return
        case .ping:
            // 핑에 퐁 응답
            let pongFrame = WebSocketFrame(opcode: .pong, payload: frame.payload, isMasked: false)
            sendFrameData(pongFrame.serialize(), to: connection)
            // 핑도 하트비트 리셋
            resetHeartbeatTimer(clientId: clientId)
        default:
            break
        }

        // 다음 프레임 수신
        receiveWebSocketFrame(connection: connection, clientId: clientId)
    }

    /// 클라이언트 연결 해제 처리
    private func handleDisconnection(clientId: UUID) {
        // 하트비트 타이머 취소
        heartbeatTasks[clientId]?.cancel()
        heartbeatTasks.removeValue(forKey: clientId)

        connections[clientId]?.cancel()
        connections.removeValue(forKey: clientId)
        receiveBuffers.removeValue(forKey: clientId)
        handshakeCompleted.remove(clientId)
        clientInfo.removeValue(forKey: clientId)
        clientCount = max(0, clientCount - 1)

        clientEventSubject.send(ClientEvent(clientId: clientId, kind: .disconnected))
    }

    // MARK: - 하트비트 관리

    /// 하트비트 타이머 시작
    /// @MX:NOTE: 클라이언트가 heartbeatTimeout 내 메시지 미전송 시 연결 해제
    private func startHeartbeatTimer(clientId: UUID) {
        let timeout = heartbeatTimeout
        heartbeatTasks[clientId] = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
            guard !Task.isCancelled else { return }
            await self?.handleDisconnection(clientId: clientId)
        }
    }

    /// 하트비트 타이머 리셋
    private func resetHeartbeatTimer(clientId: UUID) {
        heartbeatTasks[clientId]?.cancel()
        startHeartbeatTimer(clientId: clientId)
    }

    // MARK: - 데이터 전송

    /// 서버 -> 클라이언트 메시지 전송
    private func sendServerMessage(_ message: Message, to connection: NWConnection) {
        guard let payload = try? JSONEncoder().encode(message) else { return }
        let frame = WebSocketFrame(opcode: .text, payload: payload, isMasked: false)
        sendFrameData(frame.serialize(), to: connection)
    }

    /// 프레임 데이터 전송
    private func sendFrameData(_ data: Data, to connection: NWConnection) {
        connection.send(content: data, completion: .contentProcessed { _ in })
    }

    /// Raw 데이터 전송
    private func sendRawData(_ data: Data, to connection: NWConnection) {
        connection.send(content: data, completion: .contentProcessed { _ in })
    }

    // MARK: - HTTP 유틸리티

    /// HTTP 헤더에서 특정 헤더 값 추출
    private func extractHeaderValue(from request: String, header: String) -> String {
        let lines = request.components(separatedBy: "\r\n")
        for line in lines {
            if line.hasPrefix(header + ":") {
                return line.dropFirst(header.count + 1).trimmingCharacters(in: .whitespaces)
            }
        }
        return ""
    }

    /// WebSocket Accept 키 계산
    /// @MX:NOTE: RFC 6455 섹션 4.2.2 - SHA-1 기반 키 검증
    private func computeWebSocketAccept(key: String) -> String {
        let magicGUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11"
        let combined = key + magicGUID
        guard let combinedData = combined.data(using: .utf8) else { return "" }

        var digest = [UInt8](repeating: 0, count: Int(CC_SHA1_DIGEST_LENGTH))
        _ = combinedData.withUnsafeBytes { ptr in
            CC_SHA1(ptr.baseAddress, CC_LONG(combinedData.count), &digest)
        }

        return Data(digest).base64EncodedString()
    }

    /// 프레임의 와이어 크기 계산
    private func calculateFrameSize(_ frame: WebSocketFrame) -> Int {
        var size = 2 // 기본 헤더 (2 바이트)

        let payloadLength = frame.payload.count
        if payloadLength > 125 && payloadLength <= UInt16.max {
            size += 2 // 16비트 확장 길이
        } else if payloadLength > UInt16.max {
            size += 8 // 64비트 확장 길이
        }

        if frame.isMasked {
            size += 4 // 마스킹 키
        }

        size += payloadLength
        return size
    }
}
