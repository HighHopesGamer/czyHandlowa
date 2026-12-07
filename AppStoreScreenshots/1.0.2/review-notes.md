# czy handlowa 1.0.2 – recenzja i wydanie

## Notes dla recenzenta (App Review Information → Notes)

```
Thank you for reviewing czy handlowa 1.0.2.

WHAT'S NEW
1. Languages: the app is now available in Polish (default), English, German, Czech, Slovak and Ukrainian. By default it follows the device language (falls back to Polish); the language can also be changed in the app.
2. iPad, iPhone Duo and landscape: the layout adapts to the available window size. In landscape, on iPad and on an unfolded iPhone Duo, a list of upcoming trading Sundays appears on the left and the status of the coming Sunday on the right. An extra large widget is available on iPad.
3. The privacy policy link moved from the main screen to the settings pop-up (gear icon, top right).
4. Saturday reminder: an optional LOCAL notification every Saturday at 10:00 telling whether shops in Poland are open the next day. Notifications are scheduled on the device with UNCalendarNotificationTrigger – no server, no push tokens, no data collected (App Privacy: Data Not Collected is unchanged).

HOW TO TEST
- The app does not show a permission prompt on launch: it requests provisional authorization, so Saturday reminders are delivered quietly to Notification Center and iOS itself asks whether to keep them. Turning the "Saturday reminders" switch off and on in the settings pop-up shows the standard system permission prompt.
- Tap the gear icon (top right): Appearance (Automatic / Light / Dark), Language (menu), Saturday reminders (switch), Privacy Policy (opens Safari).
- Change the language to e.g. English or Deutsch – all texts, dates and the widget update immediately.
- Rotate the device to landscape (or use an iPad) to see the two-column layout with the list of trading Sundays.
- The home screen widget is available in small, medium, large and (on iPad) extra large sizes.

The app works fully offline, has no accounts, no ads and no tracking. A screen recording from a physical device is attached.
```

## Nagranie ekranu (fizyczny iPhone) – scenariusz, ok. 60–90 s

Przy wersji 1.0 Apple prosiło o nagranie z fizycznego urządzenia – dołącz nowe w polu „Attachment”.

1. Ekran główny iPhone'a z widgetem „czy handlowa” (średni lub duży). Przed nagraniem: *Ustawienia → Centrum sterowania → Nagrywanie ekranu*. Usuń aplikację i zainstaluj build z TestFlight albo z Xcode, żeby zgoda na powiadomienia była „od zera”.
2. Uruchom aplikację: widać status niedzieli (bez żadnego pytania o powiadomienia).
3. Stuknij zębatkę: pokaż Wygląd (przełącz na Ciemny i z powrotem na Automatyczny).
4. W menu Język wybierz **English** – teksty zmieniają się od razu. Potem **Deutsch**, na koniec wróć do **Automatyczny**.
5. Pokaż przełącznik „Powiadomienia w sobotę”: wyłącz i włącz – pojawi się systemowa prośba → **Pozwól**.
6. Stuknij **Polityka prywatności** – otwiera się Safari, wróć do aplikacji.
7. Obróć telefon do poziomu: lista niedziel handlowych po lewej, status po prawej; przewiń listę. Wróć do pionu.
8. Wyjdź na ekran główny i pokaż widget (najlepiej po zmianie języka na English – widget też jest po angielsku).

## Zrzuty ekranu

| Pole w App Store Connect | Folder | Rozmiar |
|---|---|---|
| iPhone 6.9" / Dynamic Island (1206 × 2622) | `iPhone/<język>/` | 1206 × 2622, poziom 2622 × 1206 |
| iPad 13" | `iPad-13/<język>/` | 2064 × 2752, poziom 2752 × 2064 |
| iPhone Duo – ekran zewnętrzny | `iPhone-Duo/outer/<język>/` | 1398 × 2034 |
| iPhone Duo – ekran wewnętrzny (rozłożony) | `iPhone-Duo/inner/<język>/` | 2007 × 2853 |

Każdy język:
- iPhone: `01_handlowa`, `02_widget_duzy`, `03_widget_maly` (galeria dodawania widgetów), `04_zakaz`, `05_ciemny`, `06_poziomo`, `07_ustawienia`,
- iPad: `01_pion_jasny`, `02_pion_ciemny`, `03_ustawienia`, `04_poziom_jasny`, `05_poziom_ciemny`,
- iPhone Duo (zewnętrzny i wewnętrzny): `01_handlowa`, `02_zakaz`, `03_ciemny`.

Jeśli App Store Connect nie ma jeszcze pola na zrzuty iPhone Duo, pomiń je – pliki zostają na później.

## Archiwizacja i wysyłka (Xcode)

0. **Przed archiwizacją** usuń testowe powiadomienie „za 1 minutę” (blok `#if DEBUG` w `czyHandlowa/SaturdayReminder.swift`) – zrobi to Claude po Twoim teście na iPhonie.
1. Xcode → schemat **czyHandlowa**, cel **Any iOS Device (arm64)**.
2. **Product → Archive**. Po zakończeniu otworzy się Organizer.
3. **Distribute App → App Store Connect → Upload** → zostaw domyślne opcje (automatyczne podpisywanie) → **Upload**.
4. Po kilku–kilkunastu minutach build **1.0.2 (5)** pojawi się w App Store Connect (zakładka TestFlight). Zgodność z eksportem: aplikacja ma `ITSAppUsesNonExemptEncryption = NO`, więc pytanie nie powinno się pojawić.

Alternatywnie z terminala (Claude może to zrobić za Ciebie):
`xcodebuild archive` + `xcodebuild -exportArchive -exportOptionsPlist ExportOptions.plist -allowProvisioningUpdates`.

## App Store Connect – krok po kroku

1. **Aplikacje → czy handlowa → (+) przy „iOS App” → wersja `1.0.2`**.
2. **App Information** (lewa kolumna) → u góry po prawej menu języka **→ Add Language**: English (U.S. lub U.K.), German, Czech, Slovak, Ukrainian. Dla każdego języka wpisz **Nazwę** i **Podtytuł** z `metadata.md`. Kategorie i Privacy bez zmian.
3. Strona wersji **1.0.2**: w każdym języku (przełącznik języka u góry po prawej) wklej: Promotional Text, Description, Keywords, What's New, Support URL (`https://highhopesgamer.github.io/czyHandlowa/support.html`), Marketing URL.
4. **Zrzuty**: w każdym języku sekcja „iPhone” (6.9"/Dynamic Island) – przeciągnij pliki z `iPhone/<język>/`; sekcja „iPad” 13" – pliki z `iPad-13/<język>/`; jeśli jest sekcja iPhone Duo – pliki z `iPhone-Duo/outer/` i `iPhone-Duo/inner/`. Języki bez zrzutów przejmą zrzuty z języka głównego (polskiego).
5. **Build**: „Add Build” → wybierz **1.0.2 (5)**.
6. **App Review Information**: wklej Notes z góry tego pliku, dołącz nagranie ekranu (Attachment). Konto testowe niepotrzebne (odznacz „Sign-in required”).
7. **Version Release**: wybierz automatyczne lub ręczne wydanie.
8. **Add for Review → Submit to App Review**.
9. Po wysłaniu Claude oznaczy commit tagiem `v1.0.2` i wypchnie tag.
