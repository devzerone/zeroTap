import Foundation

/// 프로필 데이터 모델
struct Profile: Codable, Sendable, Identifiable {
    let id: UUID
    var name: String
    var gridColumns: Int
    var gridRows: Int
    var buttons: [ButtonItem]
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String = "기본 프로필",
        gridColumns: Int = 4,
        gridRows: Int = 3,
        buttons: [ButtonItem] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.gridColumns = gridColumns
        self.gridRows = gridRows
        self.buttons = buttons
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
