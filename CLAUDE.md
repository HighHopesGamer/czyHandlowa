# CLAUDE.md – czy handlowa (iOS)

Rozmawiaj z użytkownikiem (Bartosz) **po polsku**. Kod i nazwy w kodzie mogą być po angielsku.

## O aplikacji

„czy handlowa” pokazuje, czy najbliższa niedziela w Polsce jest handlowa (zielone tło, sklepy otwarte) czy obowiązuje zakaz handlu (czerwone tło), oraz kiedy jest następna niedziela handlowa. Ma widget (mały/średni/duży), ikonę zmieniającą kolor wg statusu, tryb jasny/ciemny. Działa całkowicie offline, nie zbiera żadnych danych.

## Gdzie co jest

- Repozytorium (katalog roboczy): `~/Documents/xcode Projects/czyHandlowa`
- GitHub: `HighHopesGamer/czyHandlowa` (publiczne), gałąź `main`. GitHub Pages z folderu `/docs`: `https://highhopesgamer.github.io/czyHandlowa/` (polityka prywatności i wsparcie – ich adresy są wpisane w App Store Connect, **nie zmieniaj nazw plików**).
- Projekt Xcode 27, nowy format: `czyHandlowa.xcodeproj/project.xcproj` (JSON-owy, foldery synchronizowane – nowe pliki w folderach `czyHandlowa/`, `czyHandlowaWidget/`, `Shared/` dołączają się same).
- Targety: `czyHandlowa` (aplikacja), `czyHandlowaWidgetExtension` (widget). Folder `Shared/` należy do obu.
- Bundle ID: `com.bartoszholecko.czyhandlowa`, `com.bartoszholecko.czyhandlowa.widget`. App Group: `group.com.bartoszholecko.czyhandlowa` (pliki `*.entitlements` w katalogu głównym).
- Team: płatne konto Apple Developer użytkownika (`DEVELOPMENT_TEAM` ustawiony w projekcie). **Nie zmieniaj podpisywania ani Teamu bez pytania.**

### Pliki

- `Shared/TradingSundays.swift` – reguły niedziel handlowych (art. 7 ustawy z 10.01.2018, stan od 2025) i `SundayStatus` (teksty, formatowanie dat). Reguły są poprawne i zweryfikowane z oficjalnymi listami 2026/2027 – nie zmieniaj logiki bez potrzeby.
- `Shared/Theme.swift` – kolory jasne/ciemne (pastelowe), `Shared/AppearanceMode.swift` – tryb wyglądu + `AppGroup.defaults`.
- `czyHandlowa/ContentView.swift` – ekran główny (`StatusScreen`), zębatka w prawym górnym rogu.
- `czyHandlowa/AppearanceSettings.swift` – pop-up ustawień (`AppearancePopover`) i `AppearanceMode.apply()` (`window.overrideUserInterfaceStyle`).
- `czyHandlowa/AppIconManager.swift` – ikona zielona (domyślna `AppIcon`) / czerwona (`AppIconRed`).
- `czyHandlowa/AppLinks.swift` – adresy polityki prywatności i wsparcia.
- `czyHandlowaWidget/czyHandlowaWidget.swift` – widget, duży rozmiar pokazuje listę 5 najbliższych niedziel handlowych.
- `docs/` – strony WWW, `README.md` – opis po polsku.

### Stan

- Wersja w projekcie: **1.0.1 (build 2)**, commit `548dd15`, tag `v1.0` istnieje, tagu `v1.0.1` jeszcze nie ma.
- Ten plik (`CLAUDE.md`) nie jest jeszcze w repozytorium – dołącz go do pierwszego commita.
- Przed zmianami w `project.xcproj` poproś użytkownika o zamknięcie projektu w Xcode (otwarty Xcode może nadpisać zmiany w pliku projektu); do podglądu może go otworzyć ponownie po Twoich zmianach.
- Zanim zaczniesz wydawać 1.0.2, zapytaj użytkownika o status 1.0.1 w App Store Connect (czy jest już w sklepie). Jeśli tak – oznacz commit `548dd15` tagiem `v1.0.1`.

