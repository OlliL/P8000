# P8000 Winchester-Disk-Controller (WDC), Index 1

Neuzeichnung der Originalunterlagen als SVG und durchsuchbares PDF. Diese Datei nennt alles, was vom Original **abweicht**, und alles, was **nicht sicher lesbar** war. Alle Korrekturen stehen auch im Korrekturblock des jeweiligen Blattes.

Stand: 28.12.2026

## Unterlagen

| Unterlage | Nummer | Blätter |
|---|---|---|
| Stromlaufplan | Ms 889 433-2, -3, -4 | 9 |
| Leiterplatte, bestückt | Ms 889 432-2 | 1 |
| Leiterplatte, vollständig (mit Ergänzungsleiterplatte und Drahtverbindungen) | Ms 889 091-2 | 1 |
| Stückliste, bestückt | Ms St 889 432-432-4 | 6 |
| Stückliste, vollständig | Ms St 889 091-091-4 | 1 |

Zur Ergänzungsleiterplatte (Ms 889 259-4) liegt keine eigene Zeichnung vor. Sie ist nur in der „Ansicht A" der vollständigen Leiterplatte zu sehen.

## Dateien

| Datei | Inhalt |
|---|---|
| `WDC_Index_1_Leiterplatte.pdf` | Leiterplatte, bestückt, 2 Blätter, „bestückt" und „vollständig" |
| `WDC_Index_1_Stromlaufplan.pdf` | Stromlaufplan, 9 Blätter |
| `WDC_Index_1_Stueckliste.pdf` | Stückliste, 7 Blätter, „bestückt" und „vollständig" |
| `svg/` | dieselben Blätter einzeln als SVG |
| `kicad/` | Stromlaufplan als KiCad-10-Projekt, dazu `WDC.pdf` und die Netzliste `WDC.net` |
| `original/` | die Vorlagen als PNG (siehe unten) |

Die PDFs enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

Die Vorlagen sind lesbar gedreht. Die 1-Bit-Scans sind sonst unverändert. Die Stücklisten und Stromlaufplan Bl. 5 sind in 16 Graustufen mit weißem Grund umgerechnet, damit sie klein und gut lesbar bleiben. Dort ist auch der schwarze Scanrand entfernt. Bl. 5 und 6 der Stückliste haben einen sehr körnigen Grund. Dort sind alle Flächen ohne Schrift weiß gesetzt, die Schrift stammt aus dem Scan und ist nicht nachgezeichnet.

Beim Stromlaufplan Bl. 5 ist der bessere Scan abgelegt. Gezeichnet wurde nach einem kleineren Bild derselben Seite.

## Geprüft gegen

- **Stückliste und Leiterplatte:** Jedes Bauteil der Stückliste ist genau einmal eingezeichnet, bis auf die unten korrigierte Nummer 9D9. Auf der Ergänzungsleiterplatte sitzen 2D20, 1D28, 2D28, C2, 2C4, R5 und 14C9.
- **Platztabelle und Leiterplatte:** Alle Platznummern der Tabelle stimmen mit der Bestückung überein.
- **Stromlaufplan und Stückliste:** Bauteile und Werte verglichen.
- **Pinbelegung:** 150 Gatter und 99 größere Symbole gegen die Datenblätter der Typen geprüft. Ausnahme ist der DL 8127, dessen Anschlüsse nicht gegen ein Datenblatt geprüft sind.
- **Hardwarehandbuch:** Der Anschluss X1 passt Kontakt für Kontakt zum Winchester-Anschluss X8 des 16-Bit-Rechners (Tabelle 3.6-19).
- **Platinenfoto:** Die Typen auf den gut lesbaren Plätzen stimmen, darunter die Plätze der unten genannten Korrekturen. Vereinzelt sitzt ein gleichwertiger Typ (z. B. SN74S86 statt K531LP5P bei D35).

## Das haben wir geändert

