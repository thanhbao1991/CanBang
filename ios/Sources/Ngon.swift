import SwiftUI

/// Tiếng đang hiện: người dùng chọn trong app thì theo lựa chọn đó, chưa chọn thì theo iPhone, iPhone dùng tiếng app không có thì tiếng Anh.
enum Ngon {
    static let khoa = "ngon"
    /// Bài test ép một tiếng cố định.
    static var ep: Chu?
    private static let theoMay = Bundle.main.preferredLocalizations.compactMap { Chu.tim($0) }.first ?? Chu.en
    static var chu: Chu { ep ?? Chu.tim(UserDefaults.standard.string(forKey: khoa) ?? "") ?? theoMay }
}

/// Nút mở danh sách tiếng. Tự nó giữ bảng chọn nên người dùng nhấc máy lên đọc (màn cân đổi tư thế) bảng vẫn không đóng.
struct NutNgon: View {
    let mo: () -> Void

    var body: some View {
        Button(action: mo) {
            HStack(spacing: 5) {
                Image(systemName: "globe")
                Text(Ngon.chu.nut)
            }
            .font(.subheadline.weight(.semibold))
            .frame(minWidth: 72, minHeight: 44)
        }
        .accessibilityLabel(Ngon.chu.ngonNgu)
        .accessibilityIdentifier("nutNgon")
    }
}

struct BangNgon: View {
    @Binding var ngon: String
    @Environment(\.dismiss) private var dong

    var body: some View {
        NavigationStack {
            List {
                Section { hang("", Ngon.chu.theoMay) }
                Section { ForEach(Chu.ds, id: \.ma) { hang($0.ma, $0.ten) } }
            }
            .navigationTitle(Ngon.chu.ngonNgu)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dong() } label: { Image(systemName: "xmark") }.accessibilityLabel(Ngon.chu.thoi)
                }
            }
        }
        .tint(Mau.cam)
    }

    private func hang(_ ma: String, _ ten: String) -> some View {
        Button {
            ngon = ma
            dong()
        } label: {
            HStack {
                Text(ten).foregroundColor(Mau.chu)
                Spacer()
                if ngon == ma { Image(systemName: "checkmark").font(.body.weight(.semibold)) }
            }
        }
        .accessibilityIdentifier("tieng-" + ma)
        .accessibilityAddTraits(ngon == ma ? .isSelected : [])
    }
}
