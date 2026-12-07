# Code-Dokumentation

Beschrieben wird `Programm/` (modernes Design). Alle Namen beziehen sich auf
`guido_main.pas`, wenn nichts anderes angegeben ist. „GUIDO“ ist der Codename
des Originals.

## Dateien

| Datei | Aufgabe |
|---|---|
| `johnny.lpr` | Programmstart: bindet `guido.rc` ein, erzeugt die Fenster |
| `johnny.lpi` | Lazarus-Projektdatei |
| `guido_main.pas` | Hauptfenster, Rechnermodell, Simulation, Dateien, Layout und Design |
| `guido_ramline.pas` | Dialog zum Bearbeiten einer RAM-Zeile |
| `guido_options.pas` | Optionen-Dialog (Befehlssatz; in `Programm/` auch Scroll-Tempo und Design, komplett selbst gezeichnet) |
| `guido_splash.pas` | Formular für das Startbild. `guido_main.pas` bindet die Unit noch ein, `johnny.lpr` erzeugt das Fenster aber nicht |
| `guido_main_del.pas` | Datei aus dem Original; steht in `johnny.lpi`, wird aber von `johnny.lpr` nicht eingebunden |
| `*.lfm` / `*.lrs` | Formulardefinitionen und die daraus erzeugten Ressourcen |
| `guido.rc` | Eingebettete Ressourcen: Icon, Manifest, Textur, `hd_*.png`, Standard-Mikrocode |
| `johnny.manifest` | DPI-Awareness und (nur modern) Common Controls 6 |
| `cleanup.bat` | Löscht Build-Ausgaben, auch `*.exe` |

## Rechnermodell

Der Zustand liegt in globalen Variablen.

| Bauteil | Variablen | Bereich |
|---|---|---|
| RAM | `RAM_H`, `RAM_L` | 1000 Zellen; `H` = Opcode, `L` = Adresse/Wert (0–999) |
| Adressbus | `AB` | 0–999 |
| Datenbus | `DB_H`, `DB_L` | zweigeteilt wie eine RAM-Zelle |
| Befehlsregister | `INS_OP`, `INS_AD` | Opcode und Adressteil |
| Programmzähler | `PC_CT` | Adresse im RAM |
| Mikroprogrammzähler | `MPC_OP`, `MPC_MC` | Makrobefehl und Mikroschritt darin |
| Akkumulator | `ALU_AC_H`, `ALU_AC_L` | Wert `H*1000 + L` |
| Mikrobefehlsspeicher | `MPM` | 200 Einträge = 20 Makrobefehle × 10 Mikroschritte |
| Befehlsnamen | `MC_Names` | 20 Namen |

Die ALU-Operationen (`ALU_PLS`, `ALU_MIN`, `ALU_INC`, `ALU_DEC`) begrenzen das
Ergebnis auf **0 bis 19999**. Es gibt also weder negative Zahlen noch Überlauf.

## Mikrobefehle

`execute_MC_Number` führt eine Nummer direkt aus. `execute_MC_Number_delayed`
macht dasselbe und lässt dabei über `BlinkShape` die zugehörige Leitung
aufleuchten. `MC_Number_To_Name` liefert die Anzeigenamen.

| Nr. | Anzeige | Prozedur | Wirkung |
|---:|---|---|---|
| 0 | `---` | – | nichts |
| 1 | `db->ram` | `RAM_FDB` | Datenbus → RAM[AB] |
| 2 | `ram->db` | `RAM_TDB` | RAM[AB] → Datenbus |
| 3 | `db->ins` | `COM_FDB` | Datenbus → Befehlsregister |
| 4 | `ins->ab` | `COM_TAB` | Adressteil → Adressbus |
| 5 | `ins->mc` | `MPC_FCO` | Opcode → Mikroprogrammzähler (Schritt 0) |
| 6 | `inc_mc` | `MPC_INC` | Mikroschritt + 1 |
| 7 | `mc:=0` | `MPC_RST` | zurück zur Fetch-Phase |
| 8 | `pc->ab` | `PC_TAB` | Programmzähler → Adressbus |
| 9 | `pc++` | `PC_INC` | Programmzähler + 1 |
| 10 | `=0:pc++` | `PC_INZ` | Programmzähler + 1, falls Akku = 0 |
| 11 | `ins->pc` | `PC_FCO` | Adressteil → Programmzähler (Sprung) |
| 12 | `acc:=0` | `ALU_RST` | Akku löschen |
| 13 | `plus` | `ALU_PLS` | Akku + Datenbus |
| 14 | `minus` | `ALU_MIN` | Akku − Datenbus |
| 15 | `acc->db` | `ALU_TDB` | Akku → Datenbus |
| 16 | `acc++` | `ALU_INC` | Akku + 1 |
| 17 | `acc--` | `ALU_DEC` | Akku − 1 |
| 18 | `db->acc` | `ALU_FDB` | Datenbus → Akku |
| 19 | `stopp` | `stopp` | Lauf anhalten, Meldung anzeigen |

