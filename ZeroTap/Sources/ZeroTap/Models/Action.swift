import Foundation

/// 버튼 액션 정의
enum ActionItem: String, Codable, Sendable {
    case none
    case obsScene
    case obsToggleSource
    case obsRecord
    case obsStream
    case spotifyPlay
    case spotifyNext
    case spotifyPrevious
    case mediaPlayPause
    case mediaVolumeUp
    case mediaVolumeDown
    case folder
}