| Unterlage | Stelle | Original | Neu | Beleg |
|---|---|---|---|---|
| Stromlaufplan Bl. 1 | 3d4, Inverter mit Eingang 11 | Ausgang 12 | **10** | Pinbelegung DL 004; 12 gehört zum Eingang 13 auf demselben Blatt |
| Stromlaufplan Bl. 2 | d6, Gatter mit Ausgang 8 | Platz 912 | **512** | zwei weitere d6 auf dem Blatt, Leiterplatte |
| Stromlaufplan Bl. 2 | Widerstand 1k an 1d29 | 1r18 | **18r11** | Stückliste: 1r11 bis 20r11 mit 1,00k; 18r11 fehlte sonst, ein r18 gibt es nicht |
| Stromlaufplan Bl. 2 | 1d8 (Ausgang 3) und d10 (Ausgang 6) | mit Negationskreis | **ohne** | Pinbelegung: DL 032 und DL 086 invertieren nicht |
| Stromlaufplan Bl. 3 | 3d15, Eingang 4B | Pin 19 | **13** | Pinbelegung DL 257 (16 Anschlüsse), übrige DL 257 |
| Stromlaufplan Bl. 3 | Signal am Blattrand | /HTY | **/HTV** | gleiches Signal auf Bl. 1 und Bl. 3 |
| Stromlaufplan Bl. 3 | Zähler auf Platz 710 | 8d13 | **4d13** | Leiterplatte: 710 = 4D13; 8d13 ist Platz 210 auf Bl. 8 |
| Stromlaufplan Bl. 6 | /FSE3, Kontakte | C4, C5 | **C4, G5** | C5 gehört zu /FSE2; Bl. 9 nennt G5 |
| Stromlaufplan Bl. 6 | 7d9 | Platz 39 | **33** | Bl. 8 und Leiterplatte; Platz 39 ist 3d2 |
| Stromlaufplan Bl. 7 | WD3, Kontakt | 1B2 | **AB2** | Muster der Nachbarn (AB4 bis AB12) |
| Stromlaufplan Bl. 7 | /E541, Verweis | Bl. 7 | **Bl. 6** | Bl. 7 ist das Blatt selbst; das Signal steht auf Bl. 6 |
| Stromlaufplan Bl. 9 | Zeilen 9 bis 12 | /RD2, RD2, /WD2, WD2 | **/RD3, RD3, /WD3, WD3** | Ausgang derselben Leitungen, Bl. 7 |
| Stromlaufplan Bl. 9 | Signal | /SEEKG | **/SEEKC** | Bl. 6 |
| Stromlaufplan Bl. 9 | Ausgang | /HO | **/MO** | Eingang derselben Leitung, Bl. 6 |
| beide Leiterplatten | Platz 400 | 10D9 | **9D9** | Stückliste (neun DL 074, 1d9 bis 9d9), Stromlaufplan Bl. 6 |

**Änderungen nur an der Darstellung**

- Linien sind gerade gezogen, auch die im Original schräg stehende Ergänzungsleiterplatte.
- Knicke, Lochungen, Flecken und die handschriftlichen Seitenzahlen sind weggelassen.
- Namen in engen Lücken der Leiterplatte sind etwas kleiner geschrieben.
- Stückliste Bl. 5 und 6 stammen aus einem Drucker ohne Vordruck. Sie sind im Layout der übrigen Blätter gesetzt. Die Druckerzeichen „@" am Ende der Anmerkungszeilen fehlen.
- Stückliste Bl. 3, Pos. 30: Das im Original durchgestrichene „uvr" ist weggelassen, es steht dort noch einmal in der nächsten Zeile.

## Auffälligkeiten im Original, so gelassen

**Stromlaufplan**

- Bl. 2 „CR/W" ohne, Bl. 3 mit Querstrich; Bl. 4 und 6 „DR/W" uneinheitlich.
- Bl. 3: Die beiden DL 032 auf Platz 402 haben keinen Namen. Nach Leiterplatte und Stückliste ist es 3d8.
- Bl. 5: Die Tabelle nennt d23 doppelt. /RDY (X4 B25) und 5N (X4 B15) laufen bis an den CA-Bus.
- Bl. 6: HL und FWD liegen am selben Netz.
- Bl. 8: Am Quarz fehlen die Namen zu 47p und 470. Nach der Stückliste sind es 2C4 und R5. Pin 12 von 3d7 fehlt, bei 2d26 (Pin 15) und 1d26 (Pin 6) fehlt der Negationskreis.

