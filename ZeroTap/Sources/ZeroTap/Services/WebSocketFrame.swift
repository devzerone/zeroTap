import Foundation

// WebSocket 프레임 옵코드
// @MX:NOTE: RFC 6455 기반 WebSocket 프레임 프로토콜
enum WebSocketOpcode: UInt8, Sendable {
    case continuation = 0x0
    case text = 0x1
    case binary = 0x2
    case close = 0x8
    case ping = 0x9
    case pong = 0xA
}

// WebSocket 프레임 파싱 에러
enum WebSocketFrameError: Error, Sendable {
    case insufficientData
    case invalidOpcode
    case invalidPayloadLength
}

// RFC 6455 기반 WebSocket 프레임
// @MX:ANCHOR: WebSocket 프로토콜의 핵심 데이터 구조
// @MX:REASON: 서버-클라이언트 간 모든 메시지 전송에 사용됨
struct WebSocketFrame: Sendable {
    let isFin: Bool
    let opcode: WebSocketOpcode
    let isMasked: Bool
    let payload: Data
    let maskingKey: [UInt8]?

    init(opcode: WebSocketOpcode, payload: Data, isMasked: Bool = false, maskingKey: [UInt8]? = nil) {
        self.isFin = true
        self.opcode = opcode
        self.isMasked = isMasked
        self.maskingKey = maskingKey

        if isMasked, let key = maskingKey {
            self.payload = Self.applyMask(payload, maskingKey: key)
        } else {
            self.payload = payload
        }
    }

    // MARK: - 직렬화

    // 프레임을 바이트 데이터로 직렬화
    // @MX:NOTE: 서버->클라이언트는 마스킹 없음, 클라이언트->서버는 마스킹 필수
    func serialize() -> Data {
        var data = Data()

        // 첫 번째 바이트: FIN(0x80) + opcode
        var firstByte: UInt8 = isFin ? 0x80 : 0x00
        firstByte |= opcode.rawValue
        data.append(firstByte)

        // 두 번째 바이트: MASK 비트 + 페이로드 길이
        let actualPayloadLength = payload.count
        var secondByte: UInt8 = isMasked ? 0x80 : 0x00

        if actualPayloadLength <= 125 {
            secondByte |= UInt8(actualPayloadLength)
            data.append(secondByte)
        } else if actualPayloadLength <= UInt16.max {
            secondByte |= 126
            data.append(secondByte)
            data.append(UInt8(truncatingIfNeeded: actualPayloadLength >> 8))
            data.append(UInt8(truncatingIfNeeded: actualPayloadLength & 0xFF))
        } else {
            secondByte |= 127
            data.append(secondByte)
            for i in stride(from: 56, through: 0, by: -8) {
                data.append(UInt8(truncatingIfNeeded: (UInt64(actualPayloadLength) >> i) & 0xFF))
            }
        }

        // 마스킹 키 (클라이언트 -> 서버인 경우)
        if isMasked, let key = maskingKey {
            data.append(contentsOf: key)
        }

        // 페이로드
        data.append(payload)

        return data
    }

    // MARK: - 파싱

    // 바이트 데이터에서 WebSocket 프레임 파싱
    static func parse(_ data: Data) throws -> WebSocketFrame {
        guard data.count >= 2 else {
            throw WebSocketFrameError.insufficientData
        }

        let firstByte = data[0]
        let secondByte = data[1]

        // FIN 비트
        let isFin = (firstByte & 0x80) != 0

        // 옵코드
        let opcodeValue = firstByte & 0x0F
        guard let opcode = WebSocketOpcode(rawValue: opcodeValue) else {
            throw WebSocketFrameError.invalidOpcode
        }

        // 마스크 비트
        let isMasked = (secondByte & 0x80) != 0

        // 페이로드 길이
        var payloadLength = Int(secondByte & 0x7F)
        var offset = 2

        if payloadLength == 126 {
            guard data.count >= offset + 2 else {
                throw WebSocketFrameError.insufficientData
            }
            let highByte = UInt16(data[offset])
            let lowByte = UInt16(data[offset + 1])
            payloadLength = Int((highByte << 8) | lowByte)
            offset += 2
        } else if payloadLength == 127 {
            guard data.count >= offset + 8 else {
                throw WebSocketFrameError.insufficientData
            }
            var length: UInt64 = 0
            for i in 0..<8 {
                length = (length << 8) | UInt64(data[offset + i])
            }
            payloadLength = Int(length)
            offset += 8
        }

        // 마스킹 키
        var maskingKey: [UInt8]?
        if isMasked {
            guard data.count >= offset + 4 else {
                throw WebSocketFrameError.insufficientData
            }
            maskingKey = Array(data[offset..<offset+4])
            offset += 4
        }

        // 페이로드
        guard data.count >= offset + payloadLength else {
            throw WebSocketFrameError.insufficientData
        }
        var payload = Data(data[offset..<offset+payloadLength])

        // 언마스킹 (클라이언트 -> 서버)
        if isMasked, let key = maskingKey {
            payload = applyMask(payload, maskingKey: key)
        }

        return WebSocketFrame(
            isFin: isFin,
            opcode: opcode,
            isMasked: isMasked,
            payload: payload,
            maskingKey: maskingKey
        )
    }

    // 내부 초기화 (파싱 결과용)
    private init(isFin: Bool, opcode: WebSocketOpcode, isMasked: Bool, payload: Data, maskingKey: [UInt8]?) {
        self.isFin = isFin
        self.opcode = opcode
        self.isMasked = isMasked
        self.payload = payload
        self.maskingKey = maskingKey
    }

    // MARK: - 마스킹

    // XOR 마스킹 적용
    // @MX:NOTE: RFC 6455 섹션 5.3 - 클라이언트->서버 마스킹은 동일 함수로 양방향 적용 가능
    static func applyMask(_ data: Data, maskingKey: [UInt8]) -> Data {
        var result = Data(count: data.count)
        for i in 0..<data.count {
            result[i] = data[i] ^ maskingKey[i % 4]
        }
        return result
    }
}
