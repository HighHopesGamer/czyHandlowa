import Foundation

/// Wylicza niedziele handlowe w Polsce na podstawie ustawy z 10 stycznia 2018 r.
/// o ograniczeniu handlu w niedziele i święta (art. 7, stan prawny od 2025 r.):
/// - trzy kolejne niedziele poprzedzające Wigilię Bożego Narodzenia,
/// - niedziela bezpośrednio poprzedzająca Wielkanoc,
/// - ostatnia niedziela stycznia, kwietnia, czerwca i sierpnia
///   (chyba że przypada w niej święto – wtedy zakaz obowiązuje, art. 7 ust. 2).
/// Działa całkowicie offline. Jeśli ustawa się zmieni, wystarczy poprawić reguły
/// albo dopisać wyjątek do `overrides`.
nonisolated enum TradingSundays {

    /// Ręczne wyjątki: "rrrr-MM-dd": true (handlowa) / false (zakaz).
    /// Np. jednorazowe zmiany wprowadzone specjalną ustawą.
    static let overrides: [String: Bool] = [:]

    static let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Warsaw") ?? .current
        cal.locale = Locale(identifier: "pl_PL")
        cal.firstWeekday = 2
        return cal
    }()

    // MARK: - Publiczne API

    /// Najbliższa niedziela – dziś, jeśli dziś jest niedziela.
    static func upcomingSunday(from date: Date = .now) -> Date {
        let day = calendar.startOfDay(for: date)
        let weekday = calendar.component(.weekday, from: day) // 1 = niedziela
        let offset = (8 - weekday) % 7
        return calendar.date(byAdding: .day, value: offset, to: day) ?? day
    }

    static func isTradingSunday(_ date: Date) -> Bool {
        let day = calendar.startOfDay(for: date)
        if let forced = overrides[key(for: day)] { return forced }
        guard calendar.component(.weekday, from: day) == 1 else { return false }
        let year = calendar.component(.year, from: day)
        return tradingSundays(in: year).contains(day)
    }

    /// Pierwsza niedziela handlowa ściśle po podanej dacie.
    static func nextTradingSunday(after date: Date) -> Date? {
        let start = calendar.startOfDay(for: date)
        let year = calendar.component(.year, from: start)
        for y in year...(year + 2) {
            if let found = tradingSundays(in: y).first(where: { $0 > start }) {
                return found
            }
        }
        return nil
    }

    /// Wszystkie niedziele handlowe w danym roku, posortowane.
    static func tradingSundays(in year: Int) -> [Date] {
        var result = Set<Date>()

        // Ostatnia niedziela stycznia, kwietnia, czerwca i sierpnia – o ile nie jest świętem.
        let holidays = publicHolidays(in: year)
        for month in [1, 4, 6, 8] {
            if let sunday = lastSunday(month: month, year: year), !holidays.contains(sunday) {
                result.insert(sunday)
            }
        }

        // Niedziela bezpośrednio przed Wielkanocą.
        let easter = easterSunday(year: year)
        if let palmSunday = calendar.date(byAdding: .day, value: -7, to: easter) {
            result.insert(palmSunday)
        }

        // Trzy kolejne niedziele przed Wigilią.
        if let christmasEve = makeDate(year, 12, 24) {
            let weekday = calendar.component(.weekday, from: christmasEve)
            let back = weekday == 1 ? 7 : weekday - 1
            for i in 0..<3 {
                if let d = calendar.date(byAdding: .day, value: -(back + 7 * i), to: christmasEve) {
                    result.insert(d)
                }
            }
        }

        // Wyjątki ręczne z tego roku.
        for (k, isTrading) in overrides {
            guard let d = date(fromKey: k), calendar.component(.year, from: d) == year else { continue }
            if isTrading { result.insert(d) } else { result.remove(d) }
        }

        return result.sorted()
    }

    // MARK: - Pomocnicze

    /// Wielkanoc wg algorytmu Meeusa/Jonesa/Butchera (kalendarz gregoriański).
    static func easterSunday(year: Int) -> Date {
        let a = year % 19
        let b = year / 100
        let c = year % 100
        let d = b / 4
        let e = b % 4
        let f = (b + 8) / 25
        let g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4
        let k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31
        let day = ((h + l - 7 * m + 114) % 31) + 1
        return makeDate(year, month, day)!
    }

    /// Święta ustawowo wolne (tylko te istotne dla reguły "ostatniej niedzieli").
    static func publicHolidays(in year: Int) -> Set<Date> {
        let easter = easterSunday(year: year)
        var days: [Date?] = [
            makeDate(year, 1, 1), makeDate(year, 1, 6),
            makeDate(year, 5, 1), makeDate(year, 5, 3),
            makeDate(year, 8, 15), makeDate(year, 11, 1), makeDate(year, 11, 11),
            makeDate(year, 12, 24), makeDate(year, 12, 25), makeDate(year, 12, 26),
        ]
        days.append(easter)
        days.append(calendar.date(byAdding: .day, value: 1, to: easter))   // Poniedziałek Wielkanocny
        days.append(calendar.date(byAdding: .day, value: 49, to: easter))  // Zielone Świątki
        days.append(calendar.date(byAdding: .day, value: 60, to: easter))  // Boże Ciało
        return Set(days.compactMap { $0 })
    }

    static func lastSunday(month: Int, year: Int) -> Date? {
        guard let first = makeDate(year, month, 1),
              let nextMonth = calendar.date(byAdding: .month, value: 1, to: first),
              let lastDay = calendar.date(byAdding: .day, value: -1, to: nextMonth) else { return nil }
        let weekday = calendar.component(.weekday, from: lastDay)
        return calendar.date(byAdding: .day, value: -(weekday - 1), to: lastDay)
    }

    static func makeDate(_ year: Int, _ month: Int, _ day: Int) -> Date? {
        calendar.date(from: DateComponents(year: year, month: month, day: day))
    }

    static func daysBetween(_ from: Date, _ to: Date) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: from),
                                to: calendar.startOfDay(for: to)).day ?? 0
    }

    private static func key(for date: Date) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    private static func date(fromKey key: String) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return makeDate(parts[0], parts[1], parts[2])
    }
}

