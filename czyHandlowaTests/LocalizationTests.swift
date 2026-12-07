import Foundation
import Testing
@testable import czyHandlowa

@Suite("Języki")
struct LocalizationTests {

    // MARK: Rozstrzyganie języka

    @Test("Automatyczny: obsługiwany język telefonu wygrywa", arguments: [
        (["uk-UA"], "uk"), (["de-AT", "pl-PL"], "de"), (["en-US"], "en"),
        (["cs-CZ"], "cs"), (["sk"], "sk"), (["pl-PL"], "pl"),
    ])
    func automaticSupported(preferred: [String], expected: String) {
        #expect(AppLanguage.automatic.resolvedCode(preferredLanguages: preferred) == expected)
    }

    @Test("Automatyczny: nieobsługiwany język telefonu → polski")
    func automaticUnsupported() {
        #expect(AppLanguage.automatic.resolvedCode(preferredLanguages: ["fr-FR"]) == "pl")
        #expect(AppLanguage.automatic.resolvedCode(preferredLanguages: ["ja-JP", "zh-Hans"]) == "pl")
        #expect(AppLanguage.automatic.resolvedCode(preferredLanguages: []) == "pl")
        // Drugi język z listy, jeśli pierwszy nie jest obsługiwany (jak w iOS).
        #expect(AppLanguage.automatic.resolvedCode(preferredLanguages: ["fr-FR", "en-GB"]) == "en")
    }

    @Test("Wybór ręczny wygrywa z językiem telefonu")
    func manualChoiceWins() {
        #expect(AppLanguage.cs.resolvedCode(preferredLanguages: ["en-US"]) == "cs")
        #expect(AppLanguage.pl.resolvedCode(preferredLanguages: ["uk-UA"]) == "pl")
        #expect(AppLanguage.uk.resolvedCode(preferredLanguages: ["fr-FR"]) == "uk")
    }

    // MARK: Pluralizacja „za X dni”

    static let plurals: [(String, [Int: String])] = [
        ("pl", [1: "za 1 dzień", 2: "za 2 dni", 5: "za 5 dni", 22: "za 22 dni"]),
        ("en", [1: "in 1 day", 2: "in 2 days", 5: "in 5 days", 22: "in 22 days"]),
        ("de", [1: "in 1 Tag", 2: "in 2 Tagen", 5: "in 5 Tagen", 22: "in 22 Tagen"]),
        ("cs", [1: "za 1 den", 2: "za 2 dny", 5: "za 5 dní", 22: "za 22 dní"]),
        ("sk", [1: "o 1 deň", 2: "o 2 dni", 5: "o 5 dní", 22: "o 22 dní"]),
        ("uk", [1: "через 1 день", 2: "через 2 дні", 5: "через 5 днів", 22: "через 22 дні"]),
    ]

    @Test("Odmiana „za X dni” dla 1, 2, 5, 22", arguments: plurals)
    func pluralization(lang: String, expected: [Int: String]) {
        for (n, text) in expected {
            #expect(L10n.daysIn(n, lang: lang) == text, "\(lang) \(n)")
        }
    }

    @Test("Dziś / jutro / za X dni", arguments: AppLanguage.supportedCodes)
    func daysText(lang: String) {
        #expect(SundayStatus.daysText(0, lang: lang) == L10n.tr("today", lang: lang))
        #expect(SundayStatus.daysText(1, lang: lang) == L10n.tr("tomorrow", lang: lang))
        #expect(SundayStatus.daysText(5, lang: lang) == L10n.daysIn(5, lang: lang))
    }

    // MARK: Kompletność tłumaczeń

    static let keys = [
        "header.today", "header.upcoming", "status.trading.title", "status.ban.title",
        "status.trading.subtitle", "status.ban.subtitle", "today", "tomorrow", "next.trading",
        "next.trading.short", "list.title", "widget.sunday", "widget.description", "settings",
        "appearance", "appearance.automatic", "appearance.light", "appearance.dark", "language",
        "language.automatic", "notifications.toggle", "notifications.caption", "notifications.denied",
        "notifications.openSettings", "privacy", "primer.title", "primer.body", "primer.enable",
        "primer.later",
    ] + (1...10).map { "notification.open.\($0)" } + (1...10).map { "notification.closed.\($0)" }

    @Test("Każdy klucz ma tłumaczenie w każdym języku", arguments: AppLanguage.supportedCodes)
    func allKeysTranslated(lang: String) {
        for key in Self.keys {
            let value = L10n.bundle(for: lang)
                .localizedString(forKey: key, value: "<brak>", table: "Localizable")
            #expect(value != "<brak>" && !value.isEmpty, "Brak \(key) w \(lang)")
        }
    }

    @Test("Teksty różnią się między językami (ładowany jest właściwy .lproj)")
    func languagesDiffer() {
        let titles = Set(AppLanguage.supportedCodes.map { L10n.tr("status.ban.title", lang: $0) })
        #expect(titles.count == 6)
        #expect(L10n.tr("status.ban.title", lang: "pl") == "Zakaz handlu")
        #expect(L10n.tr("status.ban.title", lang: "en") == "Trading ban")
    }

    // MARK: Daty

    @Test("Nazwy miesięcy w wybranym języku")
    func dates() {
        let date = TradingSundays.makeDate(2026, 12, 6)!
        #expect(SundayStatus.longDate(date, lang: "pl") == "6 grudnia")
        #expect(SundayStatus.longDate(date, lang: "en") == "6 December")
        #expect(SundayStatus.longDate(date, lang: "de") == "6. Dezember")
        #expect(SundayStatus.longDate(date, lang: "cs") == "6. prosince")
        #expect(SundayStatus.longDate(date, lang: "sk") == "6. decembra")
        #expect(SundayStatus.longDate(date, lang: "uk") == "6 грудня")
    }
}
