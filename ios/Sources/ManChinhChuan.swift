import SwiftUI

/// Lần đầu cân mặt bàn: mời chỉnh, vì cụm camera làm máy nằm kênh sẵn.
struct LoiMoiChinh: View {
    let chinh: () -> Void
    let deSau: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "iphone").font(.system(size: 84, weight: .light)).foregroundColor(Mau.cam)
            Text(T("Chỉnh một lần cho chuẩn", "Calibrate once")).font(.system(size: 30, weight: .bold, design: .rounded))
            Text(T("Cụm camera sau lưng làm máy nằm hơi kênh. Đặt máy lên bàn rồi bấm Bắt đầu.",
                   "The camera bump tilts the phone a little. Lay it on a table, then tap Start."))
                .font(.title3).foregroundColor(Mau.chuNhat)
            Spacer()
            NutChinh(chu: T("Bắt đầu", "Start"), bam: chinh)
            Button(T("Để sau", "Later"), action: deSau).font(.body.weight(.semibold)).frame(minWidth: 120, minHeight: 44)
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
            if h.buoc == .hong { NutChinh(chu: T("Làm lại", "Try again"), bam: lamLai) }
            if h.buoc != .xong { Button(T("Thôi", "Cancel"), action: thoi).font(.body.weight(.semibold)).frame(minWidth: 120, minHeight: 44) }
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
        case .lanMot: return T("Đặt máy nằm yên trên bàn", "Leave the phone still on the table")
        case .xoay: return h.daXoay >= 170 ? T("Để yên một chút", "Hold still")
            : T("Xoay máy nửa vòng, giữ đúng chỗ cũ", "Turn the phone half a turn, same spot")
        case .xong: return T("Chỉnh xong", "Calibrated")
        case .hong: return T("Chưa được, máy bị xê dịch", "Not yet, the phone moved")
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
