import Foundation

/// Wspólne ustawienia aplikacji i widgetu (App Group).
nonisolated enum AppGroup {
    static let id = "group.com.bartoszholecko.czyhandlowa"
    static let defaults: UserDefaults = UserDefaults(suiteName: id) ?? .standard
}

/// Tryb wyglądu wybrany przez użytkownika. Domyślnie: automatyczny (zgodny z systemem).
nonisolated enum AppearanceMode: String, CaseIterable, Identifiable {
    case automatic, light, dark

    static let storageKey = "appearanceMode"

    /// Aktualny wybór zapisany we wspólnych ustawieniach.
    static var current: AppearanceMode {
        AppearanceMode(rawValue: AppGroup.defaults.string(forKey: storageKey) ?? "") ?? .automatic
    }

    var id: String { rawValue }

    var title: String {
        switch self {
        case .automatic: return L10n.tr("appearance.automatic")
        case .light: return L10n.tr("appearance.light")
        case .dark: return L10n.tr("appearance.dark")
        }
    }

    var symbol: String {
        switch self {
        case .automatic: return "circle.lefthalf.filled"
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        }
    }

    /// Czy używać ciemnych kolorów, biorąc pod uwagę tryb systemu.
    func isDark(systemIsDark: Bool) -> Bool {
        switch self {
        case .automatic: return systemIsDark
        case .light: return false
        case .dark: return true
        }
    }
}
