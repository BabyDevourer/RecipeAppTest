import SwiftUI

enum Theme {
    static let primary = Color(hex: "9A3412") // Terracotta
    static let secondary = Color(hex: "C2410C")
    static let accent = Color(hex: "059669") // Fresh Green
    static let background = Color(hex: "FFFBEB") // Warm Cream
    static let foreground = Color(hex: "0F172A")
    static let muted = Color(hex: "F8F2F0")
    static let border = Color(hex: "F2E6E2")
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// Typography helpers
extension Font {
    static func playfair(size: CGFloat) -> Font {
        // Fallback to serif if font not installed
        .system(size: size, weight: .bold, design: .serif)
    }
    
    static func karla(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
}
