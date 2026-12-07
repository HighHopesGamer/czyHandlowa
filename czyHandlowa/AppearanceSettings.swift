import SwiftUI
import UserNotifications
#if canImport(UIKit)
import UIKit
#endif

extension AppearanceMode {
    #if canImport(UIKit)
    var interfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .automatic: return .unspecified
        case .light: return .light
        case .dark: return .dark
        }
    }

    /// Ustawia tryb dla całych okien aplikacji (także pasek statusu i pop-upy).
    /// Działa niezawodnie również przy powrocie do trybu automatycznego.
    func apply() {
        for scene in UIApplication.shared.connectedScenes {
            guard let windowScene = scene as? UIWindowScene else { continue }
            for window in windowScene.windows {
                window.overrideUserInterfaceStyle = interfaceStyle
            }
        }
    }
    #else
    func apply() {}
    #endif
}

/// Mały, półprzezroczysty pop-up ustawień pod zębatką: wygląd, język, powiadomienia, polityka prywatności.
struct SettingsPopover: View {
    @Binding var mode: AppearanceMode
    @Binding var language: AppLanguage

    @AppStorage(SaturdayReminder.enabledKey, store: AppGroup.defaults) private var notificationsEnabled = true
    @State private var authorization: UNAuthorizationStatus = .notDetermined
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase

    private var notificationsDenied: Bool { authorization == .denied }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            sectionHeader(L10n.tr("appearance"))

            ForEach(AppearanceMode.allCases) { option in
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) { mode = option }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: option.symbol)
                            .frame(width: 22)
                        Text(option.title)
                        Spacer(minLength: 16)
                        if option == mode {
                            Image(systemName: "checkmark")
                                .font(.footnote.weight(.bold))
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .contentShape(.rect)
                    .background(option == mode ? Color.primary.opacity(0.08) : .clear,
                                in: .rect(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(option == mode ? .isSelected : [])
            }

            sectionHeader(L10n.tr("language"))
                .padding(.top, 6)

            HStack(spacing: 4) {
                Image(systemName: "globe")
                    .frame(width: 22)
                    .padding(.leading, 12)
                    .accessibilityHidden(true)
                Picker(selection: $language) {
                    ForEach(AppLanguage.allCases) { option in
                        Text(option.displayName).tag(option)
                    }
                } label: {
                    Text(L10n.tr("language"))
                }
                .pickerStyle(.menu)
                .tint(.primary)
                .labelsHidden()
                Spacer(minLength: 0)
            }
            .background(Color.primary.opacity(0.06), in: .rect(cornerRadius: 10))

            notificationsSection
                .padding(.top, 10)

            Divider()
                .padding(.vertical, 6)

            Link(destination: AppLinks.privacyPolicy) {
                HStack(spacing: 12) {
                    Image(systemName: "hand.raised.fill")
                        .frame(width: 22)
                    Text(L10n.tr("privacy"))
                    Spacer(minLength: 8)
                    Image(systemName: "arrow.up.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .padding(8)
        .frame(width: 304)
        .task { authorization = await NotificationScheduler.authorizationStatus() }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { authorization = await NotificationScheduler.authorizationStatus() }
        }
    }

    // MARK: Powiadomienia

    private var notificationsBinding: Binding<Bool> {
        Binding {
            notificationsEnabled && !notificationsDenied
        } set: { isOn in
            if isOn && notificationsDenied {
                openNotificationSettings()
                return
            }
            notificationsEnabled = isOn
            Task {
                if isOn && (authorization == .notDetermined || authorization == .provisional) {
                    await NotificationScheduler.requestAuthorization()
                } else {
                    await NotificationScheduler.reschedule()
                }
                authorization = await NotificationScheduler.authorizationStatus()
            }
        }
    }

    private var notificationsSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Toggle(isOn: notificationsBinding) {
                HStack(spacing: 12) {
                    Image(systemName: "bell.fill")
                        .frame(width: 22)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(L10n.tr("notifications.toggle"))
                        Text(L10n.tr("notifications.caption", SundayStatus.notificationTime()))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .tint(.green)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)

            if notificationsDenied {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.tr("notifications.denied"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button(L10n.tr("notifications.openSettings"), action: openNotificationSettings)
                        .font(.caption.weight(.semibold))
                }
                .padding(.leading, 46)
                .padding(.trailing, 12)
                .padding(.bottom, 4)
            }
        }
    }

    private func openNotificationSettings() {
        #if canImport(UIKit)
        if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
            openURL(url)
        }
        #endif
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 12)
            .padding(.top, 4)
            .padding(.bottom, 2)
    }
}
