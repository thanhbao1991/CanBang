import Foundation

/// Lưng iPhone có cụm camera nên đặt nằm bị kênh sẵn. Đo hai lần cùng một chỗ, lần sau xoay nửa vòng:
/// độ dốc của bàn đổi dấu, độ kênh của máy thì không → trung bình hai lần chính là độ kênh. Không cần bàn phẳng.
struct HieuChuan: Equatable {
    enum Buoc: Equatable { case lanMot, xoay, xong, hong }

    static let yenTrong = 1.2, rung = 0.004, kenhToiDa = 0.07   // giây; ~0,25°; ~4°

    private(set) var buoc = Buoc.lanMot
    private(set) var kenhX = 0.0
    private(set) var kenhY = 0.0
    /// Đã xoay được mấy độ (0…180), để vẽ vòng tiến độ.
    private(set) var daXoay = 0.0

    private var moc: TrongLuc?
    private var mocLuc = 0.0
    private var tongX = 0.0, tongY = 0.0, dem = 0.0
    private var x1 = 0.0, y1 = 0.0, huong1 = 0.0

    /// `huong`: máy đang quay về đâu trên mặt bàn, tính bằng độ.
    mutating func nhan(_ g: TrongLuc, huong: Double, luc: TimeInterval) {
        guard buoc == .lanMot || buoc == .xoay else { return }
        if buoc == .xoay { daXoay = abs(BoTinh.gon(huong - huong1)) }
        guard g.z < -0.98, buoc == .lanMot || daXoay >= 170 else { moc = nil; return }

        if let m = moc, abs(m.x - g.x) < Self.rung, abs(m.y - g.y) < Self.rung {
            tongX += g.x; tongY += g.y; dem += 1
        } else {
            moc = g; mocLuc = luc
            tongX = g.x; tongY = g.y; dem = 1
        }
        guard luc - mocLuc >= Self.yenTrong else { return }

        let x = tongX / dem, y = tongY / dem
        moc = nil
        if buoc == .lanMot {
            x1 = x; y1 = y; huong1 = huong
            buoc = .xoay
        } else {
            kenhX = (x1 + x) / 2; kenhY = (y1 + y) / 2
            buoc = hypot(kenhX, kenhY) <= Self.kenhToiDa ? .xong : .hong
        }
    }
}
