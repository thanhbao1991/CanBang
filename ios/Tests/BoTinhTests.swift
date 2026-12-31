import XCTest
@testable import CanBang

final class BoTinhTests: XCTestCase {
    private let rad = Double.pi / 180

    override func setUp() { Ngon.ep = .vi }
    override func tearDown() { Ngon.ep = nil }

    /// Máy nằm, phía `huong` (độ, 0 = phải, 90 = đầu máy) thấp xuống `lech` độ.
    private func nam(_ lech: Double, _ huong: Double) -> TrongLuc {
        let s = sin(lech * rad)
        return TrongLuc(x: s * cos(huong * rad), y: s * sin(huong * rad), z: -cos(lech * rad))
    }

    /// Máy dựng, xoay `do_` độ theo chiều kim đồng hồ khi nhìn vào màn hình.
    private func dung(_ do_: Double) -> TrongLuc { TrongLuc(x: sin(do_ * rad), y: -cos(do_ * rad), z: 0) }

    private func chay(_ g: TrongLuc, giay: Double = 1, _ b: inout BoTinh, tu: Double = 0) {
        for i in 0...Int(giay * 60) { b.nhan(g, luc: tu + Double(i) / 60) }
    }

    func testNamBaoDungPhiaThap() {
        let ds: [(Double, Phia)] = [(0, .phai), (45, .phaiXa), (90, .xa), (135, .traiXa), (180, .trai), (-135, .traiGan), (-90, .gan), (-45, .phaiGan)]
        for (h, p) in ds {
            var b = BoTinh(); chay(nam(5, h), &b)
            XCTAssertTrue(b.ketQua.nam)
            XCTAssertEqual(b.ketQua.phia, p)
            XCTAssertEqual(b.ketQua.doLech, 5, accuracy: 0.01)
            XCTAssertFalse(b.ketQua.phang)
        }
    }

    func testBiLanVePhiaThap() {
        var b = BoTinh(); chay(nam(5, 180), &b)
        XCTAssertLessThan(b.ketQua.biX, -0.3)
        b = BoTinh(); chay(nam(5, 90), &b)   // đầu máy thấp → bi lên phía trên màn hình
        XCTAssertLessThan(b.ketQua.biY, -0.3)
    }

    func testPhangPhaiGiuMotLucVaKhongNhapNhay() {
        var b = BoTinh()
        chay(nam(0.08, 0), giay: 0.2, &b); XCTAssertFalse(b.ketQua.phang)
        chay(nam(0.08, 0), giay: 0.6, &b, tu: 0.2); XCTAssertTrue(b.ketQua.phang)
        chay(nam(0.13, 0), &b, tu: 1); XCTAssertTrue(b.ketQua.phang)
        chay(nam(0.2, 0), &b, tu: 3); XCTAssertFalse(b.ketQua.phang)
        chay(nam(0.13, 0), &b, tu: 5); XCTAssertFalse(b.ketQua.phang)
    }

    /// Chủ quán 31/12: lệch 0,5° mà đã báo "Thẳng rồi", bi còn nằm lệch.
    func testLechNuaDoChuaPhaiThang() {
        for lech in [0.49, 0.2] {
            var b = BoTinh(); chay(dung(lech), &b)
            XCTAssertFalse(b.ketQua.phang)
            XCTAssertEqual(b.ketQua.cauDoc, "Nâng nhẹ cạnh phải")
            XCTAssertGreaterThan(b.ketQua.biX, BoTinh.quangBi(BoTinh.phang))
            b = BoTinh(); chay(nam(lech, 180), &b)
            XCTAssertFalse(b.ketQua.phang)
            XCTAssertLessThan(b.ketQua.biX, -BoTinh.quangBi(BoTinh.phang))
        }
    }

    func testBaoPhangThiBiDungTam() {
        for g in [nam(0.08, 45), dung(0.08)] {
            var b = BoTinh(); chay(g, &b)
            XCTAssertTrue(b.ketQua.phang)
            XCTAssertEqual(b.ketQua.biX, 0)
            XCTAssertEqual(b.ketQua.biY, 0)
        }
    }

    func testTayRunQuanhMucKhongThiGiuBenCu() {
        var b = BoTinh(); chay(dung(0.3), &b)
        b.nhan(dung(-0.05), luc: 2); XCTAssertEqual(b.ketQua.phia, .phai)
        b.nhan(dung(-0.3), luc: 2.1); XCTAssertEqual(b.ketQua.phia, .trai)
    }

