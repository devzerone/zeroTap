import XCTest
@testable import ZeroTap

final class ZeroTapTests: XCTestCase {
    func testProfileCreation() throws {
        let profile = Profile()
        XCTAssertEqual(profile.name, "기본 프로필")
        XCTAssertEqual(profile.gridColumns, 4)
        XCTAssertEqual(profile.gridRows, 3)
        XCTAssertTrue(profile.buttons.isEmpty)
    }

    func testButtonCreation() throws {
        let button = ButtonItem(label: "테스트 버튼", iconName: "play.fill")
        XCTAssertEqual(button.label, "테스트 버튼")
        XCTAssertEqual(button.iconName, "play.fill")
        XCTAssertEqual(button.action, .none)
    }

    func testProfileEncoding() throws {
        let profile = Profile(name: "스트리밍")
        let data = try JSONEncoder().encode(profile)
        let decoded = try JSONDecoder().decode(Profile.self, from: data)
        XCTAssertEqual(decoded.name, "스트리밍")
    }

    func testMessageEncoding() throws {
        let message = Message(type: "button:press", payload: ["buttonId": "test-123"])
        let data = try JSONEncoder().encode(message)
        let decoded = try JSONDecoder().decode(Message.self, from: data)
        XCTAssertEqual(decoded.type, "button:press")
        XCTAssertEqual(decoded.payload["buttonId"], "test-123")
    }
}
