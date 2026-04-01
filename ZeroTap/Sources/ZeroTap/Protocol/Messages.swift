import Foundation

/// WebSocket 연결 상태
enum ConnectionState: String, Codable, Sendable {
    case disconnected
    case connecting
    case connected
    case error
}

/// 서버 -> 클라이언트 메시지 타입
enum ServerMessageType: String, Codable, Sendable {
    case connectionAck = "connection:ack"
    case profileSync = "profile:sync"
    case profileUpdated = "profile:updated"
    case buttonState = "button:state"
}

/// 클라이언트 -> 서버 메시지 타입
enum ClientMessageType: String, Codable, Sendable {
    case connectionHello = "connection:hello"
    case buttonPress = "button:press"
    case buttonRelease = "button:release"
    case profileSwitch = "profile:switch"
}

/// 기본 메시지 래퍼
struct Message: Codable, Sendable {
    let type: String
    let payload: [String: String]
    let timestamp: TimeInterval

    init(type: String, payload: [String: String] = [:], timestamp: TimeInterval = Date().timeIntervalSince1970) {
        self.type = type
        self.payload = payload
        self.timestamp = timestamp
    }
}
