# P8000 16-Bit-Rechner, Entwicklungsmuster „GLE" (P 8000/16)

Neuzeichnung der Originalunterlagen als SVG und durchsuchbares PDF. Diese Datei nennt alles, was vom Original **abweicht**, und alles, was **nicht sicher** ist.

Stand: 28.12.2026

## Unterlagen

| Unterlage | Vorlage | Stand laut Schriftfeld |
|---|---|---|
| Stromlaufplan Bl. 1 (CPU, Bustreiber) | Scan | bearbeitet 12.11.86, Änderungen b 20.11.86, c 16.2.87 |
| Stromlaufplan Bl. 2 (Statusdekoder, NMI) | Scan | bearbeitet 11.11.86, Änderungen b 20.11.86, c 16.1.87, d 16.2.87 |
| Bl. 3 bis 14, Leiterplatte, Stückliste | – | **liegen nicht vor** |

## Was ist GLE?

Der Ordnername kommt von der Handschrift „GLE" auf beiden Blättern. So hießen die Geräte der Entwicklungsmusterproduktion vor März 1987. Das Hardwarehandbuch (06/88) schreibt zum 16-Bit-Rechner:

> Die ersten 16-Bit-Rechner wurden im Rahmen einer Entwicklungsmusterproduktion (GLE-Produktion, vor 3/87) gefertigt. Sie bildeten die Grundlage der in die Produktion uebergeleiteten 16-Bit-Rechnerkarten Index 0 und dann weiterentwickelt Index 1.

Die Reihenfolge ist also GLE, Index 0, Index 1, später Index 4. Dazu passen die Daten in den Schriftfeldern (November 1986 bis Februar 1987). Auch vom 8-Bit-Rechner, DRAM, WDC und Terminal gab es GLE-Ausführungen; GLE-Geräte sind laut Handbuch auf dem Typenschild gekennzeichnet.

Wofür die drei Buchstaben stehen, ist nicht belegt: Das Handbuch löst die Abkürzung nicht auf, und auch im Netz war nichts zu finden.

## Dateien

| Datei | Inhalt |
|---|---|
| `16-Bit_GLE_Stromlaufplan.pdf` | Stromlaufplan, 2 Blätter |
| `svg/` | dieselben Blätter einzeln als SVG |
| `original/` | die Vorlagen als PNG (siehe unten) |

Die PDFs enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

Die Vorlagen sind lesbar gedreht. Die Fotos sind in 16 Graustufen mit weißem Grund umgerechnet, damit sie klein und gut lesbar bleiben.

## Das haben wir geändert

Die Änderungen stehen mit Datum auch im Korrekturblock des Blatts. Dieselben Fehler stehen noch in Index 4 und sind dort ebenso berichtigt.

| Blatt | Original | Neuzeichnung | Begründung |
|---|---|---|---|
| 1 | CRLPARITY-, BUSCRLPARITY- | CLRPARITY-, BUSCLRPARITY- | Bl. 9 und 14 (Index 4) sowie der S8000-Plan schreiben CLR |
| 1 | „IAD8" an 3D26 (DS 8286) Pin 9 | gestrichen | Pin 9 ist die Freigabe OE und liegt an BDDATAEN-; die Daten IAD 0 bis 7 liegen an Pin 1 bis 8 |

Auf Bl. 2 ist inhaltlich nichts geändert.

**Änderungen nur an der Darstellung**

- Knicke, Klebestellen, Schatten und Flecken sind weggelassen, Linien gerade gezogen.
- Der linke Blattrand fehlt im Scan. Rahmen, Feldbuchstaben und Eigentumsvermerk sind vom gleichen Vordruck übernommen, die am Scan abgeschnittenen Ränder (rechte Buchstabenspalte, Mittenmarken) vom Stromlaufplan des dynamischen RAM.
- Die Zeichnungen sind aus denen von Index 4 abgeleitet, alle Unterschiede sind am Scan abgelesen. Texte können deshalb um wenige Millimeter anders liegen als im Original.
- Unterschriften und Namenszüge sind auf allen Blättern vom selben Zug übernommen.
- Stempel und die Handschrift „d" und „GLE" liegen in einer eigenen Ebene und sind grau gezeichnet, die Handschrift als normale Schrift. Ihre Farbe ist unbekannt (Scan ohne Farbe).

## So gelassen, obwohl auffällig

| Blatt | Stelle | Bemerkung |
|---|---|---|
| 2 | I/OREF- mit Verweis „(B6,7)" | gemeint ist vermutlich „(Bl.6,7)" |
| 2 | ENAONBDNMI- ohne Blattverweis | in Index 4 steht „(Bl.5)" |

## Unsichere Lesungen

| Blatt | Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|---|
| 1, 2 | Datumsstempel | 13. Juli 1987 | auf beiden Blättern nur teilweise abgedruckt; auf Bl. 1 ist kaum etwas zu erkennen, der Tag ist auch auf Bl. 2 unsicher |
| 2 | 1D14 (DL 032), zweiter Eingang | Pin 12 | verschmiert, sieht wie 14 oder 16 aus; zu Pin 13 und Ausgang 11 gehört Pin 12 (Datenblatt 74LS32, Index 4) |
| 1 | 1N1 an BUSBUSACK- | Pin 8 | Ziffer verschmiert; 8 ist der einzige noch freie Anschluss des Netzwerks |
| 1 | T2WAIT- (Bl.9) | T2WAIT- | die Ziffer 2 sieht wie ein Z aus („TZWAIT-"); Schreibweise nach Index 1 Bl. 9 und Index 4 |
| 1 | IW/R- | IW/R- | der Schrägstrich sieht wie ein I aus („IWIR-") |

## Wichtigste Unterschiede zu Index 4

| Blatt | GLE | Index 4 |
|---|---|---|
| 1 | Register 5D20 (Platz 51), SELSNVIOLREG-, IST3- | nicht mehr auf Bl. 1 |
| 1 | keine Steckleisten | 1P1 bis 4P1 |
| 1 | Widerstände 6R5 und 10R5 (4,7k) | 6R5 entfällt, statt 10R5 Netzwerk 3N1 |
| 1 | Stifte 27XL1 bis 29XL1, Brücke 11XR1 | 11XL1 bis 13XL1, 3XR1 |
| 1 | Treiber in 2D22 (A4/Y4) frei | INT2PHI → BUS2CLOCK |
| 2 | SEGTACK über 3D6, INSTFETCH1STWD- | nicht mehr auf Bl. 2 |
| 2 | 3D3 an X3: A2 und B2, Stifte 38XL1 und 39XL1 | LED-Logik mit 5D7, X2: A13, X3: A2 |
| 2 | Treiber in 9D22 (A1/Y1) frei | BUSNVIACK- |
| 2 | keine Steckleisten | 5P1 und 6P1 |
