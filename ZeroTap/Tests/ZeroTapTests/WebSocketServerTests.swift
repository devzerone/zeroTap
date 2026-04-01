import XCTest
import Network
import Combine
@testable import ZeroTap

/// WebSocket 서버 핵심 로직 테스트
/// ConnectionState 기반 상태 관리, 클라이언트 연결/해제, 메시지 송수신 검증
final class WebSocketServerTests: XCTestCase {

    var server: WebSocketServer!
    var cancellables: Set<AnyCancellable>!

    override func setUp() async throws {
        try await super.setUp()
        server = WebSocketServer(port: 0)
        await server.setHeartbeatTimeout(300) // 테스트에서는 5분으로 설정
        cancellables = []
    }

    override func tearDown() async throws {
        if let server = server {
            try? await server.stop()
        }
        server = nil
        cancellables = nil
        try await super.tearDown()
    }

    // MARK: - AC-001: ConnectionState 상태 전이

    /// 서버 초기 상태는 disconnected
    func testInitialStateIsDisconnected() async {
        let state = await server.state
        XCTAssertEqual(state, .disconnected)
    }

    /// 서버 시작 시 connecting -> connected 전이
    func testStartTransitionsToConnected() async throws {
        try await server.start()

        let state = await server.state
        XCTAssertEqual(state, .connected)

        try await server.stop()
    }

    /// 서버 중지 후 상태는 disconnected
    func testStopTransitionsToDisconnected() async throws {
        try await server.start()
        try await server.stop()

        let state = await server.state
        XCTAssertEqual(state, .disconnected)
    }

    /// 상태 변경이 Combine 퍼블리셔로 통지되는지 확인
    func testServerStatePublishesConnectionStateChanges() async throws {
        var states: [ConnectionState] = []

        server.statePublisher
            .sink { state in states.append(state) }
            .store(in: &cancellables)

        try await server.start()
        try await server.stop()

        XCTAssertTrue(states.contains(.connecting))
        XCTAssertTrue(states.contains(.connected))
        XCTAssertTrue(states.contains(.disconnected))
    }

    /// 서버 재시작 시 상태 전이 확인
    func testServerRestart() async throws {
        try await server.start()
        try await server.stop()

        let state1 = await server.state
        XCTAssertEqual(state1, .disconnected)

        try await server.start()
        let state2 = await server.state
        XCTAssertEqual(state2, .connected)

        try await server.stop()
    }

    // MARK: - 기본 설정 테스트

    /// 기본 포트 9000 확인
    func testDefaultPort() async {
        let defaultServer = WebSocketServer()
        let port = await defaultServer.configuredPort
        XCTAssertEqual(port, 9000)
    }

    /// 커스텀 포트 설정 확인
    func testCustomPort() async {
        let customServer = WebSocketServer(port: 8080)
        let port = await customServer.configuredPort
        XCTAssertEqual(port, 8080)
    }

    /// 서버가 포트 0으로 시작하면 실제 포트가 할당되는지 확인
    func testServerStartsOnAutoPort() async throws {
        try await server.start()

        let state = await server.state
        XCTAssertEqual(state, .connected)

        let port = await server.actualPort
        XCTAssertGreaterThan(port, 0)

        try await server.stop()
    }

    /// 최대 클라이언트 수가 5인지 확인
    func testMaxClientsIsFive() async {
        let max = await WebSocketServer.maxClients
        XCTAssertEqual(max, 5)
    }

    // MARK: - AC-002: Bonjour 통합

    /// 서버 시작 시 Bonjour 서비스가 등록되는지 확인
    func testBonjourServiceRegistered() async throws {
        try await server.start()

        // Bonjour 서비스 속성 확인
        let bonjourName = await server.bonjourServiceName
        XCTAssertNotNil(bonjourName)
        XCTAssertTrue(bonjourName?.contains("ZeroTap") == true, "Bonjour 이름에 'ZeroTap'이 포함되어야 함")

        let bonjourType = await server.bonjourServiceType
        XCTAssertEqual(bonjourType, "_zerotap._tcp")

        try await server.stop()
    }

    /// 서버 중지 시 Bonjour 서비스가 해제되는지 확인
    func testBonjourServiceUnregisteredOnStop() async throws {
        try await server.start()

        let nameBeforeStop = await server.bonjourServiceName
        XCTAssertNotNil(nameBeforeStop)

        try await server.stop()

        let nameAfterStop = await server.bonjourServiceName
        XCTAssertNil(nameAfterStop)
    }

    // MARK: - AC-003: 클라이언트 연결 수락 (통합 테스트)

    /// 서버가 TCP 클라이언트 연결을 수락하는지 확인
    func testServerAcceptsClientConnection() async throws {
        try await server.start()
        let port = await server.actualPort

        let clientConnected = expectation(description: "클라이언트 연결됨")
        server.clientEventPublisher
            .filter { $0.kind == .connected }
            .sink { _ in clientConnected.fulfill() }
            .store(in: &cancellables)

        // WebSocket 핸드셰이크를 포함한 TCP 연결
        let (client, _) = try await connectWebSocket(to: port)
        defer { client.cancel() }

        await fulfillment(of: [clientConnected], timeout: 5.0)

        let clientCount = await server.clientCount
        XCTAssertEqual(clientCount, 1)

        try await server.stop()
    }

    // MARK: - AC-009: stop() 전체 정리

