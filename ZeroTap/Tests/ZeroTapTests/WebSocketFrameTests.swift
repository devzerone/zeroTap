import XCTest
@testable import ZeroTap

/// WebSocketFrame 파싱 및 생성 테스트
/// RFC 6455 기반 WebSocket 프레임 프로토콜 검증
final class WebSocketFrameTests: XCTestCase {

    // MARK: - 프레임 생성 테스트

    /// 서버에서 클라이언트로 텍스트 프레임 생성 (마스킹 없음)
    func testCreateTextFrame() throws {
        let payload = "Hello WebSocket".data(using: .utf8)!
        let frame = WebSocketFrame(opcode: .text, payload: payload, isMasked: false)

        // FIN 비트가 설정되어야 함
        XCTAssertTrue(frame.isFin)
        // 페이로드가 일치해야 함
        XCTAssertEqual(frame.payload, payload)
        // 텍스트 옵코드
        XCTAssertEqual(frame.opcode, .text)
    }

    /// 바이너리 프레임 생성 테스트
    func testCreateBinaryFrame() throws {
        let payload = Data([0x01, 0x02, 0x03, 0x04])
        let frame = WebSocketFrame(opcode: .binary, payload: payload, isMasked: false)

        XCTAssertEqual(frame.opcode, .binary)
        XCTAssertEqual(frame.payload, payload)
    }

    /// 핑 프레임 생성 테스트
    func testCreatePingFrame() throws {
        let payload = Data("ping".utf8)
        let frame = WebSocketFrame(opcode: .ping, payload: payload, isMasked: false)

        XCTAssertEqual(frame.opcode, .ping)
        XCTAssertTrue(frame.isFin)
    }

    /// 퐁 프레임 생성 테스트
    func testCreatePongFrame() throws {
        let payload = Data("pong".utf8)
        let frame = WebSocketFrame(opcode: .pong, payload: payload, isMasked: false)

        XCTAssertEqual(frame.opcode, .pong)
    }

    /// 닫기 프레임 생성 테스트
    func testCreateCloseFrame() throws {
        let frame = WebSocketFrame(opcode: .close, payload: Data(), isMasked: false)

        XCTAssertEqual(frame.opcode, .close)
    }

    // MARK: - 프레임 직렬화 테스트

    /// 짧은 페이로드 (125바이트 이하) 직렬화 - 7비트 길이
    func testSerializeShortPayload() throws {
        let payload = Data("Hello".utf8)
        let frame = WebSocketFrame(opcode: .text, payload: payload, isMasked: false)
        let data = frame.serialize()

        // 첫 번째 바이트: FIN(0x80) + text opcode(0x01) = 0x81
        XCTAssertEqual(data[0], 0x81)
        // 두 번째 바이트: 마스크 비트(0) + 길이(5)
        XCTAssertEqual(data[1], 0x05)
        // 페이로드
        XCTAssertEqual(data[2..<7], payload)
    }

    /// 중간 페이로드 (126-65535바이트) 직렬화 - 16비트 길이
    func testSerializeMediumPayload() throws {
        let payload = Data(repeating: 0x41, count: 200)
        let frame = WebSocketFrame(opcode: .text, payload: payload, isMasked: false)
        let data = frame.serialize()

        // 첫 번째 바이트: FIN + text opcode
        XCTAssertEqual(data[0], 0x81)
        // 두 번째 바이트: 마스크 비트(0) + 126 (확장 길이 표시)
        XCTAssertEqual(data[1], 126)
        // 3-4바이트: 빅엔디안 UInt16 길이
        let highByte = UInt16(data[2])
        let lowByte = UInt16(data[3])
        let length = (highByte << 8) | lowByte
        XCTAssertEqual(Int(length), 200)
    }

    /// 긴 페이로드 (65536바이트 이상) 직렬화 - 64비트 길이
    func testSerializeLargePayload() throws {
        let payload = Data(repeating: 0x42, count: 70000)
        let frame = WebSocketFrame(opcode: .binary, payload: payload, isMasked: false)
        let data = frame.serialize()

        XCTAssertEqual(data[0], 0x82) // FIN + binary opcode
        XCTAssertEqual(data[1], 127) // 64비트 확장 길이 표시
        var length: UInt64 = 0
        for i in 0..<8 {
            length = (length << 8) | UInt64(data[2 + i])
        }
        XCTAssertEqual(length, 70000)
    }

    /// 마스킹된 프레임 직렬화 (클라이언트 -> 서버)
    func testSerializeMaskedFrame() throws {
        let payload = Data("Hello".utf8)
        let maskingKey: [UInt8] = [0x37, 0xfa, 0x21, 0x3d]
        let frame = WebSocketFrame(opcode: .text, payload: payload, isMasked: true, maskingKey: maskingKey)
        let data = frame.serialize()

        // 마스크 비트가 설정되어야 함
        XCTAssertTrue(data[1] & 0x80 != 0)
        // 마스킹 키가 포함되어야 함
        XCTAssertEqual(data[2], 0x37)
        XCTAssertEqual(data[3], 0xfa)
        XCTAssertEqual(data[4], 0x21)
        XCTAssertEqual(data[5], 0x3d)
        // 페이로드는 마스킹되어 원본과 다름
        let maskedPayload = data[6..<11]
        XCTAssertNotEqual(maskedPayload, payload)
    }

