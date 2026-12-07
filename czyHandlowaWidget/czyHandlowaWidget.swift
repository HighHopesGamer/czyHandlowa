import WidgetKit
import SwiftUI

// MARK: - Dane

struct SundayEntry: TimelineEntry {
    let date: Date
    let status: SundayStatus
}

struct SundayProvider: TimelineProvider {
    func placeholder(in context: Context) -> SundayEntry {
        SundayEntry(date: .now, status: SundayStatus())
    }

    func getSnapshot(in context: Context, completion: @escaping (SundayEntry) -> Void) {
        completion(SundayEntry(date: .now, status: SundayStatus()))
    }

    /// Wpis na teraz + po jednym na każdą kolejną północ (8 dni), potem odświeżenie.
    func getTimeline(in context: Context, completion: @escaping (Timeline<SundayEntry>) -> Void) {
        let cal = TradingSundays.calendar
        let now = Date.now
        var entries = [SundayEntry(date: now, status: SundayStatus(now: now))]
        let today = cal.startOfDay(for: now)
        for offset in 1...8 {
            if let midnight = cal.date(byAdding: .day, value: offset, to: today) {
                entries.append(SundayEntry(date: midnight, status: SundayStatus(now: midnight)))
            }
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

// MARK: - Widoki

struct CzyHandlowaWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var colorScheme
    let entry: SundayEntry

    private var status: SundayStatus { entry.status }
    /// Uwzględnia tryb wybrany w aplikacji (Automatyczny / Jasny / Ciemny).
    private var isDark: Bool { AppearanceMode.current.isDark(systemIsDark: colorScheme == .dark) }
    private var fg: Color { Theme.foreground(isTrading: status.isTrading, dark: isDark) }

    var body: some View {
        Group {
            switch family {
            case .systemMedium: medium
            case .systemLarge: large
            case .systemExtraLarge: extraLarge
            default: small
            }
        }
        .foregroundStyle(fg)
        .containerBackground(for: .widget) {
            Theme.background(isTrading: status.isTrading, dark: isDark)
        }
    }

    private var sundayHeader: String {
        status.isToday ? L10n.tr("header.today") : L10n.tr("widget.sunday", SundayStatus.shortDate(status.upcomingSunday))
    }

    // Mały: tylko najważniejsze.
    private var small: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(sundayHeader)
                .font(.caption.weight(.semibold))
                .opacity(0.8)
            Spacer(minLength: 0)
            Image(systemName: Theme.symbol(isTrading: status.isTrading))
                .font(.title2.weight(.semibold))
            Text(status.statusTitle)
                .font(.system(.title3, design: .rounded).weight(.heavy))
                .minimumScaleFactor(0.7)
                .lineLimit(2)
            Text(status.upcomingLabel)
                .font(.caption)
                .opacity(0.8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    // Średni: status + następna handlowa.
    private var medium: some View {
        HStack(spacing: 16) {
            small
            Rectangle()
                .fill(fg.opacity(0.25))
                .frame(width: 1)
            VStack(alignment: .leading, spacing: 4) {
                Text(L10n.tr("next.trading.short"))
                    .font(.caption.weight(.semibold))
                    .opacity(0.8)
                Spacer(minLength: 0)
                if let next = status.nextTrading, let days = status.daysToNextTrading {
                    Text(SundayStatus.longDate(next))
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                    Text(SundayStatus.daysText(days))
                        .font(.caption)
                        .opacity(0.8)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    // Duży: status + lista najbliższych niedziel handlowych.
    private var large: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(sundayHeader)
                        .font(.subheadline.weight(.semibold))
                        .opacity(0.8)
                    Text(status.statusTitle)
                        .font(.system(.largeTitle, design: .rounded).weight(.heavy))
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                    Text(status.statusSubtitle)
                        .font(.subheadline)
                        .opacity(0.85)
                }
                Spacer()
                Image(systemName: Theme.symbol(isTrading: status.isTrading))
                    .font(.largeTitle.weight(.semibold))
            }
            Rectangle().fill(fg.opacity(0.25)).frame(height: 1)
            Text(L10n.tr("list.title"))
                .font(.caption.weight(.semibold))
                .opacity(0.8)
            ForEach(status.upcomingTradingSundays(limit: 5), id: \.self) { day in
                HStack {
                    Text(SundayStatus.longDate(day))
                        .font(.body.weight(.semibold))
                    Spacer()
                    Text(SundayStatus.daysText(TradingSundays.daysBetween(entry.date, day)))
                        .font(.subheadline)
                        .opacity(0.8)
                }
            }
            Spacer(minLength: 0)
        }
    }

    // Bardzo duży (iPad): status i następna handlowa po lewej, lista 10 niedziel w dwóch kolumnach.
    private var extraLarge: some View {
        let days = status.upcomingTradingSundays(limit: 10)
        let half = (days.count + 1) / 2
        return HStack(alignment: .top, spacing: 24) {
            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.tr(status.isToday ? "header.today" : "header.upcoming"))
                    .font(.headline)
                    .opacity(0.8)
                Text(SundayStatus.longDate(status.upcomingSunday))
                    .font(.system(.title, design: .rounded).weight(.bold))
                Spacer(minLength: 0)
                Image(systemName: Theme.symbol(isTrading: status.isTrading))
                    .font(.system(size: 52, weight: .semibold))
                Text(status.statusTitle)
                    .font(.system(size: 40, weight: .heavy, design: .rounded))
                    .minimumScaleFactor(0.6)
                    .lineLimit(2)
                Text(status.statusSubtitle)
                    .font(.title3)
                    .opacity(0.85)
                Spacer(minLength: 0)
                if let next = status.nextTrading, let daysTo = status.daysToNextTrading {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.tr("next.trading"))
                            .font(.subheadline.weight(.semibold))
                            .opacity(0.8)
                        Text(SundayStatus.longDate(next))
                            .font(.system(.title2, design: .rounded).weight(.bold))
                        Text(SundayStatus.daysText(daysTo))
                            .font(.subheadline)
                            .opacity(0.8)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)

            Rectangle().fill(fg.opacity(0.25)).frame(width: 1)

            VStack(alignment: .leading, spacing: 10) {
                Text(L10n.tr("list.title"))
                    .font(.subheadline.weight(.semibold))
                    .opacity(0.8)
                HStack(alignment: .top, spacing: 20) {
                    sundayColumn(Array(days.prefix(half)))
                    sundayColumn(Array(days.dropFirst(half)))
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    private func sundayColumn(_ days: [Date]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(days, id: \.self) { day in
                VStack(alignment: .leading, spacing: 1) {
                    Text(SundayStatus.longDate(day))
                        .font(.body.weight(.semibold))
                    Text(SundayStatus.daysText(TradingSundays.daysBetween(entry.date, day)))
                        .font(.caption)
                        .opacity(0.8)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Widget

struct CzyHandlowaWidget: Widget {
    let kind = "CzyHandlowaWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SundayProvider()) { entry in
            CzyHandlowaWidgetView(entry: entry)
                .environment(\.locale, L10n.locale)
        }
        .configurationDisplayName(Text(verbatim: "czy handlowa"))
        // Opis w galerii widgetów zawsze w języku systemu (jak cała galeria). System zapamiętuje
        // go na długo, więc język wybrany w aplikacji zostawałby tu nieaktualny.
        .description(Text("widget.description"))
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .systemExtraLarge])
    }
}

#Preview(as: .systemSmall) {
    CzyHandlowaWidget()
} timeline: {
    SundayEntry(date: .now, status: SundayStatus())
    SundayEntry(date: .now, status: SundayStatus(now: TradingSundays.makeDate(2026, 11, 25)!))
}

#Preview(as: .systemMedium) {
    CzyHandlowaWidget()
} timeline: {
    SundayEntry(date: .now, status: SundayStatus())
}

#Preview(as: .systemLarge) {
    CzyHandlowaWidget()
} timeline: {
    SundayEntry(date: .now, status: SundayStatus())
}

#Preview(as: .systemExtraLarge) {
    CzyHandlowaWidget()
} timeline: {
    SundayEntry(date: .now, status: SundayStatus())
}
