# Paste It

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Español](README.es.md) | **Polski** | [Русский](README.ru.md)

Lokalny menedżer schowka dla macOS — wizualna oś czasu, przeszukiwalna historia (w tym tekst ze zrzutów ekranu) i natywny charakter, który nie przeszkadza w pracy.

**Strona:** [paste-it.app](https://paste-it.app)

<a href="https://www.opensourcealternatives.to"><img src="https://www.opensourcealternatives.to/badge-osa.svg" alt="As seen on Open Source Alternatives"></a>

![Panel osi czasu Paste It](docs/screenshots/paste-it-history-panel-pl.png)

## Możliwości

- Wizualna oś czasu ze wszystkim, co kopiujesz
- Wyszukiwanie tekstu — także napisów na zrzutach ekranu i obrazach
- Podgląd wycinka, szybka edycja i wklejenie
- Przypinanie ważnych rzeczy (i porządkowanie ich w folderach)
- Paste Stack do wklejania kilku elementów po kolei

## Instalacja

### Homebrew

```sh
brew install --cask yipeng-git/tap/paste-it
```

### Pobieranie bezpośrednie (.dmg)

1. Pobierz najnowszą wersję z [paste-it.app](https://paste-it.app) lub [GitHub Releases](https://github.com/yipeng-git/paste-it/releases/latest).
2. Otwórz plik `.dmg` (lub rozpakuj archiwum) i przeciągnij **Paste It** do folderu **Aplikacje**.
3. Uruchom aplikację z Aplikacji — będzie działać z paska menu.
4. Aby wklejać jednym klawiszem prosto do innych programów, przyznaj uprawnienie **Dostępność**, gdy system o to poprosi (Ustawienia systemowe → Prywatność i ochrona → Dostępność).

Wymaga macOS 14 lub nowszego. Oficjalne wydania domyślnie sprawdzają aktualizacje co sześć godzin i pobierają je w tle, a po pobraniu od razu proponują instalację z ponownym uruchomieniem albo przy zamknięciu aplikacji. Automatyczne sprawdzanie i pobieranie zmienisz w **Ustawienia → Informacje** — wcześniej wybrane ustawienia pozostają bez zmian.

## Jak korzystać

1. Kopiuj tak jak zawsze — Paste It zapisuje historię lokalnie.
2. Naciśnij **⇧⌘V** (lub kliknij ikonę na pasku menu), żeby otworzyć oś czasu.
3. Po prostu zacznij pisać (lub naciśnij **⌘F**), by wyszukiwać albo filtrować po typie, dacie lub aplikacji źródłowej. Zaznacz kartę i użyj **Return**, dwukliku albo **⌘1…9**, żeby wykonać główną czynność (szczegóły poniżej).
4. Naciśnij **Spację**, aby otworzyć podgląd nad panelem. Kliknij tekst, żeby go poprawić; dla obrazów zobaczysz wynik OCR, a dla linków podgląd strony.
5. Ważniejsze wpisy możesz przypiąć albo wrzucić do własnego folderu (maksymalnie trzy foldery).

OCR dla obrazów działa w tle i sam rozpoznaje język przez macOS Vision. Obsługiwane języki zależą od modeli systemowych, więc niczego nie trzeba ręcznie przełączać. Starsze obrazy zachowują zapisany tekst OCR; otwórz podgląd obrazu i kliknij **Re-run**, jeśli chcesz rozpoznać go ponownie. Przy bardzo krótkich albo wielojęzycznych fragmentach automatyczne wykrywanie języka potrafi się pomylić, a drobny druk i symbole mogą wymagać ręcznej poprawki.

### Więcej skrótów

| Skrót | Działanie |
|-------|-----------|
| **⇧⌘V** | Otwórz / zamknij oś czasu |
| **← / →** | Wybierz poprzedni / następny element poza polami tekstowymi |
| **⌘1…9** | Główna czynność na wybranej karcie |
| **Return** | Główna czynność na zaznaczeniu |
| **⇧Return** | Wklej jako zwykły tekst |
| **Spacja** | Podgląd |
| **⌘E** | Edytuj zaznaczony element |
| **⇧⌘C** | Otwórz Paste Stack |
| **⌃⌘V** | Jednorazowo wklej bieżący schowek jako zwykły tekst |
| **⇧⌘T** | Wstrzymaj / wznów przechwytywanie (z menu) |

**Paste Stack:** naciśnij **⇧⌘C**, skopiuj kilka rzeczy po kolei do kolejki, a potem w docelowej aplikacji wciskaj **⌘V**, żeby wklejać je jedna po drugiej. Kolejność (od najstarszych lub najnowszych) ustawisz w **Ustawienia → Stos i foldery**.

**Wielokrotne zaznaczanie:** przytrzymaj **⌘** i kliknij kilka kart, a w trybie Bezpośrednie wklejanie naciśnij **Return**, żeby wkleić je w widocznej kolejności. **⇧Return** wkleja je jako zwykły tekst w każdym trybie.

Pojedyncze kliknięcie tylko zaznacza element, bez zmiany zawartości schowka. **⌘C** lub przycisk Kopiuj kopiuje jeden wpis i zostawia panel otwarty. W **Ustawienia → Ogólne → Główna czynność historii** wybierzesz między **Bezpośrednie wklejanie** a **Tylko kopiuj** — dwuklik, **Return** i **⌘1…9** działają według tego wyboru. Domyślnym trybem (dla nowych instalacji i aktualizacji) jest Bezpośrednie wklejanie, ale ręcznie wybrane „Tylko kopiuj” zostaje zachowane. **⇧Return** zawsze wkleja zwykły tekst.

Bezpośrednie wklejanie wymaga uprawnienia Dostępność. Bez niego pojedynczy wpis zostaje skopiowany, a okno podpowiedzi wyjaśnia, jak wrócić do aplikacji i wcisnąć **⌘V**. Gdy zapis się nie powiedzie, zaznaczenie pozostaje aktywne z opcją **Spróbuj ponownie**. Wciśnięcie **⌘C** przy kilku zaznaczonych kartach prosi o wybranie jednej zamiast po cichu kopiować wyłącznie pierwszą.

**Usuwanie i cofanie:** **Usuń z historii** nie rusza elementów zapisanych w Przypiętych ani w folderach. **Odepnij** i **Usuń z folderu** działają wyłącznie w danym miejscu. **Menu → Cofnij usunięcie / ⌘Z** przywraca ostatnie usunięcia przez **30 sekund**, do 20 operacji w bieżącej sesji, a powiązane załączniki są w tym czasie chronione. **Usuń ze wszystkich miejsc** wymaga potwierdzenia i nie da się tego cofnąć. Zbiorcze czyszczenie i skrócenie czasu przechowywania pokazują najpierw liczbę objętych wpisów i wyraźnie zaznaczają, czy zapisane elementy są uwzględnione. Potwierdzenie zbiorczego czyszczenia kończy możliwość cofania wcześniejszych usunięć.

Po zwykłym usunięciu na **3 sekundy pojawia się toast z przyciskiem Cofnij**; najechanie kursorem zatrzymuje odliczanie, a po zjechaniu czas leci dalej. Toast unosi się wyśrodkowany 12 pt nad panelem — nie przestawia układu i nie zabiera fokusu klawiatury. Na macOS 26+ korzysta z natywnego Liquid Glass, a na starszych wersjach ze standardowego materiału systemowego; krótkie komunikaty mieszczą się w kapsułce, dłuższe zawijają się w zaokrąglony prostokąt. Przycisk Cofnij podświetla się po najechaniu i reaguje na kliknięcie, a sam toast nie dodaje zbędnego cienia okna. Gdy zniknie, menu i **⌘Z** nadal działają do końca pierwotnego 30-sekundowego okna. Akcje folderów podają jego nazwę, np. **Usuń z „Praca”**. **Usuń ze wszystkich miejsc…** otwiera potwierdzenie trwałego skasowania.

Ustawienia korzystają ze stale widocznego, natywnego paska bocznego bez przycisku zwijania — podzielonego na sześć stron i otwieranego domyślnie na karcie **Ogólne**. Podobnie jak w Ustawieniach systemowych, pasek sięga aż do paska tytułu i ma zwarte wiersze z kolorowymi ikonami; informacje o wersji oraz interaktywne przewodniki znajdziesz w **Informacje**. **Ogólne** obejmuje uruchamianie przy logowaniu oraz wizualne karty wyboru dla **Głównej czynności historii**, pokazując komunikat o Dostępności tylko wtedy, gdy wybrane jest Bezpośrednie wklejanie, a uprawnienia brakuje. W **Skróty** możesz dostosować trzy globalne skróty (**⇧⌘V**, **⇧⌘C**, **⌃⌘V**) z podglądem klawiszy na żywo i przywracaniem ustawień domyślnych. **Historia i pamięć** łączy podgląd zajętości załączników i bazy na żywo, gotowe limity miejsca, przechwytywanie, czas i limit przechowywania, czyszczenie oraz odpytywanie w sekcji **Zaawansowane**. **Stos i foldery** zestawia wizualne karty kierunku FIFO/LIFO z podglądem zakładek osi czasu na żywo i zarządzaniem folderami. **Prywatność i integracje** gromadzi pełny status uprawnień, przechwytywanie Uniwersalnego schowka (Handoff), ignorowane aplikacje, sterowanie lokalnym serwerem MCP i anonimowe statystyki. Na macOS 26 pasek boczny używa natywnego Liquid Glass, a na wcześniejszych wydaniach standardowego stylu systemu. Rozmiar i położenie okna są zapamiętywane.

## Prywatność

Historia zostaje na tym Macu — bez konta i bez synchronizacji w chmurze. Kopie z pobliskiego iPhone’a i iPada przekazywane przez Uniwersalny schowek macOS (Handoff) są domyślnie zapisywane i można je wyłączyć w **Ustawienia → Prywatność i integracje**. Menedżery haseł i inne chronione typy danych schowka są domyślnie pomijane. W Ustawieniach możesz wstrzymać przechwytywanie, wykluczyć wybrane aplikacje i ograniczyć czas przechowywania historii.

Opcjonalna anonimowa telemetria (włączona w oficjalnych wydaniach) **nigdy** nie obejmuje zawartości schowka, tekstu z OCR, ścieżek plików ani wyszukiwanych fraz. Możesz ją w każdej chwili wyłączyć w **Ustawienia → Prywatność i integracje**. Szczegóły: [`docs/analytics.md`](docs/analytics.md).

## Dla agentów (opcjonalnie)

[![Paste It MCP server](https://glama.ai/mcp/servers/yipeng-git/paste-it/badges/score.svg)](https://glama.ai/mcp/servers/yipeng-git/paste-it)

Paste It może udostępniać lokalny serwer [MCP](https://modelcontextprotocol.io), dzięki któremu agenci mogą czytać i przeszukiwać historię. **Domyślnie wyłączony** — włącz **MCP** w **Ustawienia → Prywatność i integracje** lub z paska menu, gdy aplikacja działa (`http://127.0.0.1:17321/mcp`). Konfiguracja i narzędzia: [`docs/mcp.md`](docs/mcp.md). Możesz też przejrzeć schemat narzędzi i ocenę jakości na [Glama](https://glama.ai/mcp/servers/yipeng-git/paste-it) albo sprawdzić działający lokalny endpoint w [MCP Inspector](https://glama.ai/mcp/inspector).

## Budowanie ze źródeł

Dla współtwórców:

```sh
swift run PasteIt
# lub
./scripts/run-app.sh
```

Wymaga Xcode / Swift 6.2. Pakowanie i podpisywanie: [`docs/mac-packaging.md`](docs/mac-packaging.md). Mechanizm aktualizacji: [`docs/mac-updates.md`](docs/mac-updates.md).

## Licencja

[Licencja MIT](LICENSE) — darmowa do użytku prywatnego i komercyjnego, modyfikacji oraz dalszego rozpowszechniania pod warunkiem zachowania informacji o prawach autorskich i licencji.

Zależności zewnętrzne podlegają własnym licencjom.
