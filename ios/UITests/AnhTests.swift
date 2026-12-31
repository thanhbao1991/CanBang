import XCTest

/// Mở app ở từng tư thế máy (hướng trọng lực giả lập), kiểm câu chữ và chụp ảnh vào /tmp/cham.
class AnhGoc: XCTestCase {
    func mo(_ tieng: String, _ gia: String, chinh: Bool) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(\(tieng))", "-AppleLocale", tieng == "vi" ? "vi_VN" : tieng.replacingOccurrences(of: "-", with: "_"),
                               "-gia", "g," + gia, "-daChinh", chinh ? "YES" : "NO"]
        app.launch()
        return app
    }

    func chup(_ ten: String) {
        sleep(1)
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/cham/\(ten).png"))
    }

    func cacTuThe(_ tieng: String) {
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

    func chinhChuan(_ tieng: String) {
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

    /// Tiếng mới: chữ lấy thẳng từ bảng Chu, chỉ đi những tư thế có câu khác nhau rồi nhìn ảnh.
    func motTieng(_ c: Chu) {
        func cau(_ nhe: Bool, _ phia: Int) -> String { (nhe ? c.nangNhe : c.nang).replacingOccurrences(of: "%@", with: c.phia[phia]) }
        let ds: [(ten: String, gia: String, chu: String)] = [
            ("1-nam-trai", "-0.06,0.005,-0.998", cau(false, 4)),
            ("3-nam-duoi", "0.004,-0.03,-0.9995", cau(true, 6)),
            ("4-nam-goc", "0.012,0.014,-0.9998", cau(true, 1)),
            ("5-nam-phang", "0.001,0.0005,-1", c.phang),
            ("6-dung-phai", "0.08,-0.996,-0.02", cau(false, 0)),
            ("7-dung-thang", "0.001,-1,-0.01", c.thang),
            ("7b-dung-gan-thang", "0.0085,-1,-0.01", cau(true, 0)),
        ]
        for d in ds {
            let app = mo(c.ma, d.gia, chinh: true)
            let o = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", d.chu)).firstMatch
            XCTAssertTrue(o.waitForExistence(timeout: 20), "\(c.ma) \(d.ten): không thấy “\(d.chu)”")
            chup("\(c.ma)-\(d.ten)")
            app.terminate()
        }
        let app = mo(c.ma, "0,0.02,-0.9998", chinh: false)
        XCTAssertTrue(app.buttons[c.batDau].waitForExistence(timeout: 20), "\(c.ma): không thấy “\(c.batDau)”")
        XCTAssertTrue(app.staticTexts[c.viSao].exists)
        chup("\(c.ma)-10-moi-chinh")
        app.buttons[c.batDau].tap()
        XCTAssertTrue(app.staticTexts[c.datYen].waitForExistence(timeout: 10))
        chup("\(c.ma)-11-chinh")
        app.terminate()
    }
}

final class Nhom1: AnhGoc {
    func testViet() { cacTuThe("vi") }
    func testAnh() { cacTuThe("en") }
    func testChinhViet() { chinhChuan("vi") }
    func testChinhAnh() { chinhChuan("en") }
    func testEs() { motTieng(.es) }
    func testPt() { motTieng(.pt) }
    func testFr() { motTieng(.fr) }

    /// Đổi tiếng trong app: đổi ngay, mở lại vẫn nhớ, rồi trả về theo iPhone.
    func testDoiTieng() {
        func co(_ app: XCUIApplication, _ chu: String) { XCTAssertTrue(app.staticTexts[chu].waitForExistence(timeout: 20), "không thấy “\(chu)”") }
        var app = mo("vi", "0.001,0.0005,-1", chinh: true)
        co(app, Chu.vi.phang)
        app.buttons["nutNgon"].tap()
        XCTAssertTrue(app.buttons["tieng-de"].waitForExistence(timeout: 10))
        chup("vi-12-bang-tieng")
        app.buttons["tieng-de"].tap()
        co(app, Chu.de.phang)
        app.terminate()
        app = mo("vi", "0.001,-1,-0.01", chinh: true)
        co(app, Chu.de.thang)
        app.buttons["nutNgon"].tap()
        XCTAssertTrue(app.buttons["tieng-"].waitForExistence(timeout: 10))
        app.buttons["tieng-"].tap()
        co(app, Chu.vi.thang)
        app.terminate()
        app = mo("vi", "0,0.02,-0.9998", chinh: false)   // nút cũng có ở màn mời chỉnh lần đầu
        XCTAssertTrue(app.buttons["nutNgon"].waitForExistence(timeout: 20))
    }
}

final class Nhom2: AnhGoc {
    func testDe() { motTieng(.de) }
    func testIt() { motTieng(.it) }
    func testRu() { motTieng(.ru) }
    func testJa() { motTieng(.ja) }
    func testKo() { motTieng(.ko) }
    func testZh() { motTieng(.zh) }
    func testId() { motTieng(.id) }
}