    func testDungXoayChuTheoMayVaBaoDungBen() {
        for goc in [0.0, 90, 180, 270] {
            var b = BoTinh(); chay(dung(goc + 6), &b)
            XCTAssertFalse(b.ketQua.nam)
            XCTAssertEqual(b.ketQua.phia, .phai, "xoay \(goc)")
            XCTAssertEqual(b.ketQua.doLech, 6, accuracy: 0.01)
            // Máy xoay thuận chiều kim đồng hồ thì chữ phải xoay ngược lại đúng chừng đó.
            XCTAssertEqual(BoTinh.gon(b.ketQua.goc + goc), 0, accuracy: 0.01)
            b = BoTinh(); chay(dung(goc - 6), &b)
            XCTAssertEqual(b.ketQua.phia, .trai)
            b = BoTinh(); chay(dung(goc), &b)
            XCTAssertTrue(b.ketQua.phang)
        }
    }

    func testMayNguaRaSauKhiDungKhongLamSai() {
        let ng = 20 * rad
        var b = BoTinh(); chay(TrongLuc(x: 0, y: -cos(ng), z: -sin(ng)), &b)
        XCTAssertFalse(b.ketQua.nam)
        XCTAssertTrue(b.ketQua.phang)
    }

    func testTruDoKenhCuaMay() {
        var b = BoTinh(); b.kenhY = sin(1.2 * rad)
        chay(nam(1.2, 90), &b)
        XCTAssertTrue(b.ketQua.phang)
    }

    func testCauNoi() {
        var b = BoTinh(); chay(nam(1.4, 180), &b)
        XCTAssertEqual(b.ketQua.cauDoc, "Nâng nhẹ cạnh trái")
        XCTAssertEqual(b.ketQua.chuTaiCanh(), "Nâng nhẹ cạnh này")
        b = BoTinh(); chay(dung(16), &b)
        XCTAssertEqual(b.ketQua.cauDoc, "Nâng cạnh phải")
        b = BoTinh(); chay(nam(5, 45), &b)
        XCTAssertEqual(b.ketQua.cauDoc, "Nâng góc trên bên phải")
        XCTAssertEqual(b.ketQua.chuTaiCanh(), "Nâng góc này")
        b = BoTinh(); chay(nam(0, 0), &b)
        XCTAssertEqual(b.ketQua.cauDoc, "Phẳng rồi")
    }

    /// Chủ quán 31/12: số phải đếm từng độ về đúng 0° như app Đo.
    func testConSoDemTungDoVeKhong() {
        let ds: [(Double, String)] = [(16.2, "16°"), (3.4, "3°"), (1.6, "2°"), (0.97, "1°"), (0.9, "0,9°"), (0.49, "0,5°"), (0.2, "0,2°"), (0.05, "0°"), (0, "0°")]
        for (lech, so) in ds {
            var b = BoTinh(); chay(dung(lech), &b); XCTAssertEqual(b.ketQua.chuSo, so)
            b = BoTinh(); chay(nam(lech, 90), &b); XCTAssertEqual(b.ketQua.chuSo, so)
        }
        // Chưa báo phẳng thì chưa được hiện 0°.
        var b = BoTinh(); b.nhan(dung(0), luc: 0)
        XCTAssertFalse(b.ketQua.phang)
        XCTAssertEqual(b.ketQua.chuSo, "0,1°")
        Ngon.ep = .en
        b = BoTinh(); chay(dung(0.49), &b); XCTAssertEqual(b.ketQua.chuSo, "0.5°")
    }

    func testCauNoiTiengAnh() {
        Ngon.ep = .en
        var b = BoTinh(); chay(nam(1.4, 180), &b)
        XCTAssertEqual(b.ketQua.cauDoc, "Lift the left edge a bit")
        XCTAssertEqual(b.ketQua.chuTaiCanh(), "Lift this edge a\u{00A0}bit")
        b = BoTinh(); chay(nam(5, -45), &b)
        XCTAssertEqual(b.ketQua.cauDoc, "Lift the bottom right corner")
        XCTAssertEqual(b.ketQua.chuTaiCanh(), "Lift this corner")
        b = BoTinh(); chay(dung(0), &b)
        XCTAssertEqual(b.ketQua.cauDoc, "It's straight")
    }
}

