import XCTest
@testable import ZeroTap

/// Message JSON 인코딩/디코딩 라운드트립 테스트
/// AC-011: JSON 메시지 인코드/디코드가 올바르게 동작하는지 검증
final class MessageCodingTests: XCTestCase {

    // MARK: - Message 라운드트립

    /// 페이로드가 있는 메시지 인코드/디코드 라운드트립
    func testMessageRoundTripWithPayload() throws {
        let original = Message(
            type: "button:press",
            payload: ["buttonId": "btn-1", "action": "tap"],
            timestamp: 1700000000.0
        )

        let encoded = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Message.self, from: encoded)

        XCTAssertEqual(decoded.type, original.type)
        XCTAssertEqual(decoded.payload["buttonId"], original.payload["buttonId"])
        XCTAssertEqual(decoded.payload["action"], original.payload["action"])
        XCTAssertEqual(decoded.timestamp, original.timestamp, accuracy: 0.001)
    }

    /// 빈 페이로드 메시지 라운드트립
    func testMessageRoundTripWithEmptyPayload() throws {
        let original = Message(
            type: "connection:ack",
            payload: [:],
            timestamp: 1700000000.0
        )

        let encoded = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Message.self, from: encoded)

        XCTAssertEqual(decoded.type, original.type)
        XCTAssertTrue(decoded.payload.isEmpty)
        XCTAssertEqual(decoded.timestamp, original.timestamp, accuracy: 0.001)
    }

    /// 기본 초기화로 생성한 메시지 라운드트립
    func testMessageDefaultInit() throws {
        let original = Message(type: "button:release")

        let encoded = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Message.self, from: encoded)

        XCTAssertEqual(decoded.type, "button:release")
        XCTAssertTrue(decoded.payload.isEmpty)
        // 타임스탬프는 현재 시간이므로 0이 아닌지만 확인
        XCTAssertGreaterThan(decoded.timestamp, 0)
    }

    // MARK: - ConnectionState 라운드트립

    /// ConnectionState 열거형 인코드/디코드
    func testConnectionStateRoundTrip() throws {
        for state in [ConnectionState.disconnected, .connecting, .connected, .error] {
            let encoded = try JSONEncoder().encode(state)
            let decoded = try JSONDecoder().decode(ConnectionState.self, from: encoded)
            XCTAssertEqual(decoded, state, "ConnectionState.\(state) 라운드트립 실패")
        }
    }

    /// ConnectionState rawValue 확인
    func testConnectionStateRawValues() {
        XCTAssertEqual(ConnectionState.disconnected.rawValue, "disconnected")
        XCTAssertEqual(ConnectionState.connecting.rawValue, "connecting")
        XCTAssertEqual(ConnectionState.connected.rawValue, "connected")
        XCTAssertEqual(ConnectionState.error.rawValue, "error")
    }

    // MARK: - ServerMessageType 라운드트립

    /// ServerMessageType 열거형 인코드/디코드
    func testServerMessageTypeRoundTrip() throws {
        let types: [ServerMessageType] = [.connectionAck, .profileSync, .profileUpdated, .buttonState]
        for msgType in types {
            let encoded = try JSONEncoder().encode(msgType)
            let decoded = try JSONDecoder().decode(ServerMessageType.self, from: encoded)
            XCTAssertEqual(decoded, msgType, "ServerMessageType.\(msgType) 라운드트립 실패")
        }
    }

    /// ServerMessageType rawValue 확인
    func testServerMessageTypeRawValues() {
        XCTAssertEqual(ServerMessageType.connectionAck.rawValue, "connection:ack")
        XCTAssertEqual(ServerMessageType.profileSync.rawValue, "profile:sync")
        XCTAssertEqual(ServerMessageType.profileUpdated.rawValue, "profile:updated")
        XCTAssertEqual(ServerMessageType.buttonState.rawValue, "button:state")
    }

    // MARK: - ClientMessageType 라운드트립

    /// ClientMessageType 열거형 인코드/디코드
    func testClientMessageTypeRoundTrip() throws {
        let types: [ClientMessageType] = [.connectionHello, .buttonPress, .buttonRelease, .profileSwitch]
        for msgType in types {
            let encoded = try JSONEncoder().encode(msgType)
            let decoded = try JSONDecoder().decode(ClientMessageType.self, from: encoded)
            XCTAssertEqual(decoded, msgType, "ClientMessageType.\(msgType) 라운드트립 실패")
        }
    }

    /// ClientMessageType rawValue 확인
    func testClientMessageTypeRawValues() {
        XCTAssertEqual(ClientMessageType.connectionHello.rawValue, "connection:hello")
        XCTAssertEqual(ClientMessageType.buttonPress.rawValue, "button:press")
        XCTAssertEqual(ClientMessageType.buttonRelease.rawValue, "button:release")
        XCTAssertEqual(ClientMessageType.profileSwitch.rawValue, "profile:switch")
    }

    // MARK: - JSON 구조 검증

    /// Message JSON 키 확인
    func testMessageJSONKeys() throws {
        let message = Message(type: "test", payload: ["key": "value"], timestamp: 100.0)
        let encoded = try JSONEncoder().encode(message)
        let json = try JSONSerialization.jsonObject(with: encoded) as! [String: Any]

        XCTAssertNotNil(json["type"])
        XCTAssertNotNil(json["payload"])
        XCTAssertNotNil(json["timestamp"])
        XCTAssertEqual(json["type"] as? String, "test")
    }

    /// Message가 배열 형태로도 인코드/디코드 가능한지 확인
    func testMessageArrayCoding() throws {
        let messages = [
            Message(type: "connection:ack", payload: [:]),
            Message(type: "button:press", payload: ["buttonId": "1"]),
            Message(type: "button:release", payload: ["buttonId": "1"])
        ]

        let encoded = try JSONEncoder().encode(messages)
        let decoded = try JSONDecoder().decode([Message].self, from: encoded)

        XCTAssertEqual(decoded.count, 3)
        XCTAssertEqual(decoded[0].type, "connection:ack")
        XCTAssertEqual(decoded[1].type, "button:press")
        XCTAssertEqual(decoded[2].type, "button:release")
    }
}
