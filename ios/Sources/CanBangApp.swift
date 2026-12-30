import SwiftUI

@main
struct CanBangApp: App {
    @StateObject private var camBien = CamBien()
    @Environment(\.scenePhase) private var pha

    var body: some Scene {
        WindowGroup {
            ManChinh()
                .environmentObject(camBien)
                .preferredColorScheme(.light)
                .onAppear { camBien.batDau() }
        }
        .onChange(of: pha) { p in
            // Đang kê đồ không đụng vào màn hình → đừng để máy tự tắt.
            UIApplication.shared.isIdleTimerDisabled = p == .active
            if p == .active { camBien.batDau() } else if p == .background { camBien.dung() }
        }
    }
}

enum Mau {
    static let nen = Color("Nen")
    static let chu = Color(red: 0.09, green: 0.12, blue: 0.16)
    static let chuNhat = Color(red: 0.34, green: 0.39, blue: 0.45)
    static let xanh = Color(red: 0.05, green: 0.52, blue: 0.26)
    static let cam = Color(red: 0.93, green: 0.32, blue: 0.09)
    static let vang = Color(red: 0.96, green: 0.62, blue: 0.04)
}
