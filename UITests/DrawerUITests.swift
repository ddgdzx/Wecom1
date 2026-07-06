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
        XCTAssertTrue(waitDrawer(open: false, hamburger: hamburger), "初始状态抽屉应是收起的")

        for i in 1...3 {
            // 等待上一步动画完全结束再点击，避免点击落在动画过程中被吞掉
            usleep(500_000)
            hamburger.tap()
            XCTAssertTrue(waitDrawer(open: true, hamburger: hamburger, timeout: 5), "第 \(i) 次：抽屉没有展开")

            usleep(500_000)
            // 点击右侧露出的主页面区域收回抽屉
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.93, dy: 0.5)).tap()
            XCTAssertTrue(waitDrawer(open: false, hamburger: hamburger, timeout: 5), "第 \(i) 次：抽屉没有收回")
        }
    }

    /// 抽屉底部「设置」→ 编辑弹窗 → 左上角「取消」；名片不再打开弹窗
    func testDrawerSettingsOpensEditorAndSheetCancel() {
        let app = XCUIApplication()
        app.launch()

        let hamburger = app.buttons["openDrawerButton"]
        XCTAssertTrue(hamburger.waitForExistence(timeout: 5), "找不到左上角按钮")
        hamburger.tap()
        XCTAssertTrue(waitDrawer(open: true, hamburger: hamburger), "抽屉没有展开")

        let sheetTitle = app.navigationBars["编辑资料"]

        // 「设置」应打开编辑弹窗
        let settings = app.staticTexts["设置"]
        XCTAssertTrue(settings.waitForExistence(timeout: 3), "找不到「设置」")
        settings.tap()
        XCTAssertTrue(sheetTitle.waitForExistence(timeout: 3), "点「设置」后编辑弹窗没有出现")

        let cancel = app.buttons["取消"]
        XCTAssertTrue(cancel.waitForExistence(timeout: 3), "编辑弹窗里找不到「取消」按钮")
        cancel.tap()

        // 弹窗消失即视为关闭成功
        let deadline = Date().addingTimeInterval(3)
        while sheetTitle.exists && Date() < deadline { usleep(200_000) }
        XCTAssertFalse(sheetTitle.exists, "点「取消」后弹窗没有关闭")
    }

    /// 抽屉名片 → 「我」页面 → 左上角下箭头关闭
    func testProfileCardOpensMePage() {
        let app = XCUIApplication()
        app.launch()

        let hamburger = app.buttons["openDrawerButton"]
        XCTAssertTrue(hamburger.waitForExistence(timeout: 5), "找不到左上角按钮")
        hamburger.tap()
        XCTAssertTrue(waitDrawer(open: true, hamburger: hamburger), "抽屉没有展开")

        let profileCard = app.staticTexts["但柘汐"]
        XCTAssertTrue(profileCard.waitForExistence(timeout: 3), "找不到抽屉顶部名片")
        profileCard.tap()

        // 「我」页面出现：以签名占位文字为标志
        let signature = app.staticTexts["填写工作签名"]
        XCTAssertTrue(signature.waitForExistence(timeout: 3), "点名片后「我」页面没有出现")
        XCTAssertTrue(app.staticTexts["收藏"].exists, "「我」页面缺少「收藏」卡片")
        XCTAssertTrue(app.staticTexts["红包"].exists, "「我」页面缺少「红包」卡片")
        XCTAssertTrue(app.staticTexts["通勤"].exists, "「我」页面缺少「通勤」卡片")

        // 下箭头关闭
        let close = app.buttons["meCloseButton"]
        XCTAssertTrue(close.waitForExistence(timeout: 3), "找不到「我」页面的关闭按钮")
        close.tap()

        let deadline = Date().addingTimeInterval(3)
        while signature.exists && Date() < deadline { usleep(200_000) }
        XCTAssertFalse(signature.exists, "点下箭头后「我」页面没有关闭")
    }

    /// 「我」页名片模块 → 「个人信息」页 → 返回箭头回到「我」
    func testMeCardOpensPersonalInfoPage() {
        let app = XCUIApplication()
        app.launch()

        let hamburger = app.buttons["openDrawerButton"]
        XCTAssertTrue(hamburger.waitForExistence(timeout: 5), "找不到左上角按钮")
        hamburger.tap()
        XCTAssertTrue(waitDrawer(open: true, hamburger: hamburger), "抽屉没有展开")

        app.staticTexts["但柘汐"].tap()
        let signature = app.staticTexts["填写工作签名"]
        XCTAssertTrue(signature.waitForExistence(timeout: 3), "「我」页面没有出现")

        // 点名片模块进入「个人信息」
        signature.tap()
        let phoneRow = app.staticTexts["15201413755"]
        XCTAssertTrue(phoneRow.waitForExistence(timeout: 3), "点名片后「个人信息」页没有出现")
        XCTAssertTrue(app.staticTexts["对外信息显示"].exists, "缺少「对外信息显示」行")
        XCTAssertTrue(app.staticTexts["23级北初中3班"].exists, "缺少班级行")

        // 验证页面可滚动到底部的班级行
        app.swipeUp()
        XCTAssertTrue(app.staticTexts["行业标签"].waitForExistence(timeout: 3), "滑动后看不到「行业标签」")

        // 返回
        let back = app.buttons["personalInfoBackButton"]
        XCTAssertTrue(back.waitForExistence(timeout: 3), "找不到返回按钮")
        back.tap()
        XCTAssertTrue(app.staticTexts["收藏"].waitForExistence(timeout: 3), "返回后没有回到「我」页面")
    }

    /// 「设置」里修改性别/手机 → 保存 → 「个人信息」页显示新值
    func testEditProfileFieldsReflectInPersonalInfo() {
        let app = XCUIApplication()
        app.launch()

        let hamburger = app.buttons["openDrawerButton"]
        XCTAssertTrue(hamburger.waitForExistence(timeout: 5), "找不到左上角按钮")
        hamburger.tap()
        XCTAssertTrue(waitDrawer(open: true, hamburger: hamburger), "抽屉没有展开")

        // 打开设置（编辑资料）
        app.staticTexts["设置"].tap()
        XCTAssertTrue(app.navigationBars["编辑资料"].waitForExistence(timeout: 3), "编辑弹窗没有出现")

        // 改性别为「女」
        let female = app.buttons["女"]
        XCTAssertTrue(female.waitForExistence(timeout: 3), "找不到性别选择器")
        female.tap()

        // 改手机号
        let phoneField = app.textFields["手机"]
        XCTAssertTrue(phoneField.waitForExistence(timeout: 3), "找不到手机输入框")
        phoneField.tap()
        phoneField.press(forDuration: 1.2)
        if app.menuItems["全选"].waitForExistence(timeout: 2) {
            app.menuItems["全选"].tap()
        } else if app.menuItems["Select All"].waitForExistence(timeout: 2) {
            app.menuItems["Select All"].tap()
        }
        phoneField.typeText("13800001111")

        app.buttons["保存"].tap()

        // 进「个人信息」核对
        app.staticTexts["但柘汐"].tap()
        let signature = app.staticTexts["填写工作签名"]
        XCTAssertTrue(signature.waitForExistence(timeout: 3), "「我」页面没有出现")
        signature.tap()

        XCTAssertTrue(app.staticTexts["女"].waitForExistence(timeout: 3), "「个人信息」里性别没有更新为女")
        XCTAssertTrue(app.staticTexts["13800001111"].exists, "「个人信息」里手机号没有更新")
    }
}