    /// 서버 중지 시 모든 리소스 정리 확인
    func testStopCleansUpAllResources() async throws {
        try await server.start()

        let clientCount0 = await server.clientCount
        XCTAssertEqual(clientCount0, 0)

        try await server.stop()

        let state = await server.state
        XCTAssertEqual(state, .disconnected)

        let clientCount = await server.clientCount
        XCTAssertEqual(clientCount, 0)

        let bonjourName = await server.bonjourServiceName
        XCTAssertNil(bonjourName)
    }

    // MARK: - AC-007: 6번째 클라이언트 거부 (통합 테스트)

    /// 최대 클라이언트 수 초과 시 연결 거부 확인
    func testRejectsSixthClient() async throws {
        try await server.start()
        let port = await server.actualPort

        // 5개 클라이언트 연결
        var clients: [NWConnection] = []
        var connectCount = 0
        let allConnected = expectation(description: "5개 클라이언트 연결됨")

        server.clientEventPublisher
            .filter { $0.kind == .connected }
            .sink { _ in
                connectCount += 1
                if connectCount >= 5 {
                    allConnected.fulfill()
                }
            }
            .store(in: &cancellables)

        for _ in 0..<5 {
            let (client, _) = try await connectWebSocket(to: port)
            clients.append(client)
        }

        await fulfillment(of: [allConnected], timeout: 10.0)

        let clientCount5 = await server.clientCount
        XCTAssertEqual(clientCount5, 5)

        // 6번째 클라이언트 연결 시도 (일반 TCP 연결)
        let rejectedExpectation = expectation(description: "6번째 클라이언트 거부됨")
        server.clientEventPublisher
            .filter { $0.kind == .rejected }
            .sink { _ in rejectedExpectation.fulfill() }
            .store(in: &cancellables)

        let client6 = try await connectTCP(to: port)
        clients.append(client6)

        await fulfillment(of: [rejectedExpectation], timeout: 5.0)

        // 여전히 5개 클라이언트
        let clientCountAfter = await server.clientCount
        XCTAssertEqual(clientCountAfter, 5)

        // 정리
        for client in clients {
            client.cancel()
        }

        try await server.stop()
    }

    // MARK: - 헬퍼

    /// WebSocket 핸드셰이크를 포함한 연결
    private func connectWebSocket(to port: UInt16) async throws -> (NWConnection, Data) {
        let endpoint = NWEndpoint.hostPort(
            host: NWEndpoint.Host("localhost"),
            port: NWEndpoint.Port(rawValue: port)!
        )
        let connection = NWConnection(to: endpoint, using: .tcp)

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            var resumed = false
            connection.stateUpdateHandler = { state in
                guard !resumed else { return }
                switch state {
                case .ready:
                    resumed = true
                    continuation.resume()
                case .failed(let error):
                    resumed = true
                    continuation.resume(throwing: error)
                case .cancelled:
                    resumed = true
                    continuation.resume(throwing: NSError(domain: "Test", code: -1, userInfo: nil))
                default:
                    break
                }
            }
            connection.start(queue: .global())
        }

        // WebSocket 핸드셰이크 전송
        let secWebSocketKey = "dGhlIHNhbXBsZSBub25jZQ=="
        let handshakeRequest = "GET / HTTP/1.1\r\n"
            + "Host: localhost:\(port)\r\n"
            + "Upgrade: websocket\r\n"
            + "Connection: Upgrade\r\n"
            + "Sec-WebSocket-Key: \(secWebSocketKey)\r\n"
            + "Sec-WebSocket-Version: 13\r\n\r\n"

        let handshakeData = handshakeRequest.data(using: .utf8)!
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            connection.send(content: handshakeData, completion: .contentProcessed { error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            })
        }

        // 핸드셰이크 응답 수신
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2초 대기

        let responseData = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Data, Error>) in
            connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { content, _, _, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let content = content {
                    continuation.resume(returning: content)
                } else {
                    continuation.resume(throwing: NSError(domain: "Test", code: -1, userInfo: nil))
                }
            }
        }

        return (connection, responseData)
    }

    /// 일반 TCP 연결 (WebSocket 핸드셰이크 없이)
    private func connectTCP(to port: UInt16) async throws -> NWConnection {
        let endpoint = NWEndpoint.hostPort(
            host: NWEndpoint.Host("localhost"),
            port: NWEndpoint.Port(rawValue: port)!
        )
        let connection = NWConnection(to: endpoint, using: .tcp)

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            var resumed = false
            connection.stateUpdateHandler = { state in
                guard !resumed else { return }
                switch state {
                case .ready:
                    resumed = true
                    continuation.resume()
                case .failed(let error):
                    resumed = true
                    continuation.resume(throwing: error)
                case .cancelled:
                    resumed = true
                    continuation.resume(throwing: NSError(domain: "Test", code: -1, userInfo: nil))
                default:
                    break
                }
            }
            connection.start(queue: .global())
        }

        return connection
    }
}

// MARK: - 타임아웃 헬퍼

/// 비동기 작업에 타임아웃 적용
func withTimeout<T>(seconds: TimeInterval, operation: @Sendable @escaping () async throws -> T) async throws -> T {
    try await withThrowingTaskGroup(of: T.self) { group in
        group.addTask(operation: operation)
        group.addTask {
            try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            throw NSError(domain: "Timeout", code: -1, userInfo: [NSLocalizedDescriptionKey: "작업 타임아웃 (\(seconds)초)"])
        }

        let result = try await group.next()!
        group.cancelAll()
        return result
    }
}
