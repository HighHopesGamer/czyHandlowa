import Foundation
import Testing
@testable import czyHandlowa

/// Deterministyczny generator do testów losowania wariantów.
struct SeededGenerator: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

@Suite("Powiadomienia w sobotę")
struct SaturdayReminderTests {
    let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Warsaw")!
        return cal
    }()

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
    }

    @Test("12 kolejnych sobót o 10:00, bez dubli, co tydzień")
    func saturdaysAtTen() {
        let dates = SaturdayReminder.saturdays(after: date(2026, 12, 7), calendar: calendar)
        #expect(dates.count == 12)
        #expect(Set(dates).count == 12)
        for d in dates {
            let c = calendar.dateComponents([.weekday, .hour, .minute], from: d)
            #expect(c.weekday == 7 && c.hour == 10 && c.minute == 0)
        }
        for (a, b) in zip(dates, dates.dropFirst()) {
            #expect(calendar.dateComponents([.day], from: a, to: b).day == 7)
        }
        #expect(dates.first == date(2026, 12, 12, 10))
    }

    @Test("Sobota przed 10:00 – dzisiejsze powiadomienie; po 10:00 – od przyszłego tygodnia")
    func saturdayBoundary() {
        #expect(SaturdayReminder.saturdays(after: date(2026, 12, 12, 9), calendar: calendar).first
                == date(2026, 12, 12, 10))
        #expect(SaturdayReminder.saturdays(after: date(2026, 12, 12, 11), calendar: calendar).first
                == date(2026, 12, 19, 10))
    }

    @Test("Treść wg jutrzejszej niedzieli: handlowa → otwarte, niehandlowa → zamknięte")
    func contentByStatus() {
        var rng = SeededGenerator(state: 1)
        let plan = SaturdayReminder.plan(now: date(2026, 11, 23), calendar: calendar, existing: [:], using: &rng)
        let byKey = Dictionary(uniqueKeysWithValues: plan.map { ($0.key, $0) })
        // 28.11 → niedziela 29.11 zakaz; 5.12 → 6.12 handlowa; 19.12 → 20.12 handlowa; 26.12 → 27.12 zakaz.
        #expect(byKey["2026-11-28"]?.shopsOpenTomorrow == false)
        #expect(byKey["2026-12-05"]?.shopsOpenTomorrow == true)
        #expect(byKey["2026-12-19"]?.shopsOpenTomorrow == true)
        #expect(byKey["2026-12-26"]?.shopsOpenTomorrow == false)
        #expect(byKey["2026-11-28"]?.bodyKey.hasPrefix("notification.closed.") == true)
        #expect(byKey["2026-12-05"]?.bodyKey.hasPrefix("notification.open.") == true)
        // 2027: 30.01 → 31.01 handlowa.
        #expect(byKey["2027-01-30"]?.shopsOpenTomorrow == true)
    }

    @Test("Wariant nie powtarza się tydzień po tygodniu", arguments: [1, 2, 3, 42, 2026, 99_999] as [UInt64])
    func noRepeats(seed: UInt64) {
        var rng = SeededGenerator(state: seed)
        let plan = SaturdayReminder.plan(now: date(2026, 12, 7), calendar: calendar, existing: [:], using: &rng)
        #expect(plan.allSatisfy { (1...10).contains($0.variant) })
        for (a, b) in zip(plan, plan.dropFirst()) {
            #expect(a.variant != b.variant)
        }
    }

    @Test("Ponowne planowanie zachowuje warianty i nie powtarza poprzedniego tygodnia")
    func replanKeepsAssignments() {
        var rng = SeededGenerator(state: 7)
        let first = SaturdayReminder.plan(now: date(2026, 12, 7), calendar: calendar, existing: [:], using: &rng)
        var existing = Dictionary(uniqueKeysWithValues: first.map { ($0.key, $0.variant) })
        let again = SaturdayReminder.plan(now: date(2026, 12, 8), calendar: calendar, existing: existing, using: &rng)
        #expect(Array(again.prefix(11)) == Array(first.prefix(11)))

        // Tydzień później: pierwszy plan nie może powtórzyć wariantu z minionej soboty.
        existing["2026-12-19"] = existing["2026-12-12"]
        let next = SaturdayReminder.plan(now: date(2026, 12, 14), calendar: calendar, existing: existing, using: &rng)
        #expect(next.first?.key == "2026-12-19")
        #expect(next.first?.variant != existing["2026-12-12"])
    }

    @Test("Każdy wariant ma tekst w każdym języku i różni się od pozostałych", arguments: AppLanguage.supportedCodes)
    func variantTexts(lang: String) {
        for kind in ["open", "closed"] {
            let texts = (1...10).map { L10n.tr("notification.\(kind).\($0)", lang: lang) }
            #expect(Set(texts).count == 10)
            #expect(texts.allSatisfy { !$0.hasPrefix("notification.") })
        }
    }
}