## Standard użytkownika (obowiązuje zawsze)

- Gustowne, pastelowe kolory w trybie jasnym i ciemnym, także w widgetach.
- Ustawienia w małym, półprzezroczystym pop-upie pod zębatką (prawy górny róg), wybory zapamiętane na stałe, współdzielone z widgetem przez App Group.
- Bez reklam, bez kont, bez zbierania danych, offline.
- Po każdym działającym etapie **commit** (krótki opis po polsku) i push na GitHub.
- Numeracja wersji: `1.0.2`, nie „1.02”; każdy build podbija `CURRENT_PROJECT_VERSION` (w obu targetach).

---

## Wersja 1.0.2 – zakres

Ustaw `MARKETING_VERSION = 1.0.2` i `CURRENT_PROJECT_VERSION = 3` w obu targetach.

### 1. Języki: polski (domyślny), angielski, niemiecki, czeski, słowacki, ukraiński

- **String Catalog** (`Localizable.xcstrings`) dla aplikacji i widgetu (osobne katalogi w obu targetach lub wspólny w `Shared/`, ale tak, żeby widget też miał tłumaczenia). Języki: `pl`, `en`, `de`, `cs`, `sk`, `uk`.
- Ustaw region deweloperski projektu na **polski** (`"development": "pl"` w `project.xcproj` oraz `CFBundleDevelopmentRegion` = `pl`), żeby przy nieobsługiwanym języku telefonu aplikacja była po polsku, a nie po angielsku.
- **Domyślnie: Automatyczny** = język telefonu, jeśli jest jednym z sześciu; w przeciwnym razie polski.
- **Wybór w pop-upie ustawień** jako rozwijane menu (`Picker` w stylu `.menu`) pod wyborem wyglądu: „Automatyczny (język telefonu)”, Polski, English, Deutsch, Čeština, Slovenčina, Українська (nazwy języków zawsze w ich własnym języku).
- Wybór zapisany w **App Group** (jak tryb wyglądu) i respektowany przez: wszystkie teksty aplikacji, **widget**, **powiadomienia**, nazwy dni i miesięcy w datach (`DateFormatter`/`FormatStyle` z właściwym `Locale` – dziś są na sztywno `pl_PL` w `SundayStatus`), odmianę liczebników („za 1 dzień / 2 dni / 5 dni” – użyj pluralizacji z String Catalog, każdy język ma inne reguły; ukraiński, czeski, słowacki i polski mają formy few/many).
- Zmiana języka w aplikacji działa **od razu**, bez restartu (np. własny helper ładujący tłumaczenia z `.lproj` wybranego języka + `.environment(\.locale, …)` dla formatowania). Po zmianie: `WidgetCenter.shared.reloadAllTimelines()` i ponowne zaplanowanie powiadomień.
- Tłumaczenia mają być naturalne, nie dosłowne. Treść zawsze dotyczy **polskich** przepisów – w językach obcych zaznacz to tam, gdzie trzeba (np. EN „Sunday trading in Poland”). Na koniec wypisz użytkownikowi tłumaczenia, które warto dać do sprawdzenia native speakerowi.
- Nazwa pod ikoną pozostaje „czy handlowa” we wszystkich językach.

### 2. iPad, iPhone Duo i tryb poziomy na wszystkich urządzeniach

