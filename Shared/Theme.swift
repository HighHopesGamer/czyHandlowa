import SwiftUI

nonisolated enum Theme {
    // Gustowna, głęboka czerwień – zakaz handlu.
    static let redTop = Color(red: 0.66, green: 0.12, blue: 0.16)
    static let redBottom = Color(red: 0.43, green: 0.06, blue: 0.10)
    static let redForeground = Color.white

    // Pastelowa zieleń – niedziela handlowa.
    static let greenTop = Color(red: 0.77, green: 0.92, blue: 0.80)
    static let greenBottom = Color(red: 0.62, green: 0.84, blue: 0.69)
    static let greenForeground = Color(red: 0.09, green: 0.29, blue: 0.17)

    static func background(isTrading: Bool) -> LinearGradient {
        LinearGradient(colors: isTrading ? [greenTop, greenBottom] : [redTop, redBottom],
                       startPoint: .top, endPoint: .bottom)
    }

    static func foreground(isTrading: Bool) -> Color {
        isTrading ? greenForeground : redForeground
    }

    static func symbol(isTrading: Bool) -> String {
        isTrading ? "cart.fill" : "cart.badge.minus"
    }
}
