import Foundation

/// Język aplikacji wybrany przez użytkownika. Domyślnie: automatyczny (język telefonu,
/// jeśli jest obsługiwany, w przeciwnym razie polski). Wspólny dla aplikacji, widgetu i powiadomień.
nonisolated enum AppLanguage: String, CaseIterable, Identifiable {
    case automatic, pl, en, de, cs, sk, uk

    static let storageKey = "appLanguage"
    static let fallbackCode = "pl"
    static let supportedCodes = ["pl", "en", "de", "cs", "sk", "uk"]

    /// Aktualny wybór zapisany we wspólnych ustawieniach (App Group).
    static var current: AppLanguage {
        AppLanguage(rawValue: AppGroup.defaults.string(forKey: storageKey) ?? "") ?? .automatic
    }

    var id: String { rawValue }

    /// Nazwa w menu – języki zawsze w ich własnym języku.
    var displayName: String {
        switch self {
        case .automatic: return L10n.tr("language.automatic")
        case .pl: return "Polski"
        case .en: return "English"
        case .de: return "Deutsch"
        case .cs: return "Čeština"
        case .sk: return "Slovenčina"
        case .uk: return "Українська"
        }
    }

    /// Kod języka, w którym faktycznie wyświetlamy treści.
    func resolvedCode(preferredLanguages: [String] = Locale.preferredLanguages) -> String {
        guard self == .automatic else { return rawValue }
        return Self.firstSupported(in: preferredLanguages)
    }

    /// Pierwszy obsługiwany język z listy preferowanych języków telefonu; inaczej polski.
    static func firstSupported(in preferredLanguages: [String]) -> String {
        for identifier in preferredLanguages {
            let code = Locale(identifier: identifier).language.languageCode?.identifier ?? identifier
            if supportedCodes.contains(code) { return code }
        }
        return fallbackCode
    }
}

/// Tłumaczenia z String Catalog (`Shared/Localizable.xcstrings`) w języku wybranym
/// w aplikacji – niezależnie od języka systemu. Działa od razu, bez restartu.
nonisolated enum L10n {
    private final class BundleToken {}

    /// Kod języka wg bieżącego wyboru.
    static var code: String { AppLanguage.current.resolvedCode() }

    /// Locale do formatowania dat (nazwy miesięcy i kolejność zgodnie z językiem).
    static var locale: Locale { locale(for: code) }

    static func locale(for code: String) -> Locale {
        switch code {
        case "pl": return Locale(identifier: "pl_PL")
        case "en": return Locale(identifier: "en_GB")
        case "de": return Locale(identifier: "de_DE")
        case "cs": return Locale(identifier: "cs_CZ")
        case "sk": return Locale(identifier: "sk_SK")
        case "uk": return Locale(identifier: "uk_UA")
        default: return Locale(identifier: code)
        }
    }

    static func bundle(for code: String) -> Bundle {
        let base = Bundle(for: BundleToken.self)
        if let path = base.path(forResource: code, ofType: "lproj"), let bundle = Bundle(path: path) {
            return bundle
        }
        return base
    }

    /// Tekst dla klucza (z ewentualnymi argumentami formatu, w tym liczebnikami z odmianą).
    static func tr(_ key: String, _ args: CVarArg..., lang: String? = nil) -> String {
        let code = lang ?? self.code
        let format = bundle(for: code).localizedString(forKey: key, value: nil, table: "Localizable")
        guard !args.isEmpty else { return format }
        return String(format: format, locale: locale(for: code), arguments: args)
    }

    /// „za 5 dni” z poprawną odmianą w danym języku.
    static func daysIn(_ days: Int, lang: String? = nil) -> String {
        tr("days.in", days, lang: lang)
    }

    /// Pierwsza litera wielka, zgodnie z regułami języka.
    static func capitalizedFirst(_ text: String, lang: String? = nil) -> String {
        guard let first = text.first else { return text }
        return String(first).uppercased(with: locale(for: lang ?? code)) + text.dropFirst()
    }
}