- `TARGETED_DEVICE_FAMILY = "1,2"` (aplikacja i widget). `SUPPORTED_PLATFORMS` bez zmian (`iphoneos iphonesimulator`).
- Orientacje: iPhone – pion + oba poziome (`UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight`), iPad – wszystkie cztery.
- **Układ adaptacyjny wg size classes i dostępnej przestrzeni** (`@Environment(\.horizontalSizeClass)`, `verticalSizeClass`, `ViewThatFits`/`GeometryReader` kontenera). **Nie używaj** `UIScreen.main`, `UIDevice.current.userInterfaceIdiom` ani orientacji urządzenia do wyboru układu – na iPhone Duo okno aplikacji zmienia rozmiar przy składaniu/rozkładaniu bez restartu aplikacji, a na zewnętrznym ekranie Duo ma te same size classes co zwykły iPhone.
- **Układ szeroki** (poziomo na iPhonie, iPad, rozłożony iPhone Duo – tj. gdy jest miejsce na dwie kolumny):
  - **po prawej**: obecna treść ekranu – najbliższa niedziela, status, następna niedziela handlowa,
  - **po lewej**: lista kolejnych niedziel handlowych, tak jak w dużym widgecie (data + „za X dni”), przewijana, z kilkunastoma pozycjami (np. do końca przyszłego roku),
  - ten sam styl, kolory i tło co dziś; zachowaj marginesy bezpieczne (safe areas, w tym asymetryczne na Duo).
- **Układ wąski** (pion na iPhonie, złożony Duo): jak dziś. Rozważ (i zapytaj użytkownika) mały przycisk/rozwinięcie z listą niedziel także w pionie.
- Widget na iPadzie: dodaj rozmiar `.systemExtraLarge` z dłuższą listą niedziel (opcjonalnie – zapytaj).
- Przetestuj w symulatorach: iPhone 18 Pro Max (pion i poziom), iPad (np. iPad Pro 13-inch (M5), pion i poziom, Split View), **iPhone Duo** (złożony, rozłożony, obrót – sterowanie w Device Hub w Xcode 27.1+).

### 3. Polityka prywatności w pop-upie ustawień

- Usuń link „Polityka prywatności” z ekranu głównego.
- Pop-up ustawień, od góry: **Wygląd** (Automatyczny / Jasny / Ciemny) → **Język** (rozwijane menu) → **Powiadomienia** (przełącznik, patrz pkt 4) → separator → na samym dole link **Polityka prywatności** (otwiera Safari; tekst przetłumaczony).
- Pop-up ma pozostać mały i półprzezroczysty; na iPadzie wyświetla się jako zwykły popover przy zębatce.

### 4. Powiadomienie w sobotę o 10:00

- Lokalne powiadomienia (`UNUserNotificationCenter`), bez serwera i bez zbierania danych.
- Co tydzień w **sobotę o 10:00** (czas lokalny telefonu) – treść zależy od statusu **jutrzejszej** niedzieli: niedziela handlowa → komunikat „sklepy otwarte”, inaczej → „sklepy zamknięte”. Losuj jeden z 10 wariantów (nie powtarzaj tego samego dwa tygodnie z rzędu).
- Ponieważ treść zmienia się co tydzień, **nie** używaj jednego powtarzalnego triggera: planuj pojedyncze powiadomienia (`UNCalendarNotificationTrigger` z pełną datą, `repeats: false`) na kolejne ok. 12 sobót, a przy każdym uruchomieniu/powrocie aplikacji, zmianie języka i zmianie przełącznika – usuń stare i zaplanuj na nowo (limit iOS: 64 oczekujące).
- Zgoda: przełącznik „Powiadomienia w sobotę” w pop-upie, **domyślnie włączony**; prośbę o zgodę systemu pokaż przy pierwszym uruchomieniu wersji 1.0.2 w naturalnym momencie (np. po pokazaniu ekranu, z krótkim kontekstem). Jeśli użytkownik odmówi w systemie, przełącznik pokazuje stan wyłączony i podpowiada przejście do Ustawień.
- Tytuł powiadomienia: „czy handlowa”. Treści wg wybranego języka aplikacji.
- **Warianty po polsku** (przetłumacz naturalnie na pozostałe 5 języków, zachowując ton i długość; uwzględnij je w String Catalog):

