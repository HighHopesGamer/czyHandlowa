import SwiftUI
import WidgetKit

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(AppearanceMode.storageKey, store: AppGroup.defaults) private var appearance: AppearanceMode = .automatic

    var body: some View {
        TimelineView(.everyMinute) { context in
            StatusScreen(status: SundayStatus(now: context.date), appearance: $appearance)
        }
        .onAppear { appearance.apply() }
        .onChange(of: appearance) { _, mode in
            mode.apply()
            WidgetCenter.shared.reloadAllTimelines()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                appearance.apply()
                AppIconManager.update(isTrading: SundayStatus().isTrading)
            }
        }
    }
}

struct StatusScreen: View {
    let status: SundayStatus
    @Binding var appearance: AppearanceMode

    @Environment(\.colorScheme) private var colorScheme
    @State private var showSettings = false

    private var isDark: Bool { colorScheme == .dark }
    private var fg: Color { Theme.foreground(isTrading: status.isTrading, dark: isDark) }

    var body: some View {
        ZStack {
            Theme.background(isTrading: status.isTrading, dark: isDark)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Najbliższa niedziela
                VStack(spacing: 10) {
                    Text(status.isToday ? "DZIŚ NIEDZIELA" : "NAJBLIŻSZA NIEDZIELA")
                        .font(.subheadline.weight(.semibold))
                        .tracking(2)
                        .opacity(0.75)

                    Text(SundayStatus.longDate(status.upcomingSunday))
                        .font(.system(size: 44, weight: .bold, design: .rounded))

                    if !status.isToday {
                        Text(status.upcomingLabel)
                            .font(.headline)
                            .opacity(0.75)
                    }
                }

                Image(systemName: Theme.symbol(isTrading: status.isTrading))
                    .font(.system(size: 72, weight: .semibold))
                    .padding(.top, 40)
                    .padding(.bottom, 16)
                    .accessibilityHidden(true)

                Text(status.statusTitle)
                    .font(.system(size: 48, weight: .heavy, design: .rounded))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)

                Text(status.statusSubtitle)
                    .font(.title3.weight(.medium))
                    .opacity(0.85)
                    .padding(.top, 4)

                Spacer()

                // Następna niedziela handlowa
                if let next = status.nextTrading, let days = status.daysToNextTrading {
                    VStack(spacing: 6) {
                        Text("Następna niedziela handlowa")
                            .font(.subheadline.weight(.semibold))
                            .opacity(0.75)
                        Text(SundayStatus.longDate(next))
                            .font(.title.weight(.bold))
                        Text(SundayStatus.daysText(days))
                            .font(.subheadline)
                            .opacity(0.75)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                    .background(fg.opacity(0.10), in: .rect(cornerRadius: 24))
                    .padding(.horizontal, 24)
                    .padding(.bottom, 16)
                }

                Link("Polityka prywatności", destination: AppLinks.privacyPolicy)
                    .font(.footnote)
                    .underline()
                    .opacity(0.7)
                    .padding(.bottom, 4)
            }
            .foregroundStyle(fg)
            .padding()
        }
        .overlay(alignment: .topTrailing) { settingsButton }
        .animation(.easeInOut(duration: 0.3), value: isDark)
        .task(id: status.isTrading) {
            AppIconManager.update(isTrading: status.isTrading)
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
        .accessibilityLabel("Ustawienia wyglądu")
        .padding(.trailing, 20)
        .padding(.top, 8)
        .popover(isPresented: $showSettings, arrowEdge: .top) {
            AppearancePopover(mode: $appearance)
                .presentationCompactAdaptation(.popover)
                .presentationBackground(.ultraThinMaterial)
        }
    }
}

#Preview("Zakaz handlu") {
    StatusScreen(status: SundayStatus(now: TradingSundays.makeDate(2026, 11, 25)!),
                 appearance: .constant(.automatic))
}

#Preview("Handlowa") {
    StatusScreen(status: SundayStatus(now: TradingSundays.makeDate(2026, 12, 2)!),
                 appearance: .constant(.automatic))
}

#Preview("Zakaz handlu – ciemny") {
    StatusScreen(status: SundayStatus(now: TradingSundays.makeDate(2026, 11, 25)!),
                 appearance: .constant(.dark))
        .preferredColorScheme(.dark)
}

#Preview("Handlowa – ciemny") {
    StatusScreen(status: SundayStatus(now: TradingSundays.makeDate(2026, 12, 2)!),
                 appearance: .constant(.dark))
        .preferredColorScheme(.dark)
}