final class HieuChuanTests: XCTestCase {
    /// Bàn dốc `ban`, máy kênh `kenh`; đo hai lần xoay nửa vòng phải ra đúng `kenh`.
    private func do2Lan(ban: (Double, Double), kenh: (Double, Double), xoay: Double = 180) -> HieuChuan {
        var h = HieuChuan(), t = 0.0
        func g(_ dau: Double) -> TrongLuc {
            let x = dau * ban.0 + kenh.0, y = dau * ban.1 + kenh.1
            return TrongLuc(x: x, y: y, z: -(1 - x * x - y * y).squareRoot())
        }
        for _ in 0..<120 { h.nhan(g(1), huong: 20, luc: t); t += 1 / 60 }
        XCTAssertEqual(h.buoc, .xoay)
        for i in 0..<60 { h.nhan(g(1), huong: 20 + xoay * Double(i) / 60, luc: t); t += 1 / 60 }
        for _ in 0..<120 { h.nhan(g(-1), huong: 20 + xoay, luc: t); t += 1 / 60 }
        return h
    }

    func testTachDuocDoKenhKhoiDoDocBan() {
        let h = do2Lan(ban: (0.03, -0.02), kenh: (0.004, 0.021))
        XCTAssertEqual(h.buoc, .xong)
        XCTAssertEqual(h.kenhX, 0.004, accuracy: 0.0005)
        XCTAssertEqual(h.kenhY, 0.021, accuracy: 0.0005)
    }

    func testChuaXoayDuNuaVongThiChuaXong() {
        XCTAssertEqual(do2Lan(ban: (0.03, 0), kenh: (0, 0.02), xoay: 120).buoc, .xoay)
    }

    func testKenhQuaLonThiBaoHong() {
        XCTAssertEqual(do2Lan(ban: (0, 0), kenh: (0, 0.12)).buoc, .hong)
    }

    func testCamTrenTayRungThiKhongDo() {
        var h = HieuChuan()
        for i in 0..<300 { h.nhan(TrongLuc(x: i % 20 < 10 ? 0 : 0.02, y: 0, z: -0.9998), huong: 0, luc: Double(i) / 60) }
        XCTAssertEqual(h.buoc, .lanMot)
    }
}

final class ChuTests: XCTestCase {
    override func tearDown() { Ngon.ep = nil }

    func testMoiTiengDuVaCoThuMucRieng() {
        XCTAssertEqual(Set(Chu.ds.map(\.ma)).count, 12)
        for c in Chu.ds {
            XCTAssertTrue(Bundle.main.localizations.contains(c.ma), "\(c.ma): thiếu thư mục .lproj hoặc chưa khai trong Info.plist")
            XCTAssertEqual(Set(c.phia).count, 8, c.ma)
            for cau in [c.nang, c.nangNhe] { XCTAssertEqual(cau.components(separatedBy: "%@").count, 2, "\(c.ma): \(cau)") }
            XCTAssertNotEqual(c.nang, c.nangNhe, c.ma)
        }
    }

    /// Mảng đứng rộng 76 điểm: dòng dài quá thì chữ bị ép nhỏ hoặc cắt.
    func testChuMangDungVuaBeNgang() {
        for c in Chu.ds {
            Ngon.ep = c
            for lech in [0.02, 0.09] {
                var b = BoTinh(); b.nhan(TrongLuc(x: lech, y: 0, z: -1), luc: 0)
                let dong = b.ketQua.chuTaiCanh(dung: true).components(separatedBy: "\n")
                XCTAssertLessThanOrEqual(dong.count, 5, "\(c.ma): \(dong)")
                for d in dong { XCTAssertLessThanOrEqual(d.unicodeScalars.reduce(0) { $0 + ($1.value > 0x2E80 ? 2 : 1) }, 8, "\(c.ma): \(d)") }
                XCTAssertFalse(b.ketQua.chuTaiCanh().contains("|"))
                XCTAssertGreaterThanOrEqual(CanhNang.coChu(b.ketQua.chuTaiCanh(dung: true)), 15, "\(c.ma): chữ bị thu quá nhỏ")
            }
        }
    }

    func testTiengKhacDocDungCau() {
        var b = BoTinh(); b.nhan(TrongLuc(x: -0.02, y: 0, z: -1), luc: 0)
        let mau: [(Chu, String, String)] = [(.de, "Linke Kante etwas anheben", "1°"), (.ja, "左の辺を少し上げてください", "1°"), (.ko, "왼쪽 가장자리를 조금 올리세요", "1°"), (.fr, "Relevez un peu le bord gauche", "1°")]
        for (c, cau, so) in mau { Ngon.ep = c; XCTAssertEqual(b.ketQua.cauDoc, cau); XCTAssertEqual(b.ketQua.chuSo, so) }
        b = BoTinh(); b.nhan(TrongLuc(x: 0.0087, y: 0, z: -1), luc: 0)
        Ngon.ep = .de; XCTAssertEqual(b.ketQua.chuSo, "0,5°")
        Ngon.ep = .ja; XCTAssertEqual(b.ketQua.chuSo, "0.5°")
    }
}