Sklepy otwarte (jutro niedziela handlowa):
1. Jutro sklepy otwarte – nie musisz dziś robić zapasów.
2. Jutro niedziela handlowa! Zakupy spokojnie zrobisz jutro.
3. Dobra wiadomość: jutro sklepy będą otwarte. Dziś możesz odpocząć od kolejek.
4. Jutro handlowa niedziela – lista zakupów może poczekać do jutra.
5. Sklepy jutro otwarte. Sobota bez zakupowej gorączki!
6. Jutro zrobisz zakupy bez pośpiechu – to niedziela handlowa.
7. Niedziela handlowa już jutro. Zapasy? Nie tym razem.
8. Jutro sklepy działają – dziś możesz zająć się czymś przyjemniejszym.
9. Coś umknęło z listy zakupów? Spokojnie, jutro sklepy otwarte.
10. Jutro niedziela z otwartymi sklepami. Weekend bez stresu o zakupy!

Sklepy zamknięte (jutro zakaz handlu):
1. Pamiętaj, że jutro sklepy zamknięte – może warto zaopatrzyć się w świeży chleb?
2. Jutro niedziela niehandlowa. Zrób dziś zakupy na cały weekend.
3. Jutro zakaz handlu – sprawdź, czy w lodówce niczego nie brakuje.
4. Sklepy jutro zamknięte. Mleko, pieczywo, owoce – lepiej kupić je dziś.
5. Jutro niedziela bez zakupów. Dziś dobry moment na listę i wizytę w sklepie.
6. Uwaga: jutro sklepy nieczynne. Nie zostawiaj zakupów na ostatnią chwilę!
7. Jutro zakaz handlu – a może upieczesz dziś coś na niedzielne śniadanie?
8. Pamiętaj o zakupach! Jutro większość sklepów będzie zamknięta.
9. Jutro niedziela niehandlowa. Kawa, chleb i coś słodkiego – kup dziś.
10. Sklepy jutro zamknięte – dzisiejsze zakupy uratują jutrzejszy obiad.

### 5. Strony i dokumentacja

- `docs/privacy.html`: dopisz, że aplikacja wysyła wyłącznie **lokalne** powiadomienia planowane na urządzeniu (bez serwera, bez danych), a ustawienia języka/wyglądu/powiadomień są przechowywane tylko na urządzeniu. Data obowiązywania: data wydania 1.0.2. Opcjonalnie dodaj wersje DE/CS/SK/UK obok PL/EN.
- `docs/support.html`: FAQ – zmiana języka, powiadomienia (jak włączyć/wyłączyć), tryb poziomy.
- `README.md`: nowe funkcje i struktura plików.

---

## Testy (obowiązkowe przed wydaniem)

- Dodaj target testów jednostkowych (Swift Testing). Jeśli dodanie targetu w `project.xcproj` sprawia problem, poproś użytkownika o dodanie go w Xcode (File → New → Target → Unit Testing Bundle) i dalej pracuj na nim.
- Testy co najmniej dla:
  - reguł niedziel handlowych: pełne listy 2026 (25.01, 29.03, 26.04, 28.06, 30.08, 6.12, 13.12, 20.12) i 2027 (31.01, 21.03, 25.04, 27.06, 29.08, 5.12, 12.12, 19.12), przypadek Wielkanocy w ostatnią niedzielę kwietnia (2038: brak 25.04), Wigilia w niedzielę (2028: 3, 10, 17.12),
  - wyboru treści powiadomienia (sobota przed niedzielą handlową / niehandlową), dat planowania (soboty 10:00, około 12 kolejnych, bez dubli), braku powtórzenia wariantu tydzień po tygodniu,
  - rozstrzygania języka (Automatyczny: obsługiwany język telefonu → ten język; nieobsługiwany → polski; wybór ręczny wygrywa),
  - pluralizacji „za X dni” w każdym języku dla 1, 2, 5, 22.
