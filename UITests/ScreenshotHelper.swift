import XCTest

final class ScreenshotHelper: XCTestCase {
    func testCaptureMessagesHome() {
        let app = XCUIApplication()
        app.launch()
        sleep(2)
        let att = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        att.name = "messages-avatars"
        att.lifetime = .keepAlways
        add(att)
    }
}
