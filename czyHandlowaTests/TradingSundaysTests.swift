import Foundation
import Testing
@testable import czyHandlowa

/// Reguły niedziel handlowych – porównanie z oficjalnymi listami i przypadkami brzegowymi.
@Suite("Niedziele handlowe")
struct TradingSundaysTests {

    private func days(_ year: Int, _ list: [(Int, Int)]) -> [Date] {
        list.map { TradingSundays.makeDate(year, $0.0, $0.1)! }
    }

    @Test("Pełna lista 2026")
    func list2026() {
        let expected = days(2026, [(1, 25), (3, 29), (4, 26), (6, 28), (8, 30), (12, 6), (12, 13), (12, 20)])
        #expect(TradingSundays.tradingSundays(in: 2026) == expected)
    }

    @Test("Pełna lista 2027")
    func list2027() {
        let expected = days(2027, [(1, 31), (3, 21), (4, 25), (6, 27), (8, 29), (12, 5), (12, 12), (12, 19)])
        #expect(TradingSundays.tradingSundays(in: 2027) == expected)
    }

    @Test("2038: Wielkanoc 25 kwietnia – ostatnia niedziela kwietnia nie jest handlowa")
    func easterOnLastAprilSunday() {
        let easter = TradingSundays.easterSunday(year: 2038)
        #expect(easter == TradingSundays.makeDate(2038, 4, 25))
        #expect(!TradingSundays.isTradingSunday(TradingSundays.makeDate(2038, 4, 25)!))
        // Niedziela przed Wielkanocą nadal handlowa.
        #expect(TradingSundays.isTradingSunday(TradingSundays.makeDate(2038, 4, 18)!))
    }

    @Test("2028: Wigilia w niedzielę – handlowe 3, 10 i 17 grudnia")
    func christmasEveOnSunday() {
        let december = TradingSundays.tradingSundays(in: 2028).filter {
            TradingSundays.calendar.component(.month, from: $0) == 12
        }
        #expect(december == days(2028, [(12, 3), (12, 10), (12, 17)]))
        #expect(!TradingSundays.isTradingSunday(TradingSundays.makeDate(2028, 12, 24)!))
    }

    @Test("Najbliższa niedziela i następna handlowa")
    func upcomingAndNext() {
        // Środa 25.11.2026 → niedziela 29.11 (zakaz), następna handlowa 6.12.
        let status = SundayStatus(now: TradingSundays.makeDate(2026, 11, 25)!)
        #expect(status.upcomingSunday == TradingSundays.makeDate(2026, 11, 29))
        #expect(!status.isTrading)
        #expect(status.nextTrading == TradingSundays.makeDate(2026, 12, 6))
        #expect(status.daysToUpcoming == 4)

        // W niedzielę najbliższą niedzielą jest dziś.
        let sunday = SundayStatus(now: TradingSundays.makeDate(2026, 12, 6)!)
        #expect(sunday.isToday)
        #expect(sunday.isTrading)
        #expect(sunday.nextTrading == TradingSundays.makeDate(2026, 12, 13))
    }

    @Test("Następna handlowa po ostatniej w roku przechodzi na kolejny rok")
    func nextAcrossYear() {
        let next = TradingSundays.nextTradingSunday(after: TradingSundays.makeDate(2026, 12, 20)!)
        #expect(next == TradingSundays.makeDate(2027, 1, 31))
    }
}

@Suite("Układ")
struct LayoutTests {
    @Test("Dwie kolumny tylko, gdy jest miejsce", arguments: [
        (CGSize(width: 440, height: 860), false),   // iPhone pion
        (CGSize(width: 830, height: 400), true),    // iPhone poziom
        (CGSize(width: 466, height: 640), false),   // Duo zewnętrzny pion
        (CGSize(width: 600, height: 430), true),    // Duo zewnętrzny poziom
        (CGSize(width: 669, height: 890), true),    // Duo rozłożony pion
        (CGSize(width: 1032, height: 1340), true),  // iPad 13" pion
        (CGSize(width: 507, height: 1340), false),  // iPad Split View (wąskie okno)
        (CGSize(width: 320, height: 700), false),   // Slide Over
    ])
    func wideLayout(size: CGSize, expected: Bool) {
        #expect(StatusScreen.usesWideLayout(size) == expected)
    }
}
