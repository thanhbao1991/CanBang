import SwiftUI

struct ManChinh: View {
    @EnvironmentObject private var camBien: CamBien
    @AppStorage(Ngon.khoa) private var ngon = ""
    @State private var chonTieng = false

    var body: some View {
        ZStack {
            (camBien.ketQua.phang && camBien.hieuChuan == nil ? Mau.xanh : Mau.nen).ignoresSafeArea()
            if camBien.khongCoCamBien {
                Text(Ngon.chu.khongCamBien).font(.title3).foregroundColor(Mau.chu).padding(32)
            } else if let h = camBien.hieuChuan {
                ManChinhChuan(h: h, lamLai: camBien.chinhChuan, thoi: camBien.thoiChinh)
            } else if camBien.ketQua.nam && !camBien.daChinh {
                LoiMoiChinh(chinh: camBien.chinhChuan, deSau: camBien.deSau, doiTieng: { chonTieng = true })
            } else {
                ManCan(k: camBien.ketQua, chinh: camBien.chinhChuan, doiTieng: { chonTieng = true })
            }
        }
        .id(ngon)   // đổi tiếng thì vẽ lại hết
        .animation(.easeOut(duration: 0.25), value: camBien.ketQua.phang)
        .sheet(isPresented: $chonTieng) { BangNgon(ngon: $ngon) }
    }
}

/// Màn cân: cạnh nào của điện thoại sáng lên thì nâng đúng cạnh đó; phẳng thì cả màn xanh.
private struct ManCan: View {
    let k: KetQua
    let chinh: () -> Void
    let doiTieng: () -> Void

    var body: some View {
        GeometryReader { g in
            let le = g.safeAreaInsets
            let w = g.size.width + le.leading + le.trailing
            let h = g.size.height + le.top + le.bottom
            // Máy dựng ngang thì chữ xoay theo: đổi chỗ rộng/cao rồi quay cả khối, lề an toàn quay theo.
            let nac = ((Int((k.goc / 90).rounded()) % 4) + 4) % 4
            let ngang = nac % 2 != 0
            let bonLe = [le.top, le.trailing, le.bottom, le.leading]
            let leQuay = (0..<4).map { bonLe[($0 + nac) % 4] }
            noiDung(rong: ngang ? h : w, cao: ngang ? w : h, le: leQuay)
                .frame(width: ngang ? h : w, height: ngang ? w : h)
                .rotationEffect(.degrees(k.goc))
                .position(x: w / 2 - le.leading, y: h / 2 - le.top)
                .animation(.easeInOut(duration: 0.3), value: k.goc)
        }
        .foregroundColor(k.phang ? Color.white : Mau.chu)
        .statusBarHidden(true)
    }

    /// `le`: lề an toàn trên, phải, dưới, trái theo chiều chữ.
    private func noiDung(rong: CGFloat, cao: CGFloat, le: [CGFloat]) -> some View {
        let leNgang = max(le[1], le[3])
        let khung = rong - 2 * (leNgang + CanhNang.day + 8)
        return ZStack {
            if !k.phang {
                CanhNang(k: k, rong: rong, cao: cao, le: le)
                    .id(k.phia)
                    .transition(.opacity)
            }
            // Phần trên và dưới cao bằng nhau nên bi luôn ở đúng giữa màn hình.
            VStack(spacing: 8) {
                Text(k.chuSo)
                    .font(.system(size: 76, weight: .bold, design: .rounded).monospacedDigit())
                    .padding(.leading, 28)   // bù dấu ° để chữ số nằm giữa
                    .frame(height: 140, alignment: .bottom)
                if k.nam { Dia(k: k, co: min(khung, 230)) } else { Mang(k: k, rong: min(khung, 420)) }
                VStack(spacing: 0) {
                    Group {
                        if k.phang {
                            Text(k.cauPhang).font(.system(size: 34, weight: .bold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.6)
                        } else {
                            Text(k.nam ? Ngon.chu.goiDung : Ngon.chu.goiNam)
                                .font(.subheadline)
                                .foregroundColor(Mau.chuNhat)
                                .padding(.top, k.nam ? 0 : 60)   // máy dựng: né xuống dưới mảng cam hai bên
                        }
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 44)
                    .frame(height: k.nam ? 48 : 96, alignment: k.nam ? .center : .top)
                    HStack(spacing: 4) {
                        if k.nam {
                            Button(Ngon.chu.chinh, action: chinh)
                                .font(.subheadline.weight(.semibold))
                                .frame(minWidth: 100, minHeight: 44)
                        }
                        NutNgon(mo: doiTieng)
                    }
                }
                .frame(height: 140, alignment: .top)
            }
        }
        .animation(.easeOut(duration: 0.2), value: k.phia)
    }
}

/// Cạnh (hoặc góc) của điện thoại cần nâng: sáng cam ngay sát mép, lệch càng nhiều vệt càng dày.
struct CanhNang: View {
    static let day: CGFloat = 76

    let k: KetQua
    let rong: CGFloat
    let cao: CGFloat
    let le: [CGFloat]
    @State private var nhip = false

