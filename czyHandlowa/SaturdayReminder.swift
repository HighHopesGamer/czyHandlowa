import Foundation
import UserNotifications

/// Plan sobotnich powiadomień (sobota 10:00 czasu lokalnego telefonu). Czysta logika – testowalna.
/// Treść zależy od statusu jutrzejszej niedzieli; wariant (1–10) losowany bez powtórzeń tydzień po tygodniu.
nonisolated enum SaturdayReminder {
    static let enabledKey = "saturdayNotifications"
    static let assignmentsKey = "saturdayNotificationVariants"
    static let promptShownKey = "saturdayNotificationPromptShown"
    static let identifierPrefix = "saturday-"
    static let hour = 10
    static let weeksAhead = 12
    static let variantCount = 10

    struct Planned: Equatable {
        let fireDate: Date
        let key: String
        let shopsOpenTomorrow: Bool
        let variant: Int

        var bodyKey: String { "notification.\(shopsOpenTomorrow ? "open" : "closed").\(variant)" }
        var identifier: String { SaturdayReminder.identifierPrefix + key }
    }

    /// Czy użytkownik chce powiadomień (domyślnie tak).
    static var isEnabled: Bool {
        AppGroup.defaults.object(forKey: enabledKey) as? Bool ?? true
    }

    /// Kolejne soboty o 10:00 (ściśle po `now`) w kalendarzu telefonu.
    static func saturdays(after now: Date, count: Int = weeksAhead, calendar: Calendar = .current) -> [Date] {
        var match = DateComponents()
        match.weekday = 7
        match.hour = hour
        match.minute = 0
        match.second = 0
        var result: [Date] = []
        var cursor = now
        while result.count < count,
              let next = calendar.nextDate(after: cursor, matching: match, matchingPolicy: .nextTime) {
            result.append(next)
            cursor = next
        }
        return result
    }

    static func key(for saturday: Date, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: saturday)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// Czy niedziela po danej sobocie (wg daty w kalendarzu telefonu) jest handlowa w Polsce.
    static func shopsOpen(dayAfter saturday: Date, calendar: Calendar) -> Bool {
        let c = calendar.dateComponents([.year, .month, .day], from: saturday)
        guard let day = TradingSundays.makeDate(c.year ?? 0, c.month ?? 0, c.day ?? 0),
              let sunday = TradingSundays.calendar.date(byAdding: .day, value: 1, to: day) else { return false }
        return TradingSundays.isTradingSunday(sunday)
    }

    /// Plan na kolejne soboty. Zachowuje warianty już przydzielone (`existing`: klucz daty → wariant),
    /// o ile nie powtarzają poprzedniego tygodnia, a brakujące losuje bez powtórzeń.
    static func plan<R: RandomNumberGenerator>(now: Date, calendar: Calendar = .current,
                                               existing: [String: Int], using rng: inout R) -> [Planned] {
        let dates = saturdays(after: now, calendar: calendar)
        var previous: Int? = dates.first
            .flatMap { calendar.date(byAdding: .day, value: -7, to: $0) }
            .flatMap { existing[key(for: $0, calendar: calendar)] }
        var result: [Planned] = []
        for date in dates {
            let k = key(for: date, calendar: calendar)
            var variant: Int
            if let kept = existing[k], (1...variantCount).contains(kept), kept != previous {
                variant = kept
            } else {
                repeat {
                    variant = Int.random(in: 1...variantCount, using: &rng)
                } while variant == previous
            }
            result.append(Planned(fireDate: date, key: k,
                                  shopsOpenTomorrow: shopsOpen(dayAfter: date, calendar: calendar),
                                  variant: variant))
            previous = variant
        }
        return result
    }
}

/// Planowanie lokalnych powiadomień w systemie (bez serwera, bez danych).
enum NotificationScheduler {
    static var center: UNUserNotificationCenter { .current() }

    static func authorizationStatus() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    static func isAllowed(_ status: UNAuthorizationStatus) -> Bool {
        status == .authorized || status == .provisional || status == .ephemeral
    }

    /// Prośba o zgodę w systemowym okienku. Zwraca, czy powiadomienia są dozwolone.
    @discardableResult
    static func requestAuthorization() async -> Bool {
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        await reschedule()
        return granted
    }

    /// Jednorazowo (przełącznik włączony – domyślnie tak) pokazuje systemowe okienko zgody, jeśli zgoda
    /// jest jeszcze nieustalona albo tylko tymczasowa. Odmowa: przełącznik w ustawieniach pokaże stan wyłączony.
    static func requestAuthorizationIfNeeded() async {
        let defaults = AppGroup.defaults
        guard SaturdayReminder.isEnabled, !defaults.bool(forKey: SaturdayReminder.promptShownKey) else { return }
        let status = await authorizationStatus()
        guard status == .notDetermined || status == .provisional else {
            defaults.set(true, forKey: SaturdayReminder.promptShownKey)
            return
        }
        defaults.set(true, forKey: SaturdayReminder.promptShownKey)
        await requestAuthorization()
    }

    /// Usuwa zaplanowane sobotnie powiadomienia i planuje je od nowa w bieżącym języku.
    static func reschedule() async {
        let pending = await center.pendingNotificationRequests()
        let ours = pending.map(\.identifier).filter { $0.hasPrefix(SaturdayReminder.identifierPrefix) || $0 == debugIdentifier }
        center.removePendingNotificationRequests(withIdentifiers: ours)

        guard SaturdayReminder.isEnabled, isAllowed(await authorizationStatus()) else { return }

        let defaults = AppGroup.defaults
        let existing = defaults.dictionary(forKey: SaturdayReminder.assignmentsKey) as? [String: Int] ?? [:]
        var rng = SystemRandomNumberGenerator()
        let calendar = Calendar.current
        let plan = SaturdayReminder.plan(now: .now, calendar: calendar, existing: existing, using: &rng)

        for item in plan {
            let content = UNMutableNotificationContent()
            content.title = "czy handlowa"
            content.body = L10n.tr(item.bodyKey)
            content.sound = .default
            let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: item.fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: item.identifier, content: content, trigger: trigger))
        }

        // Zapamiętaj przydział wariantów (także ostatni tydzień – żeby kolejny go nie powtórzył).
        let cutoff = plan.first
            .flatMap { calendar.date(byAdding: .day, value: -7, to: $0.fireDate) }
            .map { SaturdayReminder.key(for: $0, calendar: calendar) } ?? ""
        var keep = existing.filter { $0.key >= cutoff }
        for item in plan { keep[item.key] = item.variant }
        defaults.set(keep, forKey: SaturdayReminder.assignmentsKey)

        #if DEBUG
        await scheduleDebugNotification(using: plan.first)
        #endif
    }

    static let debugIdentifier = "debug-in-one-minute"

    #if DEBUG
    /// TYLKO DO TESTU NA URZĄDZENIU (Debug): powiadomienie za 1 minutę. Usunąć przed wydaniem.
    private static func scheduleDebugNotification(using item: SaturdayReminder.Planned?) async {
        guard let item else { return }
        let content = UNMutableNotificationContent()
        content.title = "czy handlowa"
        content.body = L10n.tr(item.bodyKey)
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 60, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: debugIdentifier, content: content, trigger: trigger))
    }
    #endif
}
