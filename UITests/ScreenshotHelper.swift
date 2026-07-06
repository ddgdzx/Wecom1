import XCTest

final class ScreenshotHelper: XCTestCase {
    private func attach(_ name: String) {
        let att = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        att.name = name
        att.lifetime = .keepAlways
        add(att)
    }

    func testCapturePersonalInfoPage() {
        let app = XCUIApplication()
        app.launch()
        app.buttons["openDrawerButton"].tap()
        let card = app.staticTexts["但柘汐"]
        _ = card.waitForExistence(timeout: 3)
        card.tap()
        let signature = app.staticTexts["填写工作签名"]
        _ = signature.waitForExistence(timeout: 3)
        signature.tap()
        _ = app.staticTexts["15201413755"].waitForExistence(timeout: 3)
        sleep(1)
        attach("personal-info-top")
        app.swipeUp()
        sleep(1)
        attach("personal-info-bottom")
    }
}
