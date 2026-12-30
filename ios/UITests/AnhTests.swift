import XCTest

/// Mở app ở từng tư thế máy (hướng trọng lực giả lập), kiểm câu chữ và chụp ảnh vào /tmp/cham.
final class AnhTests: XCTestCase {
    private func mo(_ ten: String, _ gia: String, _ chu: String, chinh: Bool = true) {
        let app = XCUIApplication()
        app.launchArguments = ["-gia", gia, "-daChinh", chinh ? "YES" : "NO"]
        app.launch()
        let o = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", chu)).firstMatch
        XCTAssertTrue(o.waitForExistence(timeout: 20), "\(ten): không thấy “\(chu)”")
        sleep(1)
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/cham/\(ten).png"))
        app.terminate()
    }

    func testCacTuThe() {
        mo("1-nam-trai-thap", "-0.06,0.005,-0.998", "Nâng cạnh trái")
        mo("1b-nam-xa-thap", "0.004,0.09,-0.996", "Nâng cạnh trên")
        mo("1c-nam-gan-thap", "0.004,-0.03,-0.9995", "Nâng nhẹ cạnh dưới")
        mo("2-nam-goc", "0.012,0.014,-0.9998", "Nâng nhẹ góc trên bên phải")
        mo("3-nam-phang", "0.002,0.001,-1", "Phẳng rồi")
        mo("4-dung-phai-thap", "0.08,-0.996,-0.02", "Nâng cạnh phải")
        mo("5-dung-thang", "0.002,-1,-0.01", "Thẳng rồi")
        mo("6-ngang-phai-thap", "0.995,0.1,0", "Nâng cạnh phải")
        mo("7-ngang-thang", "1,0.003,0", "Thẳng rồi")
        mo("8-moi-chinh", "0,0.02,-0.9998", "Chỉnh một lần cho chuẩn", chinh: false)
    }

    func testMoChinhChuan() {
        let app = XCUIApplication()
        app.launchArguments = ["-gia", "0,0.02,-0.9998", "-daChinh", "NO"]
        app.launch()
        XCTAssertTrue(app.buttons["Bắt đầu"].waitForExistence(timeout: 20))
        app.buttons["Bắt đầu"].tap()
        XCTAssertTrue(app.staticTexts["Đặt máy nằm yên trên bàn"].waitForExistence(timeout: 10))
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/cham/9-chinh.png"))
        app.buttons["Thôi"].tap()
        XCTAssertTrue(app.buttons["Để sau"].waitForExistence(timeout: 10))
        app.buttons["Để sau"].tap()
        XCTAssertTrue(app.buttons["Chỉnh chuẩn"].waitForExistence(timeout: 10))
    }
}
