import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Przełącza ikonę aplikacji: "AppIcon" (zielona, domyślna, widoczna w App Store) lub "AppIconRed".
/// iOS pozwala zmienić ikonę tylko, gdy aplikacja jest otwarta – system pokazuje
/// wtedy krótki komunikat o zmianie ikony.
enum AppIconManager {
    static let redIconName = "AppIconRed"

    static func update(isTrading: Bool) {
        #if canImport(UIKit) && !os(watchOS)
        let app = UIApplication.shared
        guard app.supportsAlternateIcons, app.applicationState == .active else { return }
        let desired: String? = isTrading ? nil : redIconName
        guard app.alternateIconName != desired else { return }
        app.setAlternateIconName(desired) { error in
            if let error { print("Nie udało się zmienić ikony: \(error.localizedDescription)") }
        }
        #endif
    }
}