    var body: some View {
        // Hướng ra mép: x -1 trái, 1 phải; y -1 trên, 1 dưới.
        let goc = Double(k.phia.rawValue) * .pi / 4
        let dx = CGFloat(cos(goc).rounded()), dy = CGFloat(-sin(goc).rounded())
        let vet = 10 + 24 * CGFloat(BoTinh.quangBi(k.doLech))
        ZStack {
            if dx != 0 {
                Rectangle().fill(Mau.cam)
                    .frame(width: vet, height: dy == 0 ? cao : cao * 0.45)
                    .position(x: dx > 0 ? rong - vet / 2 : vet / 2, y: dy == 0 ? cao / 2 : (dy > 0 ? cao * 0.775 : cao * 0.225))
            }
            if dy != 0 {
                Rectangle().fill(Mau.cam)
                    .frame(width: dx == 0 ? rong : rong * 0.6, height: vet)
                    .position(x: dx == 0 ? rong / 2 : (dx > 0 ? rong * 0.7 : rong * 0.3), y: dy > 0 ? cao - vet / 2 : vet / 2)
            }
            mang(dx: dx, dy: dy)
        }
        .frame(width: rong, height: cao)
        .onAppear { withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) { nhip = true } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(k.cauDoc)
        .accessibilityIdentifier("loi")
    }

    /// Mảng cam có chữ, mọc từ mép vào; khẽ phồng lên để mắt nhìn thấy ngay.
    private func mang(dx: CGFloat, dy: CGFloat) -> some View {
        let leX = dx > 0 ? le[1] : le[3], leY = dy > 0 ? le[2] : le[0]
        let w: CGFloat, h: CGFloat
        if k.phia.laGoc { w = leX + 156; h = leY + 118 }
        else if dy == 0 { w = leX + Self.day; h = k.nam ? 210 : 190 }
        else { w = min(rong - 60, 300); h = leY + Self.day }
        let x = dx > 0 ? rong - w / 2 : (dx < 0 ? w / 2 : rong / 2)
        let y = dy > 0 ? cao - h / 2 : (dy < 0 ? h / 2 : cao / 2)
        return RoundedRectangle(cornerRadius: 30).fill(Mau.cam)
            // Kéo dài ra ngoài mép để phía ngoài không thấy góc bo.
            .padding(.leading, dx < 0 ? -40 : 0).padding(.trailing, dx > 0 ? -40 : 0)
            .padding(.top, dy < 0 ? -40 : 0).padding(.bottom, dy > 0 ? -40 : 0)
            .scaleEffect(nhip ? 1.06 : 1, anchor: UnitPoint(x: (dx + 1) / 2, y: (dy + 1) / 2))
            .overlay(
                chu(doc: dy == 0)
                    .padding(.leading, dx < 0 ? leX : 0).padding(.trailing, dx > 0 ? leX : 0)
                    .padding(.top, dy < 0 ? leY : 0).padding(.bottom, dy > 0 ? leY : 0)
            )
            .frame(width: w, height: h)
            .position(x: x, y: y)
    }

    private func chu(doc: Bool) -> some View {
        let c = k.chuTaiCanh(dung: doc)
        return VStack(spacing: 6) {
            // Máy nằm thì mũi tên lên dễ hiểu nhầm là "đẩy ra xa" → chỉ vẽ khi máy dựng.
            if !k.nam { Image(systemName: "arrow.up").font(.system(size: 34, weight: .heavy)) }
            Text(c)
                .font(.system(size: doc ? Self.coChu(c) : 22, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
        }
        .foregroundColor(.white)
        .padding(doc ? 4 : 6)
    }

    /// Cỡ chữ để từ dài nhất vẫn nằm gọn một dòng trong mảng đứng (SwiftUI thà ngắt giữa từ chứ không tự thu nhỏ).
    static func coChu(_ c: String) -> CGFloat {
        let goc = UIFont.systemFont(ofSize: 22, weight: .bold)
        let f = goc.fontDescriptor.withDesign(.rounded).map { UIFont(descriptor: $0, size: 22) } ?? goc
        let dai = c.components(separatedBy: "\n").map { ($0 as NSString).size(withAttributes: [.font: f]).width }.max() ?? 0
        return min(22, (22 * (day - 10) / max(1, dai)).rounded(.down))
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
        let vong = bi + 2 * duong * BoTinh.quangBi(BoTinh.phang) + 5
        ZStack {
            Circle().fill(k.phang ? Color.white.opacity(0.18) : .white)
            Circle().stroke(k.phang ? Color.white : Mau.chu.opacity(0.35), lineWidth: 3).frame(width: vong, height: vong)
            Bi(k: k, co: bi).offset(x: k.biX * duong, y: k.biY * duong)
        }
        .frame(width: co, height: co)
        .accessibilityHidden(true)
    }
}

/// Máy dựng: bi trong máng ngang, nằm gọn giữa hai vạch = thẳng.
private struct Mang: View {
    let k: KetQua
    let rong: CGFloat

    var body: some View {
        let cao: CGFloat = 72, bi: CGFloat = 54
        let duong = (rong - bi) / 2 - 10
        let vong = bi + 2 * duong * BoTinh.quangBi(BoTinh.phang) + 2
        ZStack {
            Capsule().fill(k.phang ? Color.white.opacity(0.18) : .white)
            HStack(spacing: vong) { vach; vach }
            Bi(k: k, co: bi).offset(x: k.biX * duong)
        }
        .frame(width: rong, height: cao)
        .accessibilityHidden(true)
    }

    private var vach: some View {
        Rectangle().fill(k.phang ? Color.white : Mau.chu.opacity(0.35)).frame(width: 3)
    }
}
