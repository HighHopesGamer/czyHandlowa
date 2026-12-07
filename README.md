# czy handlowa

Prosta aplikacja na iPhone'a i iPada, która odpowiada na jedno pytanie: **czy najbliższa niedziela w Polsce jest handlowa?**

Po otwarciu aplikacja pokazuje status najbliższej niedzieli i datę następnej niedzieli handlowej. Kolor tła od razu podpowiada odpowiedź: pastelowa zieleń oznacza, że sklepy będą otwarte, a głęboka czerwień, że obowiązuje zakaz handlu.

## Funkcje

- **Status najbliższej niedzieli.** Data, „Handlowa” albo „Zakaz handlu” oraz liczba dni do tej niedzieli.
- **Następna niedziela handlowa.** Data i informacja, za ile dni wypada.
- **Kolorowe tło.** Zielone przy niedzieli handlowej, czerwone przy zakazie.
- **Zmieniająca się ikona.** Aplikacja przełącza ikonę na zieloną (torba z ptaszkiem) lub czerwoną (torba z krzyżykiem) zależnie od statusu.
- **Widget na ekran główny** w czterech rozmiarach:
  - mały: status najbliższej niedzieli,
  - średni: status i następna niedziela handlowa,
  - duży: status i lista pięciu najbliższych niedziel handlowych,
  - bardzo duży (iPad): status i lista dziesięciu niedziel w dwóch kolumnach.
- **Sześć języków** (od 1.0.2): polski (domyślny), angielski, niemiecki, czeski, słowacki i ukraiński. „Automatyczny” = język telefonu, jeśli jest obsługiwany, w przeciwnym razie polski. Wybór w pop-upie ustawień działa od razu, także w widgecie, powiadomieniach i nazwach miesięcy.
- **iPad, iPhone Duo i tryb poziomy** (od 1.0.2): gdy okno ma co najmniej 600 pt szerokości, po lewej pojawia się przewijana lista niedziel handlowych do końca przyszłego roku, a po prawej status. Układ zależy tylko od dostępnej przestrzeni, więc reaguje na obrót, Split View i składanie iPhone Duo.
- **Powiadomienie w sobotę o 10:00** (od 1.0.2): lokalne powiadomienie z jednym z 10 wariantów treści, zależnie od tego, czy jutro sklepy są otwarte. Planowane na 12 sobót naprzód (bez serwera), odnawiane przy każdym otwarciu aplikacji, zmianie języka i przełącznika.
- **Tryb ciemny.** Ciemna zieleń i ciemna czerwień w aplikacji i widgecie.
- **Ustawienia pod zębatką** w prawym górnym rogu: Wygląd (Automatyczny / Jasny / Ciemny), Język, Powiadomienia w sobotę i link do polityki prywatności. Wybory są zapamiętane i współdzielone z widgetem (App Group).
- **Działa całkowicie offline.** Nie wymaga internetu ani zewnętrznego API.

## Jak liczone są niedziele handlowe

Nie istnieje oficjalne publiczne API z listą niedziel handlowych, dlatego aplikacja wylicza je sama na podstawie art. 7 ustawy z dnia 10 stycznia 2018 r. o ograniczeniu handlu w niedziele i święta oraz w niektóre inne dni (stan prawny od 2025 r.). Niedzielami handlowymi są:

1. trzy kolejne niedziele poprzedzające Wigilię Bożego Narodzenia,
2. niedziela bezpośrednio poprzedzająca Wielkanoc,
3. ostatnia niedziela stycznia, kwietnia, czerwca i sierpnia, chyba że przypada w niej święto (art. 7 ust. 2), np. gdy Wielkanoc wypada w ostatnią niedzielę kwietnia.

Data Wielkanocy jest wyznaczana algorytmem Meeusa/Jonesa/Butchera. Wyniki zgadzają się z oficjalnymi listami:

| Rok  | Niedziele handlowe |
|------|--------------------|
| 2026 | 25.01, 29.03, 26.04, 28.06, 30.08, 6.12, 13.12, 20.12 |
| 2027 | 31.01, 21.03, 25.04, 27.06, 29.08, 5.12, 12.12, 19.12 |

### Gdy przepisy się zmienią

