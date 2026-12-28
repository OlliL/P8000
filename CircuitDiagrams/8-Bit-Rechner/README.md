# P8000 8-Bit-Rechner, Index 1 (P 8000/8.1)

Neuzeichnung der Originalunterlagen als SVG und durchsuchbares PDF. Diese Datei nennt alles, was vom Original **abweicht**, und alles, was **nicht sicher** ist.

Stand: 28.12.2026

## Unterlagen

| Unterlage | Vorlage | Art |
|---|---|---|
| Stromlaufplan Bl. 1 bis 4 (Ms 889 254) | Scans | Neuzeichnung |
| Leiterplatte, bestückt (Ms 889 211-2) | Scan | Neuzeichnung |
| Stückliste, 8 Blätter (Ms st 889211-211-4) | Scans | Neuzeichnung |

## Dateien

| Datei | Inhalt |
|---|---|
| `8-Bit_Leiterplatte.pdf` | Leiterplatte, bestückt, 1 Blatt |
| `8-Bit_Stromlaufplan.pdf` | Stromlaufplan, 4 Blätter |
| `8-Bit_Stueckliste.pdf` | Stückliste, 8 Blätter |
| `svg/` | dieselben Blätter einzeln als SVG |
| `kicad/` | Stromlaufplan als KiCad-10-Projekt, dazu `8-Bit_Rechner.pdf` und die Netzliste `8-Bit_Rechner.net` |
| `original/` | die Vorlagen als PNG (siehe unten) |

Die PDFs enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

Die Vorlagen sind lesbar gedreht. Die 1-Bit-Scans sind sonst unverändert. Die Stücklisten sind in 16 Graustufen mit weißem Grund umgerechnet, damit sie klein und gut lesbar bleiben. Dort ist auch der schwarze Scanrand entfernt. Bl. 8 der Stückliste hat einen sehr körnigen Grund. Dort sind alle Flächen ohne Schrift weiß gesetzt, die Schrift stammt aus dem Scan und ist nicht nachgezeichnet.

## Geprüft gegen

- **Untereinander:** Alle Bauteilnamen in Stromlaufplan, Stückliste und Leiterplatte verglichen, dazu Mengen und Platznummern. Auffälligkeiten stehen unten.
- **Standard-Pinbelegungen:** TTL-Schaltkreise, U880-Familie, U 8272 und Speicher. Nicht geprüft sind D 461, MB 111 und DL 8127.
- **Hardwarehandbuch, Kapitel 3.3:** Belegung der Stecker X1 bis X8 und X10 bis X13, E/A-Adressen, Prioritätskette, Wickelfelder XP6 und XP8.
- **MON8-Quellen:** E/A-Adressen, soweit dort festgelegt.
- **Foto einer Karte:** Die lesbaren Typen passen zu Name, Platz und Stückliste. Einzelne Typen anderer Hersteller sind gleichwertig (z. B. SN75154N für K 170 UP 2, Zilog Z0765 für U 8272).

## Das haben wir geändert

Änderungen an Stromlaufplan und Leiterplatte stehen mit Datum auch im Korrekturblock des Blatts, links unten am Schriftfeld.

| Unterlage | Original | Neuzeichnung | Begründung |
|---|---|---|---|
| Stromlaufplan Bl. 1 | 1D18 Pin 5 „E2" ohne Überstrich | mit Überstrich | Eingang ist invertiert, der Kreis ist gezeichnet; bei 2D18 steht der Überstrich |
| Stromlaufplan Bl. 1, unten | 2D1 (Pin 12, 13 → 11) als freies Gatter | gelöscht | das Gatter ist auf demselben Blatt in Benutzung |
| Stromlaufplan Bl. 1, unten | 7D4 (Pin 13 → 12) als freies Gatter | gelöscht | das Gatter ist auf Bl. 4 in Benutzung (DMA) |
| Stromlaufplan Bl. 4 | 1D37 (Eingänge 9, 10), Ausgang ohne Pin-Nr. | Pin 8 ergänzt | Die Ausgänge 1, 7 und 14 sind vergeben |
| Leiterplatte, Rastertabelle | 1C5 - 111C5 | 1C5 - 64C5 | es gibt nur 64 (Stückliste und Bestückung) |
| Stückliste Bl. 2, Pos. 20 | 1d13-3d14 | 1d14-3d14 | 3 Stück; D13 ist Pos. 19 |

**Änderungen nur an der Darstellung**