## Befehlszyklus

Ausgeführt wird immer `MPM[10*MPC_OP + MPC_MC]`. Danach zählt `MPC_INC` weiter,
außer nach Mikrobefehl 5 oder 7, weil diese den Zähler selbst setzen.

Block 0 ist die **Fetch-Phase**: `pc->ab`, `ram->db`, `db->ins`, `ins->mc`.
`ins->mc` springt in den Block des geladenen Opcodes. Jeder Block endet mit
`mc:=0` und führt so zurück zum Fetch.

### Standard-Befehlssatz (`standard.mpc` / `.nam`)

| Opcode | Name | Mikroprogramm |
|---:|---|---|
| 01 | `TAKE` | `acc:=0`, `ins->ab`, `ram->db`, `plus`, `pc++`, `mc:=0` |
| 02 | `ADD` | `ins->ab`, `ram->db`, `plus`, `pc++`, `mc:=0` |
| 03 | `SUB` | `ins->ab`, `ram->db`, `minus`, `pc++`, `mc:=0` |
| 04 | `SAVE` | `ins->ab`, `acc->db`, `db->ram`, `pc++`, `mc:=0` |
| 05 | `JUMP` | `ins->pc`, `mc:=0` |
| 06 | `TEST` | `ins->ab`, `ram->db`, `db->acc`, `=0:pc++`, `pc++`, `mc:=0` |
| 07 | `INC` | `acc:=0`, `ins->ab`, `ram->db`, `plus`, `acc++`, `acc->db`, `db->ram`, `pc++`, `mc:=0` |
| 08 | `DEC` | wie `INC`, mit `acc--` |
| 09 | `NULL` | `ins->ab`, `acc:=0`, `acc->db`, `db->ram`, `pc++`, `mc:=0` |
| 10 | `HALT` | `stopp`, `mc:=0` |

`TEST` überspringt bei einem Wert von 0 den nächsten Befehl und überschreibt
dabei den Akkumulator.

### Bonsai-Befehlssatz (`standard_bonsai.mpc` / `.nam`)

Opcodes: 1 `INC`, 2 `DEC`, 3 `JUMP`, 4 `TEST`, 5 `HALT`. `INC` und `DEC` laden den
Wert hier direkt mit `db->acc`. Im Bonsai-Modus blendet `visualize` die Knöpfe
`acc:=0`, `plus` und `minus` aus. `ChangeMode` lädt beim Moduswechsel den
passenden Mikrocode.

Die Befehlsnamen stehen nur in den `.nam`-Dateien und dienen allein der Anzeige.
Bis Dezember 2026 hießen `JUMP`, `TEST` und `HALT` noch `JMP`, `TST` und `HLT`.
Selbst gespeicherte ältere `.nam`-Dateien zeigen weiter die alten Namen.

## Bedienung im Code

| Aktion | Einstieg |
|---|---|
| Makroschritt (ganzer Befehl) | `pb_macro_stepClick`: Mikroschritte, bis `MPC_OP` und `MPC_MC` wieder 0 sind |
| Mikroschritt | `pb_microstepClick` |
| Dauerlauf / Pause | `tm_run` ruft den Makroschritt auf; Intervall `1000 div Position` ms |
| Steuerwerk von Hand | `UserClick`: die `Tag`-Eigenschaft des Knopfs ist die Mikrobefehlsnummer |
| Mikrocode aufzeichnen | `bb_MakroClick` leert 10 Einträge ab der gewählten Adresse; danach hängt `UserClick` jede Aktion an |
| Anzeige aktualisieren | `visualize` → `ShowRAM`, `ShowMPM` |
| Rechner zurücksetzen | `pb_macro_resetClick` (Register und Busse, RAM bleibt) |
| Neues RAM | `pb_NewClick` |

`BlinkShape` wartet in einer Schleife mit `Application.ProcessMessages`, bis
`tm_stop` wieder `true` ist. Während der Animation sind neue Schritte dadurch
gesperrt.

## Dateiformate

Alle Formate sind Textdateien mit einem Wert pro Zeile.

| Endung | Inhalt | Funktionen |
|---|---|---|
| `.ram` | 1000 Zeilen, je `Opcode*1000 + Adresse` | `LOAD_RAM`, `SAVE_RAM` |
| `.bij` | gleiches Format, schaltet in den Bonsai-Modus | `LOAD_RAM` |
| `.bma` | Bonsai-Maschinencode, 5 Zeichen je Zeile (1 Opcode, 4 Adresse/Wert) | `LOAD_RAM_BONSAI`, `SAVE_RAM_BONSAI` |
| `.mpc` | 200 Mikrobefehlsnummern | `LOAD_MPC`, `SAVE_MPC` |
| `.nam` | Befehlsnamen, Zeilennummer (ab 0) = Opcode | `LOAD_MC_Names`, `SAVE_MC_Names` |

