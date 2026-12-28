# P8000 Winchester-Disk-Controller (WDC), Index 3

Neuzeichnung der Originalunterlagen als SVG und durchsuchbares PDF. Diese Datei nennt alles, was vom Original **abweicht**, und alles, was **nicht sicher lesbar** war. Alle Korrekturen stehen auch im Korrekturblock des jeweiligen Blattes.

Stand: 28.12.2026

## Unterlagen

| Unterlage | Nummer | Blätter |
|---|---|---|
| Stromlaufplan | Ms 889 433-3 | 1, 2, 4, 7, 8 und 9 von 9 |

**Es fehlen:** Stromlaufplan Bl. 3, 5 und 6, Leiterplatte und Stückliste. Diese Unterlagen liegen für Index 3 nicht vor und sind nicht nachempfunden. Die Fassung von Index 1 liegt im Ordner `Index_1`, sie gilt für Index 3 nicht unverändert.

Vorlage waren Fotos, keine Scans. An einigen Blättern ist der Rand abgeschnitten:

- Bl. 4, oberer Rand: Teile der Signalnamen an X5 und der Blattverweise sind nach Index 1 ergänzt.
- Bl. 7, unterer Rand: Teile des Schriftfelds sind nach Index 1 ergänzt.
- Die Blattrahmen sind nach den vollständigen Vorlagen gesetzt.

## Dateien

| Datei | Inhalt |
|---|---|
| `WDC_Index_3_Stromlaufplan.pdf` | Stromlaufplan, 6 Blätter |
| `svg/` | dieselben Blätter einzeln als SVG |
| `original/` | die Vorlagen als PNG (siehe unten) |

Die PDFs enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

Die Vorlagen sind lesbar gedreht. Die Fotos sind in 16 Graustufen mit weißem Grund umgerechnet, damit sie klein und gut lesbar bleiben.

## Geprüft gegen

- **Foto der Vorlage:** Jedes Blatt nach dem Zeichnen mit dem Foto verglichen.
- **Pinbelegung:** 85 Gatter und 58 größere Symbole gegen die Datenblätter der Typen geprüft, kein Gatter ist doppelt verwendet. Ausnahme ist der DL 8127, dessen Anschlüsse nicht gegen ein Datenblatt geprüft sind.
- **Index 1:** Alle Unterschiede einzeln am Foto nachgesehen.
- **Platinenfoto:** Auf Platz 38 sitzt dort ein AMZ 8127. Das ist die Ersatzbestückung, die Bl. 8 beschreibt. Die meisten anderen Aufdrucke sind auf dem Foto zu klein für einen Vergleich.

Ohne Stückliste und Leiterplatte konnten Bauteilwerte und Platznummern nur zwischen den vorhandenen Blättern und mit Index 1 verglichen werden. Verweise auf Bl. 3, 5 und 6 sind nicht prüfbar.

## Das haben wir geändert

| Stelle | Original | Neu | Beleg |
|---|---|---|---|
| Bl. 1, 3d4, Inverter mit Eingang 11 | Ausgang 12 | **10** | Pinbelegung DL 004; 12 gehört zum Eingang 13 auf demselben Blatt |
| Bl. 2, d6, Gatter mit Ausgang 8 | Platz 912 | **512** | zwei weitere d6 auf dem Blatt; Leiterplatte Index 1 |
| Bl. 2, Widerstand 1k an 1d29 | 1r18 | **18r11** | Stückliste Index 1: 1r11 bis 20r11 mit 1,00k, ein r18 gibt es nicht |
| Bl. 2, 1d8 (Ausgang 3) und d10 (Ausgang 6) | mit Negationskreis | **ohne** | Pinbelegung: DL 032 und DL 086 invertieren nicht |
| Bl. 7, 10d30 | DL 195 | **DL 295** | Anschlüsse 8 (OE) und 9 (TV) passen nur zum DL 295; alle anderen Schieberegister heißen so |
| Bl. 7, WD3, Kontakt | 1B2 | **AB2** | Muster der Nachbarn (AB4 bis AB12) |
| Bl. 7, /E541, Verweis | Bl. 7 | **Bl. 6** | Bl. 7 ist das Blatt selbst; in Index 1 steht das Signal auf Bl. 6 |
| Bl. 9, Zeilen 9 bis 12 | /RD2, RD2, /WD2, WD2 | **/RD3, RD3, /WD3, WD3** | Ausgang derselben Leitungen, Bl. 7 |
| Bl. 9, Signal | /SEEKG | **/SEEKC** | Ausgang derselben Leitung |
| Bl. 9, Ausgang | /HO | **/MO** | Eingang derselben Leitung |

**Änderungen nur an der Darstellung**

- Linien sind gerade gezogen. Knicke, Lochungen, Flecken und handschriftliche Seitenzahlen sind weggelassen.
- Bl. 1: „nnicht bestückt" steht als „nicht bestückt".
- Bl. 8: „kΩ" ist als „kOhm" geschrieben, weil die Zeichenschrift kein Ω hat.

## Unterschiede zu Index 1

| Blatt | Neu in Index 3 |
|---|---|
| 1 | RESET high-aktiv an X1C 13 und X1E A5; zusätzliche Anschlussspalte X1K; GND auch an B6 und B10; Bestückungsvarianten X1C/X1E/X1K; zwei freie Gatter 3d8 |
| 2 | anderer Taktgenerator mit 5d1, T1 und XP3/XP4; Takt wahlweise über /CTCK von Bl. 8; Brücken 4xr10 bis 7xr10; Hinweis zu X6 |
| 4 | Schieberegister DL 295 statt D 195; Hinweis zu X5 und X7 |
| 7 | Schieberegister DL 295 statt D 195; /TVDEL über zwei Inverter 5d4; Brücke 1xr10 gesteckt; /RST kommt von Bl. 8 |
| 8 | Rücksetzschaltung über den DL 8127 mit /PRÜFRES und C2; nachrüstbarer Taktverstärker mit T1; /CTCK; ESSR-Flipflop 3d28 (S 74) statt 1d26; 1d26 statt 3d26; einfachere Auswahllogik am Eingang; Hinweis zur Ersatzbestückung AMZ 8127 |
| 9 | XS2 nicht bestückt |

## Auffälligkeiten im Original, so gelassen

- Bl. 7: /TVD verweist auch auf Bl. 8, kommt dort aber nicht vor.
- Bl. 8: Bei 2d26 fehlt an Pin 15 der Negationskreis. Der Pfeil an 7d9 Pin 13 hat kein „H".
- Bl. 2 und 8: Der Transistor T1 heißt auf Bl. 2 „SC 307", auf Bl. 8 „KT 326 (SC307d)".

## Unsichere Lesungen

| Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|
| Schriftfeld, unteres Datum | 2?.12. | zweite Ziffer |
| Schriftfeld, Namenszüge | nachgezogen | nicht sicher lesbar, bei Änderung 2 vermutlich „Zipp" |
| Schriftfeld, „Ers. für gl. Nr." | (Ø) | schwach |
| Bl. 1, 1d9 | Pins 11 und 13 | nur „1" und „3" erkennbar, wie Index 1 gezeichnet |
| Bl. 2, Fußnote zu X6 | X8 (Bl. 6) | Blattnummer |
| Bl. 8, RESET und /PRÜFRES | Bl. 6 und Bl. 5 | Ziffern sehr klein, 5 und 6 kaum zu unterscheiden |
