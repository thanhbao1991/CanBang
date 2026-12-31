import XCTest

/// Mở app ở từng tư thế máy (hướng trọng lực giả lập), kiểm câu chữ cả hai tiếng và chụp ảnh vào /tmp/cham.
final class AnhTests: XCTestCase {
    private func mo(_ tieng: String, _ gia: String, chinh: Bool) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(\(tieng))", "-AppleLocale", tieng == "vi" ? "vi_VN" : "en_US",
                               "-gia", "g," + gia, "-daChinh", chinh ? "YES" : "NO"]
        app.launch()
        return app
    }

    private func chup(_ ten: String) {
        sleep(1)
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/cham/\(ten).png"))
    }

    private func cacTuThe(_ tieng: String) {
        let ds: [(ten: String, gia: String, so: String, vi: String, en: String)] = [
            ("1-nam-trai", "-0.06,0.005,-0.998", "3°", "Nâng cạnh trái", "Lift the left edge"),
            ("2-nam-tren", "0.004,0.09,-0.996", "5°", "Nâng cạnh trên", "Lift the top edge"),
            ("3-nam-duoi", "0.004,-0.03,-0.9995", "2°", "Nâng nhẹ cạnh dưới", "Lift the bottom edge a bit"),
            ("4-nam-goc", "0.012,0.014,-0.9998", "1°", "Nâng nhẹ góc trên bên phải", "Lift the top right corner a bit"),
            ("5-nam-phang", "0.001,0.0005,-1", "0°", "Phẳng rồi", "It's level"),
            ("6-dung-phai", "0.08,-0.996,-0.02", "5°", "Nâng cạnh phải", "Lift the right edge"),
            ("5b-nam-gan-phang", "-0.0035,0,-1", "0,2°", "Nâng nhẹ cạnh trái", "Lift the left edge a bit"),
            ("7-dung-thang", "0.001,-1,-0.01", "0°", "Thẳng rồi", "It's straight"),
            ("7b-dung-gan-thang", "0.0085,-1,-0.01", "0,5°", "Nâng nhẹ cạnh phải", "Lift the right edge a bit"),
            ("8-ngang-phai", "0.995,0.1,0", "6°", "Nâng cạnh phải", "Lift the right edge"),
            ("9-ngang-thang", "1,0.001,0", "0°", "Thẳng rồi", "It's straight"),
        ]
        for d in ds {
            let app = mo(tieng, d.gia, chinh: true)
            let chu = tieng == "vi" ? d.vi : d.en
            let o = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", chu)).firstMatch
            XCTAssertTrue(o.waitForExistence(timeout: 20), "\(tieng) \(d.ten): không thấy “\(chu)”")
            let so = tieng == "vi" ? d.so : d.so.replacingOccurrences(of: ",", with: ".")
            XCTAssertTrue(app.staticTexts[so].exists, "\(tieng) \(d.ten): không thấy số “\(so)”")
            chup("\(tieng)-\(d.ten)")
            app.terminate()
        }
    }

    private func chinhChuan(_ tieng: String) {
        func c(_ vi: String, _ en: String) -> String { tieng == "vi" ? vi : en }
        let app = mo(tieng, "0,0.02,-0.9998", chinh: false)
        XCTAssertTrue(app.buttons[c("Bắt đầu", "Start")].waitForExistence(timeout: 20))
        chup("\(tieng)-10-moi-chinh")
        app.buttons[c("Bắt đầu", "Start")].tap()
        XCTAssertTrue(app.staticTexts[c("Đặt máy nằm yên trên bàn", "Leave the phone still on the table")].waitForExistence(timeout: 10))
        chup("\(tieng)-11-chinh")
        app.buttons[c("Thôi", "Cancel")].tap()
        XCTAssertTrue(app.buttons[c("Để sau", "Later")].waitForExistence(timeout: 10))
        app.buttons[c("Để sau", "Later")].tap()
        XCTAssertTrue(app.buttons[c("Chỉnh chuẩn", "Calibrate")].waitForExistence(timeout: 10))
    }

    func testViet() { cacTuThe("vi") }
    func testAnh() { cacTuThe("en") }
    func testChinhViet() { chinhChuan("vi") }
    func testChinhAnh() { chinhChuan("en") }
}
