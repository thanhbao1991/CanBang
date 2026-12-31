import Foundation

/// Hướng trọng lực theo trục máy: x sang phải, y về phía đầu máy, z ra khỏi màn hình.
/// Máy nằm ngửa trên bàn phẳng = (0, 0, -1). Trọng lực ngả về phía nào thì phía đó THẤP.
struct TrongLuc: Equatable {
    var x: Double, y: Double, z: Double
}

/// Phía đang thấp, ngược chiều kim đồng hồ từ bên phải, mỗi nấc 45° (nhìn thẳng vào màn hình).
enum Phia: Int {
    case phai, phaiXa, xa, traiXa, trai, traiGan, gan, phaiGan

    /// Tên cạnh/góc của chính chiếc điện thoại (cho VoiceOver; trên màn hình thì cạnh đó tự sáng lên).
    var ten: String {
        switch self {
        case .phai: return T("cạnh phải", "right edge")
        case .trai: return T("cạnh trái", "left edge")
        case .xa: return T("cạnh trên", "top edge")
        case .gan: return T("cạnh dưới", "bottom edge")
        case .phaiXa: return T("góc trên bên phải", "top right corner")
        case .traiXa: return T("góc trên bên trái", "top left corner")
        case .phaiGan: return T("góc dưới bên phải", "bottom right corner")
        case .traiGan: return T("góc dưới bên trái", "bottom left corner")
        }
    }

    var laGoc: Bool { rawValue % 2 == 1 }
}

struct KetQua: Equatable {
    /// true: máy nằm (cân mặt bàn). false: máy dựng trên cạnh (cân kệ, tranh).
    var nam = true
    /// Góc quay nội dung (bội số của 90, cộng dồn) để chữ luôn đứng thẳng khi máy dựng.
    var goc = 0.0
    /// Lệch bao nhiêu độ, luôn ≥ 0.
    var doLech = 0.0
    var phia = Phia.phai
    var phang = false
    /// Chỗ viên bi: -1…1, x sang phải, y xuống dưới, tính trong khung chữ đã quay.
    var biX = 0.0
    var biY = 0.0
}

/// Đổi hướng trọng lực thành câu trả lời cho người dùng. Không dính cảm biến nên test được.
struct BoTinh {
    /// Dưới mức này là phẳng; đã phẳng rồi thì phải quá mức `thoi` mới báo lệch lại, cho khỏi nhấp nháy.
    /// 0,1° = kê lệch 1,7 mm trên 1 mét, sát mức nhỏ nhất cảm biến iPhone đo tin được.
    static let phang = 0.1, thoi = 0.15
    /// Phải giữ phẳng chừng này giây mới báo, cầm máy lia qua không tính.
    static let giu = 0.5
    /// Lệch từ mức này trở lên thì bi chạm mép.
    static let chamMep = 20.0

    /// Độ kênh sẵn của máy khi nằm (cụm camera sau lưng), lấy từ bước chỉnh chuẩn.
    var kenhX = 0.0, kenhY = 0.0
    private(set) var ketQua = KetQua()
    private var daCo = false
    private var phangTu: TimeInterval?

    /// Lệch ít vẫn thấy bi dời rõ (0,2° đã ra khỏi vòng giữa), lệch nhiều thì bi không văng khỏi khung.
    static func quangBi(_ doLech: Double) -> Double { min(1, pow(max(0, doLech) / chamMep, 0.45)) }

    /// Đưa góc về khoảng -180…180.
    static func gon(_ do_: Double) -> Double {
        let d = do_.truncatingRemainder(dividingBy: 360)
        return d > 180 ? d - 360 : (d < -180 ? d + 360 : d)
    }

    mutating func nhan(_ g: TrongLuc, luc: TimeInterval) {
        var k = ketQua
        let namTruoc = k.nam
        let z = abs(g.z)
        if !daCo { k.nam = z > 0.72 } else if z > 0.82 { k.nam = true } else if z < 0.64 { k.nam = false }
        let vuaDoiThe = !daCo || k.nam != namTruoc
        daCo = true

        if k.nam {
            let x = g.x - kenhX, y = g.y - kenhY
            let dai = hypot(x, y)
            k.goc = (k.goc / 360).rounded() * 360
            k.doLech = asin(min(1, dai)) * 180 / .pi
            let huong = atan2(y, x)
            let p = Self.quangBi(k.doLech)
            k.biX = p * cos(huong)
            k.biY = -p * sin(huong)
            // Đang ở ranh giới hai phía thì giữ phía cũ, chữ không nhảy qua nhảy lại.
            let doHuong = huong * 180 / .pi
            if vuaDoiThe || (k.doLech > Self.phang && abs(Self.gon(doHuong - Double(k.phia.rawValue) * 45)) > 30) {
                k.phia = Phia(rawValue: (Int((doHuong / 45).rounded()) + 8) % 8) ?? .phai
            }
        } else {
            let dung = atan2(-g.x, -g.y) * 180 / .pi
            let lech = Self.gon(dung - k.goc)
            if abs(lech) > (vuaDoiThe ? 45 : 55) { k.goc += (lech / 90).rounded() * 90 }
            let nghieng = -Self.gon(dung - k.goc)   // dương: bên phải thấp
            k.doLech = abs(nghieng)
            k.biX = (nghieng < 0 ? -1 : 1) * Self.quangBi(k.doLech)
            k.biY = 0
            // Quanh mức 0 thì giữ bên cũ, tay hơi run cạnh cam không nhảy qua nhảy lại.
            if vuaDoiThe || k.doLech > Self.phang { k.phia = nghieng < 0 ? .trai : .phai }
        }

        if vuaDoiThe { k.phang = false; phangTu = nil }
        if k.phang {
            if k.doLech > Self.thoi { k.phang = false; phangTu = nil }
        } else if k.doLech <= Self.phang {
            let tu = phangTu ?? luc
            phangTu = tu
            if luc - tu >= Self.giu { k.phang = true }
        } else {
            phangTu = nil
        }
        // Báo phẳng thì bi nằm đúng tâm: phần lệch còn lại nhỏ hơn sai số cảm biến.
        if k.phang { k.biX = 0; k.biY = 0 }
        ketQua = k
    }
}

extension KetQua {
    private var nhe: Bool { doLech < 2 }

    /// Chữ nằm ngay trên cạnh cần nâng.
    var chuTaiCanh: String {
        T((nhe ? "Nâng nhẹ " : "Nâng ") + (phia.laGoc ? "góc này" : "cạnh này"),
          (phia.laGoc ? "Lift this corner" : "Lift this edge") + (nhe ? " a\u{00A0}bit" : ""))
    }

    /// Câu đủ nghĩa khi không nhìn màn hình.
    var cauDoc: String {
        if phang { return cauPhang }
        return T((nhe ? "Nâng nhẹ " : "Nâng ") + phia.ten, "Lift the \(phia.ten)" + (nhe ? " a bit" : ""))
    }

    var cauPhang: String { nam ? T("Phẳng rồi", "It's level") : T("Thẳng rồi", "It's straight") }

    /// Con số to: đếm từng độ, dưới 1° đếm từng 0,1°. Chỉ khi báo phẳng mới là 0°, để số và màu không nói ngược nhau.
    var chuSo: String {
        if phang { return "0°" }
        if doLech >= 0.95 { return "\(Int(doLech.rounded()))°" }
        return String(format: "%.1f°", max(0.1, doLech)).replacingOccurrences(of: ".", with: T(",", "."))
    }
}