**Leiterplatte**

- „5X10" steht zweimal: an der Brücke neben 3D4 und an zwei freien Punkten neben 2D14. Die Stückliste nennt insgesamt 12 Brücken, das passt zu nur einem 5X10.

**Stückliste**

- Bl. 5, Pos. 47: „eduu" statt „edvu".
- Bl. 6 nennt 66 Positionen, aufgeführt sind 65. Pos. 40, 50, 51, 53, 61, 63, 65, 66, 68 und 70 kommen nicht vor.

## KiCad-Fassung

`kicad/WDC.kicad_pro` enthält den Stromlaufplan als KiCad-Projekt. Aufteilung auf die Blätter und Lage der Bauteile folgen dem Original. Symbole und Footprints, die KiCad nicht mitbringt, liegen in `../../P8000.kicad_sym` und `../../P8000.pretty`.

**Anders dargestellt als im Original**

- Blatt 0 ist neu. Es zeigt die Blattübersicht, ganz unbeschaltete Gatter, die Versorgung der Schaltkreise und die Stützkondensatoren. Die Versorgungstabelle von Bl. 5 entfällt dafür.
- Bl. 4 ist lesbar gedreht.
- Die Stecker sind vollständig gezeichnet. Nicht bestückt sind X5 bis X9, XS3 und XFW.
- Der H-Pegel hat zwei Netze: `H1` (17R11, Bl. 1 bis 4) und `H2` (20R11, Bl. 6 bis 8). `H` auf Bl. 1 und 3 ist ein Signal und kein Pegel.
- RD1 bis WD3 des Disk-Anschlusses heißen `XS1_RD` bis `XS3_WD`, weil RD0 bis RD7 schon der Datenbus auf Bl. 4 ist.
- Auf Bl. 8 sind zwei Eingangsnetze unbenutzter Gatter mit „offen“ markiert. Sie sind im Original nirgends angeschlossen. Die Markierung ist kein Bauteil.

**Vom Original abweichend verbunden**

Im Original liegen an zwei Stellen je zwei Ausgänge auf einem Netz. Das kann so nicht arbeiten. In der KiCad-Fassung sind diese Netze getrennt und auf dem Blatt vermerkt:

| Blatt | Original | KiCad-Fassung |
|---|---|---|
| 6 | HL (10D23 Pin 13) und FWD (D11 Pin 13) verbunden | HL führt an 3D29 Pin 1 (/HL), FWD an 3D29 Pin 9 (/FWD) |
| 7 | /CRCBL2 (6D4 Pin 12) und WDI (D27 Pin 12) verbunden | WDI führt an 3D1 Pin 9 und 5D30 Pin 5, /CRCBL2 an die übrigen Eingänge |

Die Trennung folgt aus der Funktion und ist nicht an einer Leiterplatte gemessen.

**Offen**

- TCK (Bl. 2) endet auf Bl. 5 neben Kontakt A21 („Φ") ohne Anschluss. Das ist so übernommen.
- Bl. 7 nennt für die Disk-Leitungen Kontakte eines Feldes XS mit den Reihen A bis C. Die Leiterplatte zeigt dieses Feld nicht. Die Kontakte stehen nur als Text am Blattrand.
- X3 ist auf der Leiterplatte vorhanden, fehlt aber im Stromlaufplan.
- Der Quarz C2 ist im Plan mit 40 MHz angegeben, in der Stückliste mit 13,824 MHz.
- Das Rastermaß von XFW ist geschätzt.

## Unsichere Lesungen

| Unterlage | Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|---|
| Stromlaufplan | Schriftfeld, unteres Datum | 2?.12. | zweite Ziffer |
| Stromlaufplan, Leiterplatte, Stückliste | Namenszüge | nachgezogen | nicht sicher lesbar |
| Stromlaufplan Bl. 6 | Signal an 7d9 | /FWI | auch /FWL möglich |
| Stromlaufplan Bl. 6 | Signal | /FRD | schwach |
| Stromlaufplan Bl. 8 | 8d13, Pin 7 | ohne Kreis | dunkler Fleck |
