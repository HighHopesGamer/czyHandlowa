import SwiftUI

nonisolated enum Theme {
    // MARK: Tryb jasny

    // Gustowna, głęboka czerwień – zakaz handlu.
    static let redTop = Color(red: 0.66, green: 0.12, blue: 0.16)
    static let redBottom = Color(red: 0.43, green: 0.06, blue: 0.10)
    static let redForeground = Color.white

    // Pastelowa zieleń – niedziela handlowa.
    static let greenTop = Color(red: 0.77, green: 0.92, blue: 0.80)
    static let greenBottom = Color(red: 0.62, green: 0.84, blue: 0.69)
    static let greenForeground = Color(red: 0.09, green: 0.29, blue: 0.17)

    // MARK: Tryb ciemny

    // Przygaszona, winna czerwień z pastelowo-różowym tekstem.
    static let darkRedTop = Color(red: 0.33, green: 0.12, blue: 0.14)
    static let darkRedBottom = Color(red: 0.20, green: 0.07, blue: 0.09)
    static let darkRedForeground = Color(red: 0.98, green: 0.83, blue: 0.83)

    // Głęboka, butelkowa zieleń z pastelowo-miętowym tekstem.
    static let darkGreenTop = Color(red: 0.16, green: 0.28, blue: 0.21)
    static let darkGreenBottom = Color(red: 0.09, green: 0.18, blue: 0.13)
    static let darkGreenForeground = Color(red: 0.76, green: 0.92, blue: 0.80)

    // MARK: API

    static func background(isTrading: Bool, dark: Bool) -> LinearGradient {
        let colors: [Color]
        switch (isTrading, dark) {
        case (true, false):  colors = [greenTop, greenBottom]
        case (true, true):   colors = [darkGreenTop, darkGreenBottom]
        case (false, false): colors = [redTop, redBottom]
        case (false, true):  colors = [darkRedTop, darkRedBottom]
        }
        return LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
    }

    static func foreground(isTrading: Bool, dark: Bool) -> Color {
        switch (isTrading, dark) {
        case (true, false):  return greenForeground
        case (true, true):   return darkGreenForeground
        case (false, false): return redForeground
        case (false, true):  return darkRedForeground
        }
    }

    static func symbol(isTrading: Bool) -> String {
        isTrading ? "cart.fill" : "cart.badge.minus"
    }
}
