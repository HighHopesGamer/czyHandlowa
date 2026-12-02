import SwiftUI

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TimelineView(.everyMinute) { context in
            StatusScreen(status: SundayStatus(now: context.date))
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                AppIconManager.update(isTrading: SundayStatus().isTrading)
            }
        }
    }
}

struct StatusScreen: View {
    let status: SundayStatus

    private var fg: Color { Theme.foreground(isTrading: status.isTrading) }

    var body: some View {
        ZStack {
            Theme.background(isTrading: status.isTrading)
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
        .task(id: status.isTrading) {
            AppIconManager.update(isTrading: status.isTrading)
        }
    }
}

#Preview("Zakaz handlu") {
    StatusScreen(status: SundayStatus(now: TradingSundays.makeDate(2026, 11, 25)!))
}

#Preview("Handlowa") {
    StatusScreen(status: SundayStatus(now: TradingSundays.makeDate(2026, 12, 2)!))
}