- Buduj i testuj: `xcodebuild -project czyHandlowa.xcodeproj -scheme czyHandlowa -destination 'platform=iOS Simulator,name=iPhone 18 Pro Max' build test`.
- Sprawdzaj wygląd sam: `xcrun simctl boot/install/launch`, zrzuty `xcrun simctl io booted screenshot`, tryby `xcrun simctl ui booted appearance light|dark`, obroty i (dla Duo) pozycje w Device Hub. Obejrzyj zrzuty i popraw układ, zanim pokażesz wynik użytkownikowi.
- Użytkownik ma fizycznie **iPhone'a i iPada mini** (nie ma iPada 13" ani iPhone Duo). Zrzuty iPada 13" i Duo rób w symulatorach – App Store akceptuje zrzuty z symulatora. Układ iPada przetestuj też w symulatorze iPada mini (pion, poziom, Split View) i poproś użytkownika o test na jego iPadzie mini.
- Na koniec poproś użytkownika o test na fizycznym iPhonie (powiadomienie: do testu zaplanuj tymczasowo powiadomienie za 1 minutę w buildzie Debug – usuń przed wydaniem).

## Zrzuty ekranu do App Store

Zapisuj w `AppStoreScreenshots/1.0.2/<urządzenie>/<język>/` w katalogu głównym repozytorium (poza folderami targetów, żeby nie trafiły do aplikacji). Zrzuty bez cudzych ikon/logo.

- **iPhone** – nowe zrzuty (zmienił się ekran: brak linku na dole, układ poziomy). Rozmiar akceptowany obecnie przez App Store Connect dla pola „iPhone with Dynamic Island (medium display)”: **1179 × 2556** lub **1206 × 2622** (pion; poziom odwrotnie) – symulator iPhone 18 Pro Max robi większe zrzuty, więc przeskaluj (proporcje praktycznie te same). Zestaw: zielony ekran, czerwony ekran, tryb ciemny, układ poziomy z listą, pop-up ustawień z wyborem języka.
- **iPad 13"** – symulator iPad Pro 13-inch (M5); sprawdź w App Store Connect (Media Manager) aktualnie akceptowane rozmiary 13" i dopasuj. Pion i poziom, jasny i ciemny.
- **iPhone Duo** – zrzuty z symulatora iPhone Duo: ekran zewnętrzny i wewnętrzny (rozłożony, układ dwukolumnowy). Według forum deweloperów akceptowane rozmiary pionowe to: zewnętrzny **1398 × 2034**, wewnętrzny **2007 × 2853** – zweryfikuj w Media Manager; wgrywanie zrzutów dla Duo w App Store Connect mogło jeszcze nie być dostępne – wtedy zachowaj pliki na później.
- Wersje językowe zrzutów: co najmniej **polski i angielski**; jeśli łatwo – wszystkie 6 języków (przełączaj język w ustawieniach aplikacji).
- Sprawdź każdy zrzut wzrokowo przed oddaniem.

## Po zakończeniu developmentu – wsparcie przy wydaniu w App Store

Kiedy wszystko działa i testy przechodzą:

1. Commit, push, wypisz użytkownikowi listę zmian.
2. Przygotuj plik `AppStoreScreenshots/1.0.2/metadata.md` z tekstami do App Store Connect dla **wszystkich 6 języków**: nazwa (≤30 znaków – „czy handlowa” lub wariant z wyróżnikiem, np. EN „czy handlowa – Sunday trading”, zapytaj użytkownika), podtytuł (≤30), tekst promocyjny (≤170), opis (≤4000), słowa kluczowe (≤100, po przecinkach, bez spacji), **„What's New in This Version”**. Policz znaki skryptem. Punkt wyjścia: obecne polskie teksty z App Store – w załączniku na końcu tego pliku (zaktualizuj opis o nowe funkcje).
3. Przygotuj tekst do pola **Notes** dla recenzenta (po angielsku): co nowego w 1.0.2 (języki, iPad/iPhone Duo/poziom, przeniesiona polityka prywatności, lokalne powiadomienia w soboty – bez danych, bez serwera), krótka instrukcja testu (zmiana języka w pop-upie, obrót urządzenia, zgoda na powiadomienia). Przypomnij, że przy 1.0 Apple prosiło o **nagranie ekranu z fizycznego urządzenia** – zaproponuj scenariusz nowego nagrania (start aplikacji, pop-up: wygląd, język, powiadomienia, polityka; obrót do poziomu; widget).
4. Archiwizacja i wysyłka: poprowadź użytkownika (Product → Archive na „Any iOS Device (arm64)” → Distribute App → App Store Connect) albo – jeśli użytkownik woli – zrób to z terminala (`xcodebuild archive` + `xcodebuild -exportArchive` z `ExportOptions.plist` dla App Store Connect i `-allowProvisioningUpdates`). Przy błędach podpisywania (App Group, profile) – pokaż użytkownikowi komunikat i zaproponuj rozwiązanie, nie zmieniaj Teamu.
5. Instrukcja krok po kroku dla App Store Connect: nowa wersja 1.0.2, dodanie lokalizacji (English, German, Czech, Slovak, Ukrainian) w **App Information** i na stronie wersji, wgranie zrzutów iPhone/iPad (i Duo, jeśli dostępne), „What's New”, wybór buildu 3, Notes + nagranie, Add for Review → Submit.
6. Po wysłaniu: tag `v1.0.2` i push tagu.

