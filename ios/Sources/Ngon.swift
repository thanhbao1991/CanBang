import Foundation

/// Tiếng Việt khi máy dùng tiếng Việt, còn lại tiếng Anh. Muốn đổi riêng app: Cài đặt iPhone › Easy Level › Ngôn ngữ.
enum Ngon {
    /// Bài test ép một tiếng cố định.
    static var ep: Bool?
    private static let theoMay = (Bundle.main.preferredLocalizations.first ?? "en").hasPrefix("vi")
    static var laViet: Bool { ep ?? theoMay }
}

/// Viết cả hai câu ngay chỗ dùng để trình dịch bắt được chỗ thiếu.
func T(_ vi: @autoclosure () -> String, _ en: @autoclosure () -> String) -> String { Ngon.laViet ? vi() : en() }
