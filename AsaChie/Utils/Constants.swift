import SwiftUI

enum AppDesign {
    static let cream = "#FFF8E7"
    static let warmBrown = "#8B6914"
    static let darkBrown = "#4A3500"
    static let tatami = "#C8B560"
    static let softGreen = "#7BA05B"
    static let softRed = "#C75050"
    static let cardBg = "#FFFDF5"
    static let borderColor = "#E8DCC0"
    static let textPrimary = "#3A2A10"
    static let textSecondary = "#8A7A5A"
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
