import SwiftUI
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

/// Mały, półprzezroczysty pop-up z wyborem trybu wyglądu.
struct AppearancePopover: View {
    @Binding var mode: AppearanceMode

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Wygląd")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.top, 4)
                .padding(.bottom, 2)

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
        }
        .padding(8)
        .frame(width: 230)
    }
}
