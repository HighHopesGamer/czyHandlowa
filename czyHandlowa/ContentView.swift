import SwiftUI
import WidgetKit

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(AppearanceMode.storageKey, store: AppGroup.defaults) private var appearance: AppearanceMode = .automatic
    @AppStorage(AppLanguage.storageKey, store: AppGroup.defaults) private var language: AppLanguage = .automatic
    @State private var showPrimer = false

    var body: some View {
        let code = language.resolvedCode()
        TimelineView(.everyMinute) { context in
            StatusScreen(status: SundayStatus(now: DebugClock.now(context.date)), languageCode: code,
                         appearance: $appearance, language: $language)
        }
        .overlay(alignment: .bottom) {
            if showPrimer {
                NotificationPrimer { enable in
                    AppGroup.defaults.set(true, forKey: SaturdayReminder.primerShownKey)
                    withAnimation(.easeInOut(duration: 0.3)) { showPrimer = false }
                    AppGroup.defaults.set(enable, forKey: SaturdayReminder.enabledKey)
                    Task {
                        if enable {
                            let granted = await NotificationScheduler.requestAuthorization()
                            if !granted { AppGroup.defaults.set(false, forKey: SaturdayReminder.enabledKey) }
                        } else {
                            await NotificationScheduler.reschedule()
                        }
                    }
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .environment(\.locale, L10n.locale(for: code))
        .task { await showPrimerIfNeeded() }
        .onAppear {
            appearance.apply()
            DebugClock.applyOrientation()
        }
        .onChange(of: appearance) { _, mode in
            mode.apply()
            WidgetCenter.shared.reloadAllTimelines()
        }
        .onChange(of: language) { _, _ in
            WidgetCenter.shared.reloadAllTimelines()
            Task { await NotificationScheduler.reschedule() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                appearance.apply()
                AppIconManager.update(isTrading: SundayStatus().isTrading)
                Task { await NotificationScheduler.reschedule() }
            }
        }
    }
    /// Przy pierwszym uruchomieniu wersji z powiadomieniami: krótka karta z kontekstem,
    /// a dopiero po „Włącz” systemowa prośba o zgodę.
    private func showPrimerIfNeeded() async {
        let defaults = AppGroup.defaults
        guard !defaults.bool(forKey: SaturdayReminder.primerShownKey) else { return }
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "noPrimer") { return }
        #endif
        guard await NotificationScheduler.authorizationStatus() == .notDetermined else {
            defaults.set(true, forKey: SaturdayReminder.primerShownKey)
            return
        }
        try? await Task.sleep(for: .seconds(1.5))
        withAnimation(.easeInOut(duration: 0.4)) { showPrimer = true }
    }
}

/// Mała karta z prośbą o zgodę na sobotnie powiadomienia.
struct NotificationPrimer: View {
    let onChoice: (Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "bell.badge.fill")
                    .font(.title2)
                    .symbolRenderingMode(.hierarchical)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.tr("primer.title"))
                        .font(.headline)
                    Text(L10n.tr("primer.body", SundayStatus.notificationTime()))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            HStack(spacing: 10) {
                Button(L10n.tr("primer.later")) { onChoice(false) }
                    .buttonStyle(.bordered)
                    .tint(.primary)
                Spacer(minLength: 0)
                Button(L10n.tr("primer.enable")) { onChoice(true) }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
            }
        }
        .padding(18)
        .frame(maxWidth: 420)
        .background(.regularMaterial, in: .rect(cornerRadius: 26))
        .shadow(color: .black.opacity(0.15), radius: 20, y: 8)
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }
}

/// Tylko w Debug: `-debugDate rrrr-MM-dd` przesuwa „dziś” (zrzuty ekranu i testy wyglądu).
enum DebugClock {
    static func now(_ date: Date) -> Date {
        #if DEBUG
        if let text = UserDefaults.standard.string(forKey: "debugDate") {
            let parts = text.split(separator: "-").compactMap { Int($0) }
            if parts.count == 3, let day = TradingSundays.makeDate(parts[0], parts[1], parts[2]) {
                return day.addingTimeInterval(10 * 3600)
            }
        }
        #endif
        return date
    }

    /// Tylko w Debug: `-debugOrientation landscape` obraca okno (zrzuty ekranu w poziomie).
    static func applyOrientation() {
        #if DEBUG
        guard UserDefaults.standard.string(forKey: "debugOrientation") == "landscape" else { return }
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            scene.requestGeometryUpdate(.iOS(interfaceOrientations: .landscapeRight)) { _ in }
        }
        #endif
    }
}

struct StatusScreen: View {
    let status: SundayStatus
    /// Kod języka – zmiana wymusza odświeżenie tekstów.
    let languageCode: String
    @Binding var appearance: AppearanceMode
    @Binding var language: AppLanguage

    @Environment(\.colorScheme) private var colorScheme
    @State private var showSettings = false