Der Export als `.bma` wird von `valid_bonsai_program` geprüft (Länge und
Wertebereiche der Bonsai-Architektur). `bb_SAVE_MPMClick` verhindert das
Überschreiben der Namen `standard` und `standard_bonsai`.

Beispielprogramme: `multiplikation.ram` und `addition.bma`.

`StdFile` sucht die Standarddateien zuerst im aktuellen Ordner, dann neben der
exe. Fehlen sie dort, entpackt die Funktion die eingebettete Kopie nach
`%TEMP%\johnny\`.

## Responsive Layout

1. `FormCreate` wendet das Design an und merkt sich danach mit `RecordLayout`
   rekursiv Position, Größe, Schrifthöhe, Tabellenmaße und Icons jedes Elements
   (`TOrigLayout`).
2. `ApplyScale` rechnet daraus bei jeder Größenänderung neu:
   - Werkzeugleiste gleichmäßig (`ft`), die Buttons bleiben quadratisch.
   - Inhalt in Breite (`fx`) und Höhe (`fy`) getrennt.
   - Schrift nach dem kleineren Faktor, damit Text hineinpasst.
   - Untergrenze aller Faktoren ist 0,4.
3. `ScaleGlyph` skaliert die Icons selbst, bevorzugt aus den `HD_*`-Ressourcen.
4. `DeferredScale` skaliert nach dem Anzeigen noch einmal, weil Windows die
   DPI-Skalierung erst beim Öffnen des Fensters anpasst.

## Grafik und Design

- `RenderBackground` zeichnet Busse, Pfeile, Karten und Beschriftungen über eine
  kleine eigene GDI+-Anbindung (`gdiplus.dll`). Die Koordinaten sind in cm aus
  `Graphiken/Hintergrund.odg` übernommen (Seite 2, `K = 1123 / 29.7` Pixel pro cm).
- `ApplyTheme` setzt einmalig Schriften, gestaltet die drei Tabellen, ersetzt
  die alte Bildlaufleiste durch einen `TTrackBar` (`SpeedBarChange`). Die Überschriften der Gruppenrahmen
  („Macro Code“, „Micro Code“) sind eigene Panels (`MakeGroupTitle`), weil
  Windows die Schriftfarbe von Gruppenrahmen ignoriert.

### Dark Mode

- `FDark` bzw. die globale Variable `DarkModeOn` speichern das aktuelle Design.
  `TC(hell, dunkel)` und `TCA(...)` (ARGB für GDI+) liefern die passende Farbe.
  Alle Zeichenroutinen (`RenderBackground`, `sg_*DrawCell`) nutzen diese Funktionen.
- `ApplyColors` setzt alle Farben, tauscht das Ctrl-Icon (`HD_BITBTN2` bzw.
  `HD_BITBTN2_DARK`) und zeichnet den Hintergrund neu.
- `ThemeNative` schaltet die Windows-eigenen Teile um: dunkle Titelleiste
  (`DwmSetWindowAttribute`, Attribut 20), Buttons und Bildlaufleisten
  (`SetWindowTheme` mit `DarkMode_Explorer`/`DarkMode_CFD`,
  `AllowDarkModeForWindow`) und Kontextmenüs (`SetPreferredAppMode`).
  Die beiden letzten Funktionen sind undokumentiert und werden über ihre
  Ordinalzahlen 133/135/136 aus `uxtheme.dll` importiert (ab Windows 10 1903).
- `ThemeDialog` passt das Fenster „Edit RAM Line“ vor dem Öffnen an.
- `Johnny Options` (`guido_options.pas`) hat keine Windows-Bedienelemente mehr:
  Karten, Schieberegler, Umschalter und Buttons zeichnet der Dialog selbst
  (GDI+ in einen Puffer, Text mit Segoe UI) und wertet Maus und Tastatur selbst
  aus (Enter = OK, Esc = Cancel, Pfeiltasten/Mausrad = Regler). `DarkMode`
  wählt die Farbpalette; die Titelleiste setzt der Dialog in `FormShow` selbst,
  weil `ShowModal` das Fenster neu erzeugt.
- `SetDesign(AClassic, ADark)` (nach **OK** in den Optionen; F2 ruft über
  `ThemeBtnClick` nur hell/dunkel auf) schaltet um und speichert die Wahl
  (`Dark`, `Classic`) in `%LOCALAPPDATA%\Johnny\johnny.ini`. `FormCreate` liest
  sie vor `ApplyTheme`.

### Klassisches Design in `Programm/`

- `FClassic` bzw. die globale Variable `ClassicOn` schalten auf den Metall-Look
  von `Programm_klassisch/` um: Hintergrund, Farben, Schriften, Bildlaufleiste
  `sb_speed` statt `FSpeedBar`, Ctrl-Icon `HD_BITBTN2_CLASSIC` mit
  Kontrollkästchen. Die Funktionen bleiben die der modernen Version.
- `ThemeNative` setzt in Classic `SetWindowTheme(h, ' ', ' ')`, damit die
  Bedienelemente ohne Windows-Design gezeichnet werden wie im Original.
- Die Überschriften der Gruppenrahmen sind auch hier eigene, deckende Panels
  (`MakeClassicTitle`): Mit aktiven Windows-Designs zeichnet die LCL den Text
  eines `TGroupBox` durchsichtig, sodass die Rahmenlinie hindurchläuft.
- `FormCreate` merkt sich das Layout im klassischen Zustand und zusätzlich die
  Tabellenmaße des modernen Designs (`TitleFontHM`, `DefRowHM`), weil die
  automatische Zeilenhöhe von der Schrift abhängt. So stimmt die Darstellung
  auch nach einem Wechsel zur Laufzeit.

### RAM-Tabelle

- `sg_RAMDrawCell` zeichnet jede Zelle selbst. Nur die aktuelle Zeile ist gelb.
- Bereichsauswahl (`goRangeSelect`) ist aus.
- Das Eingabefenster öffnet erst beim Loslassen der Maus (`OnMouseUp`). Beim
  Öffnen in `OnMouseDown` blieb die Tabelle sonst im Zustand „Maus gedrückt“
  und wählte beim Bewegen weiter Zellen aus.
- Nach Auswahl und Scrollen (`OnSelection`, `OnTopLeftChanged`) wird die ganze
  Tabelle neu gezeichnet.

## Lizenzhinweise im Programm

Die GPL v3 verlangt in Abschnitt 5d, dass ein Programm mit Oberfläche die
rechtlichen Hinweise anzeigt. Weil das Startbild abgeschaltet ist, übernehmen
das jetzt zwei andere Stellen:

- `FormCreate` setzt die Titelleiste auf Copyright, „GNU GPL v3, no warranty“
  und „F1: info“.
- `FormKeyDownInfo` fängt die Taste F1 ab (`KeyPreview`) und ruft
  `ShowLegalInfo` auf. Das zeigt den vollständigen Hinweis in einem
  Meldungsfenster.

Die Texte sind auf Englisch und enthalten nur ASCII-Zeichen. So bleiben sie in
der nicht-UTF-8-kodierten Quelldatei korrekt, und sie passen zur übrigen,
englischen Oberfläche.

## Unterschiede zwischen den beiden Versionen

Die Quelldateien unterscheiden sich nur in `guido_main.pas`, `guido.rc`,
`johnny.manifest` und den Icons `hd_BitBtn2.png`/`hd_BitBtn2_dark.png`.
Dark Mode und die Korrekturen an der RAM-Tabelle gibt es nur in `Programm/`. Rechnermodell, Simulation, Dateiformate,
`StdFile` und das responsive Layout (`RecordLayout`, `ApplyScale`,
`ScaleGlyph`) sind in beiden Versionen gleich.

| | `Programm/` (modern) | `Programm_klassisch/` |
|---|---|---|
| Hintergrund (`RenderBackground`) | GDI+ mit Kantenglättung: heller Verlauf, drei Karten, Farbverläufe, weiche Schatten | normale LCL-Zeichenfläche: Metalltextur `metall.jpg`, einfarbige Formen, schwarzer Schatten (erster Durchgang `pass = 0`) |
| Design (`ApplyTheme`) | Farben, Schriften Consolas/Segoe UI, flache Tabellen | nicht vorhanden, Originalfarben und -schriften |
| Geschwindigkeit | `TTrackBar` (`FSpeedBar`) | ursprüngliche Bildlaufleiste `sb_speed` |
| Ctrl-Button | nur Icon, Kontrollkästchen ausgeblendet | Icon und Kontrollkästchen, Icon daher weiter rechts |
| Tabellenzellen | Text senkrecht zentriert | Text oben ausgerichtet wie im Original |
| `johnny.manifest` | DPI-aware und Common Controls 6 (Windows-11-Bedienelemente) | nur DPI-aware |

## Bekannte Eigenheiten

Der Autor des Originals weist im Kopf von `guido_main.pas` selbst darauf hin,
dass der Code nicht für eine Veröffentlichung entworfen wurde. Bezeichner und
Kommentare sind teils deutsch. Es gibt leere Ereignisprozeduren und
auskommentierte alte Fassungen von `LOAD_RAM_BONSAI` und `SAVE_RAM_BONSAI`.
