import Foundation

/// 버튼 데이터 모델
struct ButtonItem: Codable, Sendable, Identifiable {
    let id: UUID
    var label: String
    var iconName: String
    var action: ActionItem
    var pageId: UUID?
    var position: Int

    init(
        id: UUID = UUID(),
        label: String = "",
        iconName: String = "square",
        action: ActionItem = .none,
        pageId: UUID? = nil,
        position: Int = 0
    ) {
        self.id = id
        self.label = label
        self.iconName = iconName
        self.action = action
        self.pageId = pageId
        self.position = position
    }
}