    /// Dwie kolumny, gdy okno ma co najmniej 600 pt szerokości (iPad, rozłożony iPhone Duo)
    /// albo jest poziome i ma co najmniej 520 pt (iPhone i zewnętrzny ekran Duo w poziomie).
    static func usesWideLayout(_ size: CGSize) -> Bool {
        size.width >= 600 || (size.width >= 520 && size.width > size.height)
    }

    private var isDark: Bool { colorScheme == .dark }
    private var fg: Color { Theme.foreground(isTrading: status.isTrading, dark: isDark) }

    var body: some View {
        ZStack {
            Theme.background(isTrading: status.isTrading, dark: isDark)
                .ignoresSafeArea()

            // Układ zależy wyłącznie od przestrzeni dostępnej w oknie (nie od urządzenia ani orientacji),
            // więc reaguje na składanie/rozkładanie iPhone Duo, Split View i obrót.
            GeometryReader { proxy in
                if Self.usesWideLayout(proxy.size) {
                    wideLayout(size: proxy.size)
                } else {
                    statusColumn(allowLarge: false)
                        .padding(.horizontal, 16)
                        .padding(.top, 48)
                        .padding(.bottom, 8)
                }
            }
            .foregroundStyle(fg)
        }
        .overlay(alignment: .topTrailing) { settingsButton }
        .animation(.easeInOut(duration: 0.3), value: isDark)
        .task(id: status.isTrading) {
            AppIconManager.update(isTrading: status.isTrading)
        }
        #if DEBUG
        .task {
            // Tylko w Debug: `-debugShowSettings YES` otwiera pop-up ustawień (zrzuty ekranu).
            guard UserDefaults.standard.bool(forKey: "debugShowSettings") else { return }
            try? await Task.sleep(for: .seconds(0.8))
            showSettings = true
        }
        #endif
    }

    // MARK: Układy