/// Gotowy do wyświetlenia stan – wspólny dla aplikacji i widgetu.
nonisolated struct SundayStatus {
    let date: Date
    let upcomingSunday: Date
    let isTrading: Bool
    let nextTrading: Date?

    init(now: Date = .now) {
        date = now
        upcomingSunday = TradingSundays.upcomingSunday(from: now)
        isTrading = TradingSundays.isTradingSunday(upcomingSunday)
        nextTrading = TradingSundays.nextTradingSunday(after: upcomingSunday)
    }

    var isToday: Bool { TradingSundays.daysBetween(date, upcomingSunday) == 0 }

    var daysToUpcoming: Int { TradingSundays.daysBetween(date, upcomingSunday) }

    var daysToNextTrading: Int? { nextTrading.map { TradingSundays.daysBetween(date, $0) } }

    var statusTitle: String { L10n.tr(isTrading ? "status.trading.title" : "status.ban.title") }

    var statusSubtitle: String { L10n.tr(isTrading ? "status.trading.subtitle" : "status.ban.subtitle") }

    /// „Dziś”, „Jutro”, „Za 5 dni” – z wielkiej litery.
    var upcomingLabel: String { L10n.capitalizedFirst(Self.daysText(daysToUpcoming)) }

    /// Kolejne niedziele handlowe od najbliższej niedzieli włącznie.
    func upcomingTradingSundays(limit: Int) -> [Date] {
        var result: [Date] = []
        var cursor = TradingSundays.calendar.date(byAdding: .day, value: -1, to: upcomingSunday) ?? upcomingSunday
        while result.count < limit, let next = TradingSundays.nextTradingSunday(after: cursor) {
            result.append(next)
            cursor = next
        }
        return result
    }

    /// „6 grudnia”, „6 December”, „6. Dezember” – w języku aplikacji.
    static func longDate(_ date: Date, lang: String? = nil) -> String {
        format(date, template: "dMMMM", lang: lang)
    }

    /// „6.12”, „06/12”, „6. 12.” – krótka data w języku aplikacji.
    static func shortDate(_ date: Date, lang: String? = nil) -> String {
        format(date, template: "dM", lang: lang)
    }

    /// Dzień tygodnia i data, np. „niedziela, 6 grudnia” (lista niedziel).
    static func weekdayDate(_ date: Date, lang: String? = nil) -> String {
        format(date, template: "EEEEdMMMM", lang: lang)
    }

    static func daysText(_ days: Int, lang: String? = nil) -> String {
        switch days {
        case 0: return L10n.tr("today", lang: lang)
        case 1: return L10n.tr("tomorrow", lang: lang)
        default: return L10n.daysIn(days, lang: lang)
        }
    }

    /// Godzina sobotniego powiadomienia w formacie języka aplikacji (np. „10:00”, „10 AM”).
    static func notificationTime(lang: String? = nil) -> String {
        var components = DateComponents()
        components.hour = 10
        components.minute = 0
        let date = Calendar.current.date(from: components) ?? .now
        let f = DateFormatter()
        f.locale = L10n.locale(for: lang ?? L10n.code)
        f.setLocalizedDateFormatFromTemplate("jmm")
        return f.string(from: date)
    }

    private static func format(_ date: Date, template: String, lang: String?) -> String {
        let locale = L10n.locale(for: lang ?? L10n.code)
        let f = DateFormatter()
        f.locale = locale
        f.timeZone = TradingSundays.calendar.timeZone
        f.setLocalizedDateFormatFromTemplate(template)
        return f.string(from: date)
    }
}