- **Jednorazowy wyjątek** (np. dodatkowa niedziela handlowa wprowadzona specjalną ustawą): dopisz datę do słownika `overrides` w `Shared/TradingSundays.swift`, np. `"2026-12-27": true`.
- **Trwała zmiana zasad:** popraw reguły w funkcji `tradingSundays(in:)` w tym samym pliku.

## Wymagania

- iPhone lub iPad z iOS 26.0 lub nowszym (pion i poziom)
- Xcode 27

## Strony aplikacji

Folder `docs/` zawiera strony publikowane przez GitHub Pages, wymagane przez App Store:

- [Polityka prywatności](https://highhopesgamer.github.io/czyHandlowa/privacy.html) – link jest też w pop-upie ustawień
- [Wsparcie](https://highhopesgamer.github.io/czyHandlowa/support.html)

## Uruchomienie

1. Sklonuj repozytorium i otwórz `czyHandlowa.xcodeproj`.
2. W **Signing & Capabilities** wybierz swój Team (Apple ID). Wystarczy darmowe konto.
   Jeśli budujesz projekt na własnym koncie, zmień też identyfikatory `com.bartoszholecko.czyhandlowa` (aplikacja) i `com.bartoszholecko.czyhandlowa.widget` (widget) na własne. Identyfikator widgetu musi zaczynać się od identyfikatora aplikacji.
3. Wybierz schemat **czyHandlowa** i symulator albo podłączonego iPhone'a.
4. Uruchom aplikację (⌘R). Testy jednostkowe (Swift Testing): ⌘U albo
   `xcodebuild -project czyHandlowa.xcodeproj -scheme czyHandlowa -destination 'platform=iOS Simulator,name=iPhone 18 Pro Max' test`.

W buildzie Debug są parametry startowe pomocne przy zrzutach ekranu: `-debugDate 2026-11-25` (udawana data), `-debugOrientation landscape`, `-debugShowSettings YES`, `-noPrimer YES` (bez karty o powiadomieniach).

Na fizycznym iPhonie trzeba włączyć Tryb dewelopera (*Ustawienia → Prywatność i ochrona → Tryb dewelopera*). Przy darmowym koncie aplikacja działa przez 7 dni, potem trzeba ją wgrać ponownie.

## Struktura projektu

```
czyHandlowa/
├── czyHandlowa/              # aplikacja
│   ├── MyApp.swift           # punkt wejścia
│   ├── ContentView.swift     # główny ekran
│   ├── AppIconManager.swift  # przełączanie ikony czerwona/zielona
│   ├── AppLinks.swift        # adresy polityki prywatności i wsparcia
│   ├── AppearanceSettings.swift # pop-up ustawień: wygląd, język, powiadomienia, polityka
│   ├── SaturdayReminder.swift   # plan i planowanie sobotnich powiadomień
│   └── Assets.xcassets       # ikony AppIcon (zielona, domyślna) i AppIconRed (czerwona)
├── czyHandlowaWidget/        # widget na ekran główny
│   ├── czyHandlowaWidget.swift
│   └── czyHandlowaWidgetBundle.swift
├── Shared/                   # kod wspólny dla aplikacji i widgetu
│   ├── TradingSundays.swift  # reguły i wyliczanie niedziel handlowych
│   ├── AppearanceMode.swift  # tryb wyglądu i wspólne ustawienia (App Group)
│   ├── AppLanguage.swift     # wybór języka i tłumaczenia (L10n)
│   ├── Localizable.xcstrings # String Catalog: pl, en, de, cs, sk, uk
│   └── Theme.swift           # kolory i symbole
├── czyHandlowaTests/         # testy jednostkowe (reguły, języki, powiadomienia)
├── AppStoreScreenshots/      # zrzuty i teksty do App Store (poza aplikacją)
└── docs/                     # strony WWW: polityka prywatności, wsparcie
```

## Ograniczenia

- **Zmiana ikony** jest możliwa tylko wtedy, gdy aplikacja jest otwarta. iOS za każdym razem pokazuje krótki komunikat o zmianie ikony. Po zmianie statusu ikona zaktualizuje się przy następnym otwarciu aplikacji. Widget odświeża się samodzielnie o północy.
- Aplikacja informuje o ogólnym zakazie handlu. Część sklepów (np. małe sklepy prowadzone przez właściciela, stacje paliw, apteki) może być otwarta także w niedziele niehandlowe.
