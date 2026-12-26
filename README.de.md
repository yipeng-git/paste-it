# Paste It

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Français](README.fr.md) | **Deutsch** | [Español](README.es.md) | [Polski](README.pl.md) | [Русский](README.ru.md)

Ein lokaler Zwischenablage-Manager für macOS — visueller Verlauf, durchsuchbare Historie (inklusive Text in Bildschirmfotos) und natives Bediengefühl, das sich dezent im Hintergrund hält.

**Website:** [paste-it.app](https://paste-it.app)

<a href="https://www.opensourcealternatives.to"><img src="https://www.opensourcealternatives.to/badge-osa.svg" alt="As seen on Open Source Alternatives"></a>

![Paste It Verlaufsleiste](docs/screenshots/paste-it-history-panel-de.png)

## Funktionen

- Visueller Verlauf für alles, was Sie kopieren
- Textsuche — auch nach Wörtern in Bildschirmfotos und Bildern
- Einträge in der Vorschau prüfen, direkt bearbeiten und einfügen
- Wichtige Einträge anheften (und in Ordnern sortieren)
- Paste Stack zum schrittweisen Einfügen mehrerer Einträge in fester Reihenfolge

## Installation

### Homebrew

```sh
brew install --cask yipeng-git/tap/paste-it
```

### Direkt-Download (.dmg)

1. Die aktuelle Version über [paste-it.app](https://paste-it.app) oder [GitHub Releases](https://github.com/yipeng-git/paste-it/releases/latest) herunterladen.
2. Die `.dmg`-Datei öffnen (oder entpacken) und **Paste It** in den Ordner **Programme** ziehen.
3. Aus „Programme“ starten — die App sitzt anschließend in der Menüleiste.
4. Für das direkte Einfügen per Tastendruck in andere Apps bei Aufforderung **Bedienungshilfen** erlauben (Systemeinstellungen → Datenschutz & Sicherheit → Bedienungshilfen).

Ab macOS 14. Offizielle Builds prüfen standardmäßig alle sechs Stunden auf Updates, laden sie im Hintergrund herunter und bieten dann sofort an, das Update direkt mit Neustart oder beim Beenden zu installieren. Automatische Prüfung und Downloads lassen sich unter **Einstellungen → Über** anpassen; bereits getroffene Einstellungen bleiben erhalten.

## Bedienung

1. Ganz normal kopieren — Paste It legt den Verlauf lokal an.
2. Mit **⇧⌘V** (oder über das Menüleisten-Symbol) den Verlauf öffnen.
3. Direkt lostippen (oder **⌘F** drücken) zum Suchen oder nach Typ, Datum oder Quell-App filtern. Karte auswählen und mit **Return**, Doppelklick oder **⌘1…9** die Hauptaktion ausführen (Details unten).
4. Mit der **Leertaste** öffnet sich die Vorschau über dem Verlauf. Ein Klick auf den Text startet die Bearbeitung; bei Bildern sehen Sie den OCR-Text, bei Links eine Seitenvorschau.
5. Wichtige Einträge lassen sich anheften oder in eigene Ordner einsortieren (bis zu drei Ordner).

Die Texterkennung (OCR) für Bilder läuft im Hintergrund und erkennt die Sprache automatisch über macOS Vision. Welche Sprachen verfügbar sind, hängt von den Systemmodellen ab — manuell einstellen müssen Sie nichts. Bereits vorhandene Bilder behalten ihren gespeicherten OCR-Text; über **Re-run** in der Bildvorschau lässt sich die Erkennung erneut anstoßen. Bei sehr kurzen oder mehrsprachigen Texten kann die automatische Spracherkennung gelegentlich danebenliegen; winzige Schrift und Sonderzeichen erfordern mitunter eine kurze Korrektur.

### Weitere Kurzbefehle

| Kurzbefehl | Aktion |
|------------|--------|
| **⇧⌘V** | Verlauf öffnen / schließen |
| **← / →** | Vorherigen / nächsten Eintrag außerhalb von Textfeldern auswählen |
| **⌘1…9** | Hauptaktion für die jeweilige Karte |
| **Return** | Hauptaktion für die Auswahl |
| **⇧Return** | Als reinen Text einfügen |
| **Leertaste** | Vorschau |
| **⌘E** | Ausgewählten Eintrag bearbeiten |
| **⇧⌘C** | Paste Stack öffnen |
| **⌃⌘V** | Aktuelle Zwischenablage einmalig als reinen Text einfügen |
| **⇧⌘T** | Erfassung pausieren / fortsetzen (im Menü) |

**Paste Stack:** **⇧⌘C** drücken, mehrere Inhalte nacheinander in die Warteschlange kopieren und sie in der Ziel-App mit **⌘V** Stück für Stück einfügen. Die Reihenfolge (älteste oder neueste zuerst) lässt sich unter **Einstellungen → Stapel & Ordner** festlegen.

**Mehrfachauswahl:** Mit **⌘**-Klick mehrere Karten markieren und im Modus „Direkt einfügen“ mit **Return** in der angezeigten Reihenfolge einfügen. Mit **⇧Return** klappt das in jedem Modus als reiner Text.

Ein einfacher Klick wählt lediglich aus, ohne die Zwischenablage anzufassen. **⌘C** oder der Kopieren-Button kopiert einen Eintrag und lässt das Panel offen. Unter **Einstellungen → Allgemein → Hauptaktion im Verlauf** wählen Sie zwischen **Direkt einfügen** und **Nur kopieren** — Doppelklick, **Return** und **⌘1…9** richten sich einheitlich danach. Sowohl bei Neuinstallationen als auch bei Updates ist „Direkt einfügen“ voreingestellt; wer ausdrücklich „Nur kopieren“ gewählt hat, behält diese Einstellung. **⇧Return** fügt immer unformatierten Text ein.

Für „Direkt einfügen“ sind die Bedienungshilfen erforderlich. Ohne diese Freigabe wird ein einzelner Eintrag kopiert und ein Hinweis erklärt, wie Sie zurück zur App wechseln und dort **⌘V** drücken. Schlägt das Schreiben fehl, bleibt die Auswahl erhalten und **Erneut versuchen** steht bereit. Wer bei Mehrfachauswahl **⌘C** drückt, wird gebeten, einen einzelnen Eintrag zu wählen — statt unbemerkt nur den ersten zu kopieren.

**Entfernen & Rückgängig:** **Aus Verlauf entfernen** rührt Einträge in „Angeheftet“ oder in Ordnern nicht an. **Lösen** und **Aus Ordner entfernen** gelten jeweils nur an dieser Stelle. Über **Menü → Entfernen rückgängig machen / ⌘Z** lassen sich gelöschte Einträge **30 Sekunden lang** wiederherstellen (bis zu 20 Aktionen pro Sitzung); solange Rückgängig verfügbar ist, bleiben zugehörige Anhänge geschützt. **Überall löschen** verlangt eine Bestätigung und lässt sich nicht rückgängig machen. Vor Sammelbereinigungen oder kürzeren Aufbewahrungsfristen wird stets angezeigt, wie viele Einträge betroffen sind und ob gespeicherte Einträge eingeschlossen oder ausgenommen werden. Nach einer bestätigten Sammelbereinigung endet die Rückgängig-Historie.

Nach einem normalen Entfernen erscheint für **3 Sekunden ein Toast mit „Rückgängig“**. Fährt der Mauszeiger darüber, pausiert der Timer und läuft erst weiter, wenn der Zeiger den Bereich wieder verlässt. Der Toast schwebt zentriert 12 pt über dem Panel, ohne das Layout zu verschieben oder den Tastaturfokus zu stehlen. Ab macOS 26 nutzt er natives Liquid Glass, auf älteren Systemen das reguläre Systemmaterial; kurze Hinweise sitzen in einer Kapsel, längere brechen in ein abgerundetes Rechteck um. „Rückgängig“ hebt sich beim Darüberfahren ab und reagiert sichtbar auf Klicks, ohne zusätzlichen Fensterschatten. Auch wenn der Toast verschwunden ist, funktionieren Menü und **⌘Z** innerhalb des ursprünglichen 30-Sekunden-Fensters weiter. Ordner-Aktionen nennen das Ziel beim Namen, etwa **Aus „Arbeit“ entfernen**; **Überall löschen…** öffnet die Bestätigung für das endgültige Löschen.

Die Einstellungen setzen auf eine dauerhaft sichtbare, native Seitenleiste ohne Einklapp-Button, gegliedert in sechs Bereiche mit **Allgemein** als Startseite. Wie in den Systemeinstellungen zieht sich die Leiste bis in die Titelleiste hoch und kombiniert kompakte Zeilen mit farbigen Symbolen; Versionsinfos und interaktive Anleitungen liegen unter **Über**. **Allgemein** umfasst den Autostart und visuelle Auswahlkarten für die **Hauptaktion im Verlauf** — der Bedienungshilfen-Hinweis erscheint nur, wenn „Direkt einfügen“ aktiv ist und die Berechtigung noch fehlt. Unter **Kurzbefehle** lassen sich die drei globalen Kurzbefehle (**⇧⌘V**, **⇧⌘C**, **⌃⌘V**) mit Live-Tasten-Vorschau anpassen und auf die Standards zurücksetzen. **Verlauf & Speicher** bündelt den aktuellen Speicherverbrauch von Anhängen und Datenbank, Speicher-Presets, Erfassung, Aufbewahrung, Verlaufslimits, Bereinigung und das Abfrageintervall unter **Erweitert**. **Stapel & Ordner** kombiniert visuelle FIFO/LIFO-Karten mit einer Live-Vorschau der Verlaufs-Tabs und der Ordnerverwaltung. **Datenschutz & Integrationen** fasst Berechtigungsstatus, Allgemeine Zwischenablage (Handoff), ignorierte Apps, lokalen MCP-Server und anonyme Statistiken zusammen. Auf macOS 26 verwendet die Seitenleiste natives Liquid Glass, auf älteren Versionen das gewohnte Systemdesign. Fenstergröße und -position werden gemerkt.

## Datenschutz

Der Verlauf bleibt auf diesem Mac — kein Konto, keine Cloud-Synchronisierung. Kopien von nahen iPhones und iPads über die Allgemeine Zwischenablage von macOS (Handoff) werden standardmäßig erfasst und lassen sich unter **Einstellungen → Datenschutz & Integrationen** ausschalten. Passwort-Manager und andere geschützte Zwischenablage-Typen werden standardmäßig übersprungen. In den Einstellungen lassen sich Erfassung pausieren, Apps ausnehmen und die Aufbewahrungsdauer begrenzen.

Die optionalen anonymen Nutzungsstatistiken (in offiziellen Builds standardmäßig aktiv) enthalten **niemals** Zwischenablage-Inhalte, OCR-Texte, Dateipfade oder Suchbegriffe. Sie lassen sich jederzeit unter **Einstellungen → Datenschutz & Integrationen** abschalten. Details: [`docs/analytics.md`](docs/analytics.md).

## Für Agenten (optional)

[![Paste It MCP server](https://glama.ai/mcp/servers/yipeng-git/paste-it/badges/score.svg)](https://glama.ai/mcp/servers/yipeng-git/paste-it)

Paste It kann einen lokalen [MCP](https://modelcontextprotocol.io)-Server bereitstellen, über den Agenten den Verlauf lesen und durchsuchen können. **Standardmäßig deaktiviert** — aktivieren Sie **MCP** bei laufender App unter **Einstellungen → Datenschutz & Integrationen** oder direkt über die Menüleiste (`http://127.0.0.1:17321/mcp`). Einrichtung und Tools: [`docs/mcp.md`](docs/mcp.md). Tool-Schema und Qualitätsbewertung finden Sie außerdem auf [Glama](https://glama.ai/mcp/servers/yipeng-git/paste-it); einen laufenden lokalen Endpunkt können Sie mit dem [MCP Inspector](https://glama.ai/mcp/inspector) prüfen.

## Aus dem Quellcode bauen

Für Mitwirkende:

```sh
swift run PasteIt
# oder
./scripts/run-app.sh
```

Erfordert Xcode / Swift 6.2. Paketierung und Signierung: [`docs/mac-packaging.md`](docs/mac-packaging.md). Update-Mechanismus: [`docs/mac-updates.md`](docs/mac-updates.md).

## Lizenz

[MIT-Lizenz](LICENSE) — kostenlos für private und kommerzielle Nutzung, Bearbeitung und Weitergabe, solange Urheberrechts- und Lizenzhinweise erhalten bleiben.

Für Drittanbieter-Abhängigkeiten gelten deren jeweilige Lizenzen.