---

## Załącznik: obecne teksty App Store (wersja 1.0, język polski)

- Nazwa: `czy handlowa`
- Podtytuł: `Niedziele handlowe w Polsce`
- Tekst promocyjny: `Sprawdź jednym spojrzeniem, czy w najbliższą niedzielę zrobisz zakupy. Zielono – sklepy otwarte, czerwono – zakaz handlu. Działa offline, także jako widget.`
- Słowa kluczowe: `niedziela,handlowa,zakaz,handlu,sklepy,otwarte,zakupy,kalendarz,niedziele,handel,widget,galeria`
- Support URL: `https://highhopesgamer.github.io/czyHandlowa/support.html`, Marketing URL: `https://highhopesgamer.github.io/czyHandlowa/`, Privacy: `https://highhopesgamer.github.io/czyHandlowa/privacy.html`
- Kategorie: Utilities / Lifestyle. Kategoria wiekowa 4+. App Privacy: Data Not Collected. Dostępność: Polska, Czechy, Niemcy, Słowacja, Ukraina. Cena: Free.
- Opis:

```
Czy w tę niedzielę sklepy są otwarte? „czy handlowa” odpowiada na to pytanie od razu po otwarciu – bez szukania w internecie i przeglądania kalendarzy.

KOLOR MÓWI WSZYSTKO
• Pastelowa zieleń – najbliższa niedziela jest handlowa, sklepy będą otwarte.
• Głęboka czerwień – obowiązuje zakaz handlu.
Nawet ikona aplikacji zmienia kolor zależnie od statusu.

NAJWAŻNIEJSZE INFORMACJE NA JEDNYM EKRANIE
• Data najbliższej niedzieli i jej status
• Kiedy wypada następna niedziela handlowa i za ile dni

WIDGET NA EKRAN GŁÓWNY
Nie musisz nawet otwierać aplikacji:
• mały – status najbliższej niedzieli,
• średni – status i następna niedziela handlowa,
• duży – status i lista pięciu najbliższych niedziel handlowych.
Widget odświeża się sam o północy.

ZAWSZE AKTUALNE, CAŁKOWICIE OFFLINE
Aplikacja wylicza niedziele handlowe na podstawie przepisów ustawy o ograniczeniu handlu w niedziele i święta: trzy niedziele przed Wigilią, niedziela przed Wielkanocą oraz ostatnia niedziela stycznia, kwietnia, czerwca i sierpnia. Nie potrzebuje internetu i działa także w kolejnych latach.

PRYWATNOŚĆ
Bez reklam, bez kont, bez śledzenia. Aplikacja nie zbiera żadnych danych.

Uwaga: w niedziele niehandlowe część sklepów (np. małe sklepy prowadzone przez właściciela, stacje paliw, apteki) może działać zgodnie z wyjątkami przewidzianymi w ustawie.
```
