import SwiftUI

struct ManChinh: View {
    @EnvironmentObject private var camBien: CamBien

    var body: some View {
        ZStack {
            (camBien.ketQua.phang && camBien.hieuChuan == nil ? Mau.xanh : Mau.nen).ignoresSafeArea()
            if camBien.khongCoCamBien {
                Text("Máy này không có cảm biến nghiêng").font(.title3).foregroundColor(Mau.chu).padding(32)
            } else if let h = camBien.hieuChuan {
                ManChinhChuan(h: h, lamLai: camBien.chinhChuan, thoi: camBien.thoiChinh)
            } else if camBien.ketQua.nam && !camBien.daChinh {
                LoiMoiChinh(chinh: camBien.chinhChuan, deSau: camBien.deSau)
            } else {
                ManCan(k: camBien.ketQua, chinh: camBien.chinhChuan)
            }
        }
        .animation(.easeOut(duration: 0.25), value: camBien.ketQua.phang)
    }
}

/// Màn cân: một câu nói phía nào thấp, viên bi lăn về phía đó, phẳng thì cả màn xanh.
private struct ManCan: View {
    let k: KetQua
    let chinh: () -> Void

    var body: some View {
        GeometryReader { g in
            // Máy dựng ngang thì chữ xoay theo: đổi chỗ rộng/cao rồi quay cả khối.
            let ngang = Int((k.goc / 90).rounded()) % 2 != 0
            let rong = ngang ? g.size.height : g.size.width
            let cao = ngang ? g.size.width : g.size.height
            noiDung(rong: rong, cao: cao)
                .frame(width: rong, height: cao)
                .rotationEffect(.degrees(k.goc))
                .position(x: g.size.width / 2, y: g.size.height / 2)
                .animation(.easeInOut(duration: 0.3), value: k.goc)
        }
        .foregroundColor(k.phang ? Color.white : Mau.chu)
    }

    private func noiDung(rong: CGFloat, cao: CGFloat) -> some View {
        VStack(spacing: 0) {
            LoiNoi(k: k).frame(height: min(190, cao * 0.42), alignment: .bottom)
            Spacer(minLength: 12)
            if k.nam {
                Dia(k: k, co: min(rong - 56, cao * 0.48))
            } else {
                Mang(k: k, rong: min(rong - 56, 520))
            }
            Spacer(minLength: 12)
            VStack(spacing: 4) {
                Text(k.nam ? "Dựng máy lên để cân kệ, tranh" : "Đặt máy nằm để cân mặt bàn")
                    .font(.subheadline)
                    .foregroundColor(k.phang ? Color.white : Mau.chuNhat)
                if k.nam {
                    Button("Chỉnh chuẩn", action: chinh)
                        .font(.subheadline.weight(.semibold))
                        .frame(minWidth: 120, minHeight: 44)
                }
            }
            .padding(.bottom, 8)
        }
    }
}

private struct LoiNoi: View {
    let k: KetQua

    var body: some View {
        VStack(spacing: 6) {
            if k.phang { Image(systemName: "checkmark.circle.fill").font(.system(size: 52, weight: .bold)) }
            Text(k.cauChinh)
                .font(.system(size: k.phang ? 44 : 34, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            if !k.phang {
                Text(k.viecCanLam).font(.system(size: 26, weight: .semibold, design: .rounded))
                    .foregroundColor(Mau.cam)
                Text(k.chuDoLech).font(.body.monospacedDigit()).foregroundColor(Mau.chuNhat)
            }
        }
        .padding(.horizontal, 24)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("loi")
    }
}

private struct Bi: View {
    let k: KetQua
    let co: CGFloat

    var body: some View {
        Circle()
            .fill(k.phang ? Color.white : (k.doLech < 2 ? Mau.vang : Mau.cam))
            .overlay(Circle().fill(.white.opacity(0.45)).frame(width: co * 0.26).offset(x: -co * 0.18, y: -co * 0.2))
            .frame(width: co, height: co)
            .shadow(color: .black.opacity(0.22), radius: 6, y: 4)
    }
}

/// Máy nằm: bi trong đĩa tròn. Bi nằm gọn trong vòng giữa = phẳng.
private struct Dia: View {
    let k: KetQua
    let co: CGFloat

    var body: some View {
        let bi = co * 0.22
        let duong = (co - bi) / 2 - 6
        let vong = bi + 2 * duong * BoTinh.quangBi(BoTinh.phang) + 8
        ZStack {
            Circle().fill(k.phang ? Color.white.opacity(0.18) : .white)
            if !k.phang {
                // Mép đĩa tô đậm ở phía thấp: chỗ cần kê.
                Circle().trim(from: 0, to: 0.16)
                    .stroke(Mau.cam, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(atan2(k.biY, k.biX) * 180 / .pi - 0.08 * 360))
                    .padding(5)
            }
            Circle().stroke(k.phang ? Color.white : Mau.chu.opacity(0.35), lineWidth: 3).frame(width: vong, height: vong)
            Bi(k: k, co: bi).offset(x: k.biX * duong, y: k.biY * duong)
        }
        .frame(width: co, height: co)
        .accessibilityHidden(true)
    }
}

/// Máy dựng: bi trong máng ngang. Mũi tên chỉ đầu cần nâng.
private struct Mang: View {
    let k: KetQua
    let rong: CGFloat

    var body: some View {
        let cao: CGFloat = 84, bi: CGFloat = 64
        let duong = (rong - bi) / 2 - 10
        let vong = bi + 2 * duong * BoTinh.quangBi(BoTinh.phang) + 8
        VStack(spacing: 14) {
            ZStack {
                Capsule().fill(k.phang ? Color.white.opacity(0.18) : .white)
                HStack(spacing: vong) { vach; vach }
                Bi(k: k, co: bi).offset(x: k.biX * duong)
            }
            .frame(width: rong, height: cao)
            HStack {
                muiTen(.trai)
                Spacer()
                muiTen(.phai)
            }
            .frame(width: rong - 32)
        }
        .accessibilityHidden(true)
    }

    private var vach: some View {
        Rectangle().fill(k.phang ? Color.white : Mau.chu.opacity(0.35)).frame(width: 3)
    }

    private func muiTen(_ p: Phia) -> some View {
        Image(systemName: "arrow.up")
            .font(.system(size: 40, weight: .heavy))
            .foregroundColor(Mau.cam)
            .opacity(!k.phang && k.phia == p ? 1 : 0)
    }
}
