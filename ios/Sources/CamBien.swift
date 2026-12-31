import CoreMotion
import SwiftUI
import UIKit

@MainActor
final class CamBien: ObservableObject {
    @Published private(set) var ketQua = KetQua()
    @Published private(set) var hieuChuan: HieuChuan?
    @Published private(set) var khongCoCamBien = false
    @Published private(set) var daChinh = UserDefaults.standard.bool(forKey: "daChinh")

    private let may = CMMotionManager()
    private let rung = UINotificationFeedbackGenerator()
    private var bo = BoTinh()
    private var loc: TrongLuc?
    private var lucTruoc = 0.0

    init() {
        bo.kenhX = UserDefaults.standard.double(forKey: "kenhX")
        bo.kenhY = UserDefaults.standard.double(forKey: "kenhY")
    }

    func batDau() {
        #if targetEnvironment(simulator)
        if giaLap() { return }
        #endif
        guard may.isDeviceMotionAvailable else { khongCoCamBien = true; return }
        guard !may.isDeviceMotionActive else { return }
        may.deviceMotionUpdateInterval = 1 / 60
        may.startDeviceMotionUpdates(using: .xArbitraryZVertical, to: .main) { [weak self] d, _ in
            guard let d else { return }
            let g = TrongLuc(x: d.gravity.x, y: d.gravity.y, z: d.gravity.z)
            let huong = d.attitude.yaw * 180 / .pi, luc = d.timestamp
            MainActor.assumeIsolated { self?.nhan(g, huong: huong, luc: luc) }
        }
    }

    func dung() {
        may.stopDeviceMotionUpdates()
        loc = nil
        hieuChuan = nil
    }

    func chinhChuan() { hieuChuan = HieuChuan() }
    func thoiChinh() { hieuChuan = nil }

    func deSau() {
        daChinh = true
        UserDefaults.standard.set(true, forKey: "daChinh")
    }

    private func nhan(_ g: TrongLuc, huong: Double, luc: TimeInterval) {
        if var h = hieuChuan {
            let truoc = h.buoc
            h.nhan(g, huong: huong, luc: luc)
            if h != hieuChuan { hieuChuan = h }
            if h.buoc != truoc { xongBuoc(h) }
            return
        }
        // Làm mượt 0,12 giây cho bi trôi êm mà không trễ; gần phẳng thì 0,35 giây để lọc rung, đo được tới 0,1°.
        let a = loc == nil ? 1 : 1 - exp(-max(0, luc - lucTruoc) / (bo.ketQua.doLech < 1 ? 0.35 : 0.12))
        let c = loc ?? g
        let m = TrongLuc(x: c.x + (g.x - c.x) * a, y: c.y + (g.y - c.y) * a, z: c.z + (g.z - c.z) * a)
        loc = m; lucTruoc = luc
        let truoc = ketQua.phang
        bo.nhan(m, luc: luc)
        ketQua = bo.ketQua
        if ketQua.phang && !truoc { rung.notificationOccurred(.success) }
    }

    private func xongBuoc(_ h: HieuChuan) {
        rung.notificationOccurred(h.buoc == .hong ? .error : .success)
        guard h.buoc == .xong else { return }
        bo.kenhX = h.kenhX; bo.kenhY = h.kenhY
        UserDefaults.standard.set(h.kenhX, forKey: "kenhX")
        UserDefaults.standard.set(h.kenhY, forKey: "kenhY")
        deSau()
        loc = nil
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            if self?.hieuChuan?.buoc == .xong { self?.hieuChuan = nil }
        }
    }

    #if targetEnvironment(simulator)
    /// Máy ảo không có cảm biến: bài thử đưa hướng trọng lực vào bằng `-gia "g,x,y,z"`
    /// (chữ g đứng đầu vì tham số bắt đầu bằng dấu trừ bị iOS hiểu là tên tham số khác).
    private func giaLap() -> Bool {
        let so = (UserDefaults.standard.string(forKey: "gia") ?? "").split(separator: ",").compactMap { Double($0) }
        guard so.count == 3 else { return false }
        for i in 0..<60 { nhan(TrongLuc(x: so[0], y: so[1], z: so[2]), huong: 0, luc: Double(i) / 60) }
        return true
    }
    #endif
}