    // MARK: - 프레임 파싱 테스트

    /// 마스킹되지 않은 텍스트 프레임 파싱
    func testParseUnmaskedTextFrame() throws {
        var data = Data()
        data.append(0x81) // FIN + text opcode
        data.append(0x05) // 길이 5
        data.append(contentsOf: "Hello".utf8)

        let frame = try WebSocketFrame.parse(data)
        XCTAssertEqual(frame.opcode, .text)
        XCTAssertTrue(frame.isFin)
        XCTAssertFalse(frame.isMasked)
        XCTAssertEqual(frame.payload, Data("Hello".utf8))
    }

    /// 마스킹된 텍스트 프레임 파싱 (클라이언트 -> 서버)
    func testParseMaskedTextFrame() throws {
        let originalPayload = Data("Hello".utf8)
        let maskingKey: [UInt8] = [0x37, 0xfa, 0x21, 0x3d]
        let maskedPayload = WebSocketFrame.applyMask(originalPayload, maskingKey: maskingKey)

        var data = Data()
        data.append(0x81) // FIN + text opcode
        data.append(0x80 | 0x05) // MASK + 길이 5
        data.append(contentsOf: maskingKey)
        data.append(maskedPayload)

        let frame = try WebSocketFrame.parse(data)
        XCTAssertEqual(frame.opcode, .text)
        XCTAssertTrue(frame.isMasked)
        // 파싱 시 자동으로 언마스킹되어야 함
        XCTAssertEqual(frame.payload, originalPayload)
    }

    /// 닫기 프레임 파싱
    func testParseCloseFrame() throws {
        var data = Data()
        data.append(0x88) // FIN + close opcode
        data.append(0x00) // 길이 0

        let frame = try WebSocketFrame.parse(data)
        XCTAssertEqual(frame.opcode, .close)
        XCTAssertTrue(frame.payload.isEmpty)
    }

    /// 핑 프레임 파싱
    func testParsePingFrame() throws {
        let payload = Data("heartbeat".utf8)
        var data = Data()
        data.append(0x89) // FIN + ping opcode
        data.append(UInt8(payload.count))
        data.append(payload)

        let frame = try WebSocketFrame.parse(data)
        XCTAssertEqual(frame.opcode, .ping)
        XCTAssertEqual(frame.payload, payload)
    }

    /// 중간 길이 프레임 파싱 (16비트 길이)
    func testParseMediumFrame() throws {
        let payload = Data(repeating: 0x61, count: 300)
        var data = Data()
        data.append(0x81) // FIN + text opcode
        data.append(126) // 16비트 확장 길이 표시
        data.append(contentsOf: withUnsafeBytes(of: UInt16(300).bigEndian) { Array($0) })
        data.append(payload)

        let frame = try WebSocketFrame.parse(data)
        XCTAssertEqual(frame.payload.count, 300)
    }

    /// 유효하지 않은 데이터 파싱 시 에러 발생
    func testParseInvalidDataThrowsError() throws {
        let emptyData = Data()
        XCTAssertThrowsError(try WebSocketFrame.parse(emptyData))
    }

    /// 불완전한 프레임 데이터 파싱 시 에러 발생
    func testParseIncompleteFrameThrowsError() throws {
        var data = Data()
        data.append(0x81) // FIN + text opcode
        data.append(0x10) // 길이 16
        data.append(contentsOf: "Short".utf8) // 실제로는 5바이트만

        XCTAssertThrowsError(try WebSocketFrame.parse(data))
    }

    // MARK: - 마스킹 유틸리티 테스트

    /// 마스킹 적용 및 복원 테스트
    func testMaskingRoundTrip() {
        let payload = Data("Test payload data".utf8)
        let maskingKey: [UInt8] = [0xAB, 0xCD, 0xEF, 0x01]

        let masked = WebSocketFrame.applyMask(payload, maskingKey: maskingKey)
        XCTAssertNotEqual(masked, payload)

        let unmasked = WebSocketFrame.applyMask(masked, maskingKey: maskingKey)
        XCTAssertEqual(unmasked, payload)
    }

    /// 빈 페이로드 마스킹 테스트
    func testMaskEmptyPayload() {
        let payload = Data()
        let maskingKey: [UInt8] = [0x12, 0x34, 0x56, 0x78]

        let masked = WebSocketFrame.applyMask(payload, maskingKey: maskingKey)
        XCTAssertEqual(masked.count, 0)
    }
}
