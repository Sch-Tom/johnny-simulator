# Johnny 1.01 – responsive Version

Johnny ist ein Open-Source-Simulator eines vereinfachten Von-Neumann-Rechners.
Man kann Programme im RAM bearbeiten und sie Makro- oder Mikroschritt für
Mikroschritt ausführen, das Steuerwerk von Hand bedienen und eigenen Mikrocode
aufzeichnen.

- **Original:** Johnny 1.01 von Peter Dauscher (Gymnasium am Kaiserdom, Speyer), 2009–2014
- **Diese Fassung:** geändert im November 2026 mit Unterstützung von Claude (Quellcode-Stand des Originals: 27.04.2014)
- **Lizenz:** GNU General Public License Version 3 (siehe [`LICENSE.txt`](LICENSE.txt)), auch für die Änderungen

Wie der Code aufgebaut ist, steht in [`ARCHITEKTUR.md`](ARCHITEKTUR.md).

## Download

Fertige Programme gibt es unter **Releases** (rechts auf der Repo-Seite) bei
**Assets**:

- `johnny.exe` – modernes Design
- `johnny-klassisch.exe` – ursprünglicher Metall-Look

Die exe läuft ohne Installation und ohne Begleitdateien (Windows 64 Bit).

## Inhalt

| Ordner | Inhalt |
|---|---|
| `Programm/` | Version mit modernem Design („Modern hell“) |
| `Programm_klassisch/` | Version im ursprünglichen Metall-Look |
| `tools/` | PowerShell-Skripte, mit denen die Icons erzeugt wurden |
| `Doku/` | Original-Handbuch (DE/EN/IT), Changelog, GPL-Lizenz |
| `Graphiken/` | Original-Grafiken, u. a. die Vektor-Vorlage `Hintergrund.odg` |

## Änderungen gegenüber dem Original (November 2026)

Beide Versionen:

- **Responsive Layout:** Fenster, Werkzeugleiste, Tabellen, Schriften und Icons
  passen sich an jede Fenstergröße an.
- **Hintergrund als Vektorgrafik:** Der Hintergrund wird im Programm gezeichnet
  (Koordinaten aus `Graphiken/Hintergrund.odg`) statt als gestrecktes Bild.
  Die Schrift bleibt dadurch bei jeder Größe unverzerrt.
- **Scharfe Darstellung:** Das Programm unterstützt die Windows-Skalierung
  (DPI-aware, Manifest `johnny.manifest`).
- **Neue Icons:** Die Icon-Buttons haben hochaufgelöste, neu gezeichnete Icons
  (`hd_*.png`), dazu ein neues Programm-Icon (`johnny.ico`).
- **Eigenständige exe:** `standard.mpc/.nam` und `standard_bonsai.mpc/.nam`
  sind in die exe eingebettet. Die exe läuft auch ohne Begleitdateien.
- **Ausgeschriebene Befehlsnamen:** `JUMP`, `TEST` und `HALT` statt `JMP`,
  `TST` und `HLT` (wie `TAKE`, `SAVE`, `NULL` mit vier Zeichen).
- Startbild (Splash) deaktiviert. Stattdessen zeigt die **Titelleiste** Copyright,
  Lizenz und Gewährleistungsausschluss, und **F1** öffnet ein Info-Fenster mit
  dem vollständigen Lizenzhinweis.
- Änderungsvermerk im Kopf von `guido_main.pas` (beide Versionen).

Nur `Programm/` (modernes Design):

- Heller Hintergrund mit Karten, geglättete Formen (GDI+), Windows-11-Bedienelemente,
  Schriften Consolas/Segoe UI, flache Tabellen, Schieberegler für die Geschwindigkeit.
- **Klassisches Design umschaltbar:** In **Options → Appearance (Classic /
  Light / Dark)** lässt sich auch der ursprüngliche Metall-Look wählen. Alle
  Funktionen der modernen Version (Mausrad, Pfad-Animation, Korrekturen an der
  RAM-Tabelle usw.) gelten dann weiter, nur das Aussehen entspricht
  `johnny-klassisch.exe`.
