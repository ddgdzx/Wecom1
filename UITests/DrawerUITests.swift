import XCTest

final class DrawerUITests: XCTestCase {

    /// 等待元素变为可点击（可见且可命中）
    private func waitHittable(_ element: XCUIElement, timeout: TimeInterval = 3) -> Bool {
        let predicate = NSPredicate(format: "isHittable == true")
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        return XCTWaiter().wait(for: [expectation], timeout: timeout) == .completed
    }

    /// 抽屉展开时主页面整体右移约 82% 屏宽；用左上角按钮的实际横坐标
    /// 判断抽屉真实开合状态（accessibility 的 exists/isHittable 均不可靠）
    private func waitDrawer(open: Bool, hamburger: XCUIElement, timeout: TimeInterval = 3) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            let x = hamburger.frame.minX
            if open ? (x > 200) : (x < 100) { return true }
            usleep(200_000)
        }
        return false
    }

    func testTopLeftButtonOpensDrawer() {
        let app = XCUIApplication()
        app.launch()

        let hamburger = app.buttons["openDrawerButton"]
        XCTAssertTrue(hamburger.waitForExistence(timeout: 5), "找不到左上角按钮")
        XCTAssertTrue(waitDrawer(open: false, hamburger: hamburger), "初始状态抽屉应是收起的")
        hamburger.tap()
        XCTAssertTrue(waitDrawer(open: true, hamburger: hamburger), "点击左上角按钮后抽屉没有展开")
    }

    /// 打开 → 点主页面收回 → 再次打开，验证多次循环后按钮仍可用
    func testDrawerOpenCloseReopenCycle() {
        let app = XCUIApplication()
        app.launch()

        let hamburger = app.buttons["openDrawerButton"]
        XCTAssertTrue(hamburger.waitForExistence(timeout: 5), "找不到左上角按钮")

        for i in 1...3 {
            hamburger.tap()
            XCTAssertTrue(waitDrawer(open: true, hamburger: hamburger), "第 \(i) 次：抽屉没有展开")

            // 点击右侧露出的主页面区域收回抽屉
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.93, dy: 0.5)).tap()
            XCTAssertTrue(waitDrawer(open: false, hamburger: hamburger), "第 \(i) 次：抽屉没有收回")
        }
    }

    /// 抽屉左上角的个人资料按钮 → 编辑弹窗 → 左上角「取消」
    func testDrawerProfileButtonAndSheetCancel() {
        let app = XCUIApplication()
        app.launch()

        let hamburger = app.buttons["openDrawerButton"]
        XCTAssertTrue(hamburger.waitForExistence(timeout: 5), "找不到左上角按钮")
        hamburger.tap()
        XCTAssertTrue(waitDrawer(open: true, hamburger: hamburger), "抽屉没有展开")

        let profileButton = app.staticTexts["但柘汐"]
        XCTAssertTrue(profileButton.waitForExistence(timeout: 3), "找不到抽屉左上角个人资料按钮")
        profileButton.tap()

        let sheetTitle = app.navigationBars["编辑资料"]
        XCTAssertTrue(sheetTitle.waitForExistence(timeout: 3), "点击个人资料后编辑弹窗没有出现")

        let cancel = app.buttons["取消"]
        XCTAssertTrue(cancel.waitForExistence(timeout: 3), "编辑弹窗里找不到「取消」按钮")
        cancel.tap()

        // 弹窗消失即视为关闭成功
        let deadline = Date().addingTimeInterval(3)
        while sheetTitle.exists && Date() < deadline { usleep(200_000) }
        XCTAssertFalse(sheetTitle.exists, "点「取消」后弹窗没有关闭")
    }
}
