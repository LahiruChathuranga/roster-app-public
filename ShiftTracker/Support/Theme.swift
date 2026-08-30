import SwiftUI

/// Central design language for the app: soft, warm and feminine —
/// blush pink, lavender and cream, with a friendly rounded type system.
enum Theme {
    static let blush = Color(hex: "FF8FAB")
    static let blushDeep = Color(hex: "FF5D8F")
    static let coral = Color(hex: "FFA69E")
    static let lavender = Color(hex: "B48DE0")
    static let lavenderDeep = Color(hex: "9B6DD6")
    static let periwinkle = Color(hex: "8E9AFF")
    static let turquoise = Color(hex: "4FC1B4")
    static let mauve = Color(hex: "C9A0B3")
    static let gold = Color(hex: "F6C453")

    static let cream = Color(hex: "FFF8F3")
    static let card = Color.white
    static let textPrimary = Color(hex: "3E2C41")
    static let textSecondary = Color(hex: "8A7A90")

    static let backgroundGradient = LinearGradient(
        colors: [Color(hex: "FFE9EF"), Color(hex: "FFF6EC")],
        startPoint: .top, endPoint: .bottom
    )

    static let heroGradient = LinearGradient(
        colors: [blush, lavenderDeep],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let hoursGradient = LinearGradient(
        colors: [periwinkle, lavenderDeep],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let cornerRadius: CGFloat = 22
    static let smallCornerRadius: CGFloat = 14

    /// Hex colors auto-assigned to new shifts, in rotation order.
    static let shiftPalette: [String] = [
        "FFA69E", "B48DE0", "FF5D8F", "8E9AFF", "4FC1B4", "C9A0B3", "F6C453",
        "7FB8E0", "8FD9A8", "D88FD1"
    ]
}

extension Font {
    static func rounded(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

extension Color {
    init(hex: String) {
        var value: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&value)
        let r = Double((value >> 16) & 0xFF) / 255
        let g = Double((value >> 8) & 0xFF) / 255
        let b = Double(value & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