- **Dark Mode:** Umschalten in **Options → Appearance (Light / Dark)** oder mit
  der Taste **F2** (F2 wirkt nur im modernen Design). Die Wahl wird in `%LOCALAPPDATA%\Johnny\johnny.ini`
  gespeichert. Dunkel werden auch Titelleiste, Windows-Buttons, Bildlaufleisten
  und die Fenster „Edit RAM Line“ und „Johnny Options“.
- **Meldungen im Design:** Das Fenster am Programmende („Johnny has reached the
  end of the program.“), das F1-Info-Fenster und die übrigen Hinweise passen
  sich dem gewählten Design (Classic / Light / Dark) an.
- **Optionen-Fenster:** Eigenes Design passend zum hellen/dunklen Thema, mit
  Befehlssatz (Johnny/Bonsai), Scroll-Tempo und Design. Die Design-Wahl wirkt
  im Fenster sofort als Vorschau und wird mit **OK** übernommen.
- **Mausrad:** Die Tabellen scrollen gebremst und richten sich nach der
  Windows-Einstellung „Lines to scroll at a time“. Ein Schieberegler in den
  Optionen ändert das Tempo (0.2x bis 3.0x).
- **Pfad-Animation:** Beim Datentransport färbt sich der Pfeil von der Quelle
  zum Ziel mit weichem Farbverlauf ein, auch um Biegungen herum und bei der
  Benutzereingabe in den Datenbus.
- **RAM-Tabelle:** Keine blauen Mehrfachauswahlen und keine gelben Reste mehr
  beim Bearbeiten, Bewegen der Maus und Scrollen.

Die eigentliche Simulationslogik ist unverändert.

## Kompilieren

Benötigt wird **Lazarus** (getestet mit Lazarus 4.8 / Free Pascal 3.2.2, Windows 64 Bit).

1. Lazarus installieren, z. B. mit `winget install Lazarus.Lazarus`
2. In den Ordner `Programm` bzw. `Programm_klassisch` wechseln
3. Kompilieren:

   ```
   lazbuild johnny.lpi
   ```

   oder `johnny.lpi` in der Lazarus-IDE öffnen und **Run → Build** wählen.

Es entsteht `johnny.exe`. Die Version nutzt Windows-Funktionen (GDI+, Ressourcen)
und ist nur für Windows gedacht.

## Icons neu erzeugen

Die Icons `hd_*.png` und `johnny.ico` werden mit PowerShell erzeugt:

```
powershell -ExecutionPolicy Bypass -File tools\make_icons.ps1 -outDir Programm
```

Für die klassische Version gibt es `tools\make_icons_klassisch.ps1`. Dort sitzt
das Ctrl-Icon weiter rechts, weil der Ctrl-Button dort zusätzlich ein
Kontrollkästchen hat.

## Lizenz und Gewährleistung

Johnny ist freie Software. Du darfst das Programm unter den Bedingungen der
GNU General Public License Version 3 weitergeben und verändern. Den vollständigen
Lizenztext findest du in [`LICENSE.txt`](LICENSE.txt).

Das Programm wird **ohne jede Gewährleistung** bereitgestellt, auch ohne die
stillschweigende Gewährleistung der Marktreife oder der Eignung für einen
bestimmten Zweck (siehe Abschnitte 15 und 16 der Lizenz).

- Original: Copyright © 2009–2014 Peter Dauscher
- Änderungen: November 2026, ebenfalls unter der GPL v3

## Hinweis zu Dateien und Zeichensatz

`guido_main.pas` ist nicht UTF-8-kodiert (Altbestand des Originals). Beim
Bearbeiten den Zeichensatz beibehalten, sonst gehen Umlaute in den Kommentaren
kaputt. `.gitattributes` sorgt dafür, dass Git die Dateien unverändert speichert.