- Knicke, Lochung und Flecken sind weggelassen, Linien gerade gezogen.
- Der rechte Blattrand ist auf den A2-Scans abgeschnitten. Buchstabenspalte und Mittenmarken sind vom gleichen Vordruck des Stromlaufplans „dynamischer RAM" ergänzt.
- Stromlaufplan Bl. 3 hat einen eigenen Vordruck ohne Feldeinteilung. Der abgeschnittene rechte und untere Rand ist ergänzt.
- Bl. 3: „CE-" bei CE-PIO0 liegt im Original unter der Lochverstärkung und ist ergänzt.
- Leiterplatte: Der Eigentumsvermerk links steht so wie auf den anderen A2-Blättern. Im Scan ist er angeschnitten und etwas anders formuliert.
- Leiterplatte: Namen in engen Lücken sind kleiner geschrieben als im Original.
- Stückliste Bl. 3, Pos. 30: Eine von Hand unkenntlich gemachte Klammer (vermutlich „(udssr)") ist weggelassen.
- Stückliste Bl. 8: Das Layout ist an die Blätter 1 bis 7 angeglichen. „Lt. Aen 317274" steht im Feld „Ersatz für/durch".
- Stückliste: Die Prüfpunkte in Spalte E/V sind weggelassen.
- Unterschriften und Namenszüge sind nachgezeichnet, gleiche Namen teils vom selben Zug übernommen.

## So gelassen, obwohl auffällig

| Unterlage | Stelle | Bemerkung |
|---|---|---|
| Stromlaufplan Bl. 4 | MO0 an x8:B6 | die Leiterplatte verlangt „Anschluß B6 trennen!", das Handbuch nennt B6 bei Index 1 frei |
| Stückliste | Pos. 75 und R19 fehlen | Lücke im Original, auch auf der Leiterplatte gibt es kein R19 |
| Stückliste Bl. 8, Pos. 93 | R21 dreimal | Absicht: Wert wird beim Abgleich ausgewählt |

## KiCad-Fassung

`kicad/8-Bit_Rechner.kicad_pro` enthält Bl. 1 bis 4 und davor ein Übersichtsblatt mit freien Gattern, Versorgung und Stützkondensatoren. Symbole und Footprints, die KiCad nicht mitbringt, liegen in `../P8000.kicad_sym` und `../P8000.pretty`.

Unterschiede zum gezeichneten Stromlaufplan:

- **Symbole:** Schaltkreise haben die Symbole und Pin-Namen der westlichen Originale. Der angezeigte Wert ist der Typ der Stückliste, der westliche Typ steht in einem eigenen Feld.
- **Stecker:** X1 bis X13 sind vollständig gezeichnet. Die Signalnamen an X1 bis X7 (z. B. `X7_RD`) folgen den Kurzzeichen des Hardwarehandbuchs, teils gekürzt.
- **CPU-Seite von 1D20:** Die Signale heißen dort IM1, IMREQ, IIORQ, IRD, IWR und IRFSH. Im Original tragen beide Seiten des Treibers dieselben Namen, KiCad würde sie sonst verbinden.
- **DRQ-FDC:** im Original auf Bl. 1 mit und auf Bl. 4 ohne Überstrich, hier ein gemeinsames Signal mit Überstrich.
- **EPROM 1D36, 2D36:** 2732 auf 28-poligem Platz. Die Pin-Nummern sind die des 2732, die zusätzlichen Löcher stehen in Klammern.

Angenommen, nicht belegt:

- Loch 28 der EPROM-Plätze liegt an +5 V.
- XP7: Bohrdurchmesser und Lage von Pin 1. Raster und Lötaugen sind vom Foto abgemessen.
- SS219D: Ein westlicher Vergleichstyp ist nicht bekannt.

## Wickelfelder

| Feld | Stromlaufplan | Leiterplatte (Tabelle) | Hardwarehandbuch, Index 1 |
|---|---|---|---|
| XP6 | Bl. 3, Brücke 4XR2 | 1-2 | 1-2, Trennstelle der Prioritätskette |
| XP8 | Bl. 1, Stifte 1 bis 9 | 2-3, 5-6, 8-9 | 2-3, 5-6, 8-9 bei interner Takteinspeisung |
| XP2 | Bl. 2, Brücke 1XR1 | 3-4 | nicht genannt |
| XP1, XP5 | keine Beschriftung | 3-4 | nicht genannt |
| XP7 | Bl. 4, Betriebsspannungen: 1 = +12 V, 2 = +5 V, 3 = GND, 4 = -12 V | nicht genannt | nicht genannt |

- **XP7:** Die Ziffer ist im Scan nicht ganz eindeutig, „XP1" scheidet aber aus: Nach der Tabelle ist XP1 mit 3-4 gebrückt, das wäre hier ein Kurzschluss von GND nach -12 V. Bei Index 3 heißt ein anderes Feld XP7 (Taktversorgung, 3 Stifte).
- **XP7 auf der Karte:** Das Foto zeigt neben X12 vier Paare großer, unbestückter Lötaugen. Sie passen zu den vier Punkten von XP7, vermutlich eine zweite Anschlussstelle für die Betriebsspannungen. Beschriftet sind sie nicht; Leiterplattenzeichnung, Stückliste und Handbuch enthalten nichts dazu.
- **Namen der Brücken:** Die Tabelle auf der Leiterplatte nennt sie XR1, XR2, XR5, XR6 und 1XR8 bis 3XR8. Zeichnung und Stückliste zählen anders: 1XR1 bis 4XR1 und 1XR2 bis 4XR2. Beides ist so gelassen.

## Unsichere Lesungen

| Unterlage | Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|---|
| Stromlaufplan Bl. 1 | Schriftfeld „Ers. für gl. Nr. Ausg." | (b) | Buchstabe |
| Stromlaufplan Bl. 3 | Schriftfeld, Blatt / Anz. | Bl. 12 / ? | Anzahl unlesbar |
| Stromlaufplan Bl. 4 | Pull-up an 2D21 Pin 13 | 7R2 | im Scan auch als 1R2 lesbar; 1R2 gibt es an anderer Stelle, 7R2 sitzt neben 2D21 |
| Stromlaufplan Bl. 4 | Kondensator bei 2C7 | 12C5 | die 1 fällt mit der Leitung zusammen; 2C5 gibt es an anderer Stelle |
| Stromlaufplan Bl. 4 | TS an X8 | x8:A1 | im Scan wie A7; das Handbuch nennt A1 |
| Stromlaufplan Bl. 4 | 1C3, 64C5 | wie genannt | schwach gedruckt |
| Leiterplatte | 1XR2, 2D1 | wie genannt | im Scan auch als 4XR2 und 2D7 lesbar |
| Stückliste | Stoff-Nr. Pos. 59 und 62 | 32938… | die 8 ist schwach gedruckt |
| alle | Namenszüge im Schriftfeld | nachgezeichnet | nicht sicher lesbar |