    /// Po lewej lista niedziel handlowych, po prawej status najbliższej niedzieli.
    private func wideLayout(size: CGSize) -> some View {
        let listWidth = min(max(size.width * 0.4, 250), 440)
        let columnWidth = size.width - listWidth - 56
        return HStack(spacing: 24) {
            TradingSundayList(status: status, languageCode: languageCode, foreground: fg)
                .frame(width: listWidth)
            statusColumn(allowLarge: columnWidth >= 520 && size.height >= 700)
                .padding(.top, 40)
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    /// Kolumna statusu: pełna wersja albo kompaktowa, gdy brakuje wysokości (np. iPhone poziomo).
    private func statusColumn(allowLarge: Bool) -> some View {
        ViewThatFits(in: .vertical) {
            if allowLarge {
                StatusColumn(status: status, languageCode: languageCode, foreground: fg, metrics: .large)
            }
            StatusColumn(status: status, languageCode: languageCode, foreground: fg, metrics: .regular)
            StatusColumn(status: status, languageCode: languageCode, foreground: fg, metrics: .compact)
        }
    }

    // Mały przycisk ustawień w prawym górnym rogu.
    private var settingsButton: some View {
        Button {
            showSettings = true
        } label: {
            Image(systemName: "gearshape.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(fg)
                .frame(width: 40, height: 40)
                .background(fg.opacity(0.12), in: Circle())
        }
        .accessibilityLabel(L10n.tr("settings"))
        .padding(.trailing, 20)
        .padding(.top, 8)
        .popover(isPresented: $showSettings, arrowEdge: .top) {
            SettingsPopover(mode: $appearance, language: $language)
                .presentationCompactAdaptation(.popover)
                .presentationBackground(.ultraThinMaterial)
        }
    }
}

// MARK: - Kolumna statusu

struct StatusMetrics {
    var dateSize: CGFloat
    var iconSize: CGFloat
    var iconPadding: (top: CGFloat, bottom: CGFloat)
    var titleSize: CGFloat
    var cardPadding: CGFloat
    var nextDateFont: Font

    static let regular = StatusMetrics(dateSize: 44, iconSize: 72, iconPadding: (40, 16), titleSize: 48,
                                       cardPadding: 20, nextDateFont: .title.weight(.bold))
    static let large = StatusMetrics(dateSize: 60, iconSize: 100, iconPadding: (52, 22), titleSize: 68,
                                     cardPadding: 28, nextDateFont: .largeTitle.weight(.bold))
    static let compact = StatusMetrics(dateSize: 30, iconSize: 40, iconPadding: (10, 6), titleSize: 34,
                                       cardPadding: 10, nextDateFont: .title3.weight(.bold))
}

/// Najbliższa niedziela, jej status i następna niedziela handlowa.
struct StatusColumn: View {
    let status: SundayStatus
    let languageCode: String
    let foreground: Color
    let metrics: StatusMetrics

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)

            VStack(spacing: metrics.dateSize > 40 ? 10 : 4) {
                Text(L10n.tr(status.isToday ? "header.today" : "header.upcoming")
                    .uppercased(with: L10n.locale(for: languageCode)))
                    .font(.subheadline.weight(.semibold))
                    .tracking(2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .opacity(0.75)

                Text(SundayStatus.longDate(status.upcomingSunday, lang: languageCode))
                    .font(.system(size: metrics.dateSize, weight: .bold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                if !status.isToday {
                    Text(status.upcomingLabel)
                        .font(.headline)
                        .opacity(0.75)
                }
            }

            Image(systemName: Theme.symbol(isTrading: status.isTrading))
                .font(.system(size: metrics.iconSize, weight: .semibold))
                .padding(.top, metrics.iconPadding.top)
                .padding(.bottom, metrics.iconPadding.bottom)
                .accessibilityHidden(true)

            Text(status.statusTitle)
                .font(.system(size: metrics.titleSize, weight: .heavy, design: .rounded))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            Text(status.statusSubtitle)
                .font(.title3.weight(.medium))
                .opacity(0.85)
                .padding(.top, 4)

            Spacer(minLength: metrics.cardPadding)

            if let next = status.nextTrading, let days = status.daysToNextTrading {
                VStack(spacing: metrics.cardPadding > 12 ? 6 : 2) {
                    Text(L10n.tr("next.trading"))
                        .font(.subheadline.weight(.semibold))
                        .opacity(0.75)
                    Text(SundayStatus.longDate(next, lang: languageCode))
                        .font(metrics.nextDateFont)
                    Text(SundayStatus.daysText(days, lang: languageCode))
                        .font(.subheadline)
                        .opacity(0.75)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, metrics.cardPadding)
                .background(foreground.opacity(0.10), in: .rect(cornerRadius: 24))
                .padding(.horizontal, 8)
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: 560)
    }
}

// MARK: - Lista niedziel handlowych (układ szeroki)

struct TradingSundayList: View {
    let status: SundayStatus
    let languageCode: String
    let foreground: Color

    /// Niedziele handlowe od najbliższej niedzieli do końca przyszłego roku.
    private var sundays: [Date] {
        let cal = TradingSundays.calendar
        let lastYear = cal.component(.year, from: status.date) + 1
        return status.upcomingTradingSundays(limit: 30)
            .filter { cal.component(.year, from: $0) <= lastYear }
    }

    private var groupedByYear: [(year: Int, days: [Date])] {
        let cal = TradingSundays.calendar
        let groups = Dictionary(grouping: sundays) { cal.component(.year, from: $0) }
        return groups.keys.sorted().map { ($0, groups[$0] ?? []) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(L10n.tr("list.title"))
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
                // Omija przyciski okna w lewym górnym rogu (iPad w trybie okien).
                .containerCornerOffset(.leading, sizeToFit: true)
                .padding(.horizontal, 20)
                .padding(.top, 18)
                .padding(.bottom, 6)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(groupedByYear, id: \.year) { group in
                        Text(verbatim: String(group.year))
                            .font(.subheadline.weight(.semibold))
                            .opacity(0.6)
                            .padding(.horizontal, 20)
                            .padding(.top, 14)
                            .padding(.bottom, 4)
                        ForEach(group.days, id: \.self) { day in
                            row(day)
                        }
                    }
                }
                .padding(.bottom, 12)
            }
            .scrollIndicators(.hidden)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(foreground.opacity(0.10), in: .rect(cornerRadius: 24))
    }

    private func row(_ day: Date) -> some View {
        let isUpcoming = day == status.upcomingSunday
        return HStack(alignment: .firstTextBaseline) {
            Text(SundayStatus.longDate(day, lang: languageCode))
                .font(.title3.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .layoutPriority(1)
            Spacer(minLength: 8)
            Text(SundayStatus.daysText(TradingSundays.daysBetween(status.date, day), lang: languageCode))
                .font(.subheadline)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .opacity(0.8)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(isUpcoming ? foreground.opacity(0.14) : .clear, in: .rect(cornerRadius: 14))
        .padding(.horizontal, 8)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Zakaz handlu") {
    StatusScreen(status: SundayStatus(now: TradingSundays.makeDate(2026, 11, 25)!),
                 languageCode: "pl", appearance: .constant(.automatic), language: .constant(.automatic))
}

#Preview("Handlowa – ciemny") {
    StatusScreen(status: SundayStatus(now: TradingSundays.makeDate(2026, 12, 2)!),
                 languageCode: "pl", appearance: .constant(.dark), language: .constant(.automatic))
        .preferredColorScheme(.dark)
}

#Preview("Poziomo", traits: .landscapeLeft) {
    StatusScreen(status: SundayStatus(now: TradingSundays.makeDate(2026, 11, 25)!),
                 languageCode: "pl", appearance: .constant(.automatic), language: .constant(.automatic))
}
