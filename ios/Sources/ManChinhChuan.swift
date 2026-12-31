import SwiftUI

/// Lần đầu cân mặt bàn: mời chỉnh, vì cụm camera làm máy nằm kênh sẵn.
struct LoiMoiChinh: View {
    let chinh: () -> Void
    let deSau: () -> Void
    let doiTieng: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            NutNgon(mo: doiTieng).frame(maxWidth: .infinity, alignment: .trailing)
            Spacer()
            Image(systemName: "iphone").font(.system(size: 84, weight: .light)).foregroundColor(Mau.cam)
            Text(Ngon.chu.chinhMotLan).font(.system(size: 30, weight: .bold, design: .rounded))
            Text(Ngon.chu.viSao)
                .font(.title3).foregroundColor(Mau.chuNhat)
            Spacer()
            NutChinh(chu: Ngon.chu.batDau, bam: chinh)
            Button(Ngon.chu.deSau, action: deSau).font(.body.weight(.semibold)).frame(minWidth: 120, minHeight: 44)
        }
        .multilineTextAlignment(.center)
        .foregroundColor(Mau.chu)
        .padding(.horizontal, 28)
        .padding(.bottom, 8)
    }
}

struct ManChinhChuan: View {
    let h: HieuChuan
    let lamLai: () -> Void
    let thoi: () -> Void

    var body: some View {
        VStack(spacing: 22) {
            Spacer()
            hinh.frame(width: 190, height: 190)
            Text(chu).font(.system(size: 30, weight: .bold, design: .rounded)).fixedSize(horizontal: false, vertical: true)
            Spacer()
            if h.buoc == .hong { NutChinh(chu: Ngon.chu.lamLai, bam: lamLai) }
            if h.buoc != .xong { Button(Ngon.chu.thoi, action: thoi).font(.body.weight(.semibold)).frame(minWidth: 120, minHeight: 44) }
        }
        .multilineTextAlignment(.center)
        .foregroundColor(Mau.chu)
        .padding(.horizontal, 28)
        .padding(.bottom, 8)
        // Lúc này máy đang nằm ngược so với người đọc → quay chữ lại.
        .rotationEffect(.degrees(h.buoc == .xong || h.buoc == .hong ? 180 : 0))
    }

    private var chu: String {
        switch h.buoc {
        case .lanMot: return Ngon.chu.datYen
        case .xoay: return h.daXoay >= 170 ? Ngon.chu.giuYen : Ngon.chu.xoay
        case .xong: return Ngon.chu.xong
        case .hong: return Ngon.chu.hong
        }
    }

    @ViewBuilder private var hinh: some View {
        switch h.buoc {
        case .lanMot: ProgressView().scaleEffect(2.4)
        case .xoay:
            ZStack {
                Circle().stroke(Color.white, lineWidth: 16)
                Circle().trim(from: 0, to: min(1, h.daXoay / 180))
                    .stroke(Mau.cam, style: StrokeStyle(lineWidth: 16, lineCap: .round)).rotationEffect(.degrees(-90))
                Image(systemName: "arrow.clockwise").font(.system(size: 72, weight: .bold)).foregroundColor(Mau.cam)
            }
        case .xong: Image(systemName: "checkmark.circle.fill").font(.system(size: 120)).foregroundColor(Mau.xanh)
        case .hong: Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 100)).foregroundColor(Mau.vang)
        }
    }
}

private struct NutChinh: View {
    let chu: String
    let bam: () -> Void

    var body: some View {
        Button(action: bam) {
            Text(chu).font(.title3.weight(.bold)).foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(Mau.cam, in: RoundedRectangle(cornerRadius: 16))
        }
    }
}
