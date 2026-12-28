# P8000 Dynamischer RAM (P 8000/DRAM), Index 1

Neuzeichnung der Originalunterlagen als SVG und durchsuchbares PDF. Diese Datei nennt alles, was vom Original **abweicht**, und alles, was **nicht sicher** ist.

Stand: 29.12.2026

## Unterlagen

| Unterlage | Vorlage | Art |
|---|---|---|
| Stromlaufplan (Ms 889 256-2) | Scan | Neuzeichnung |
| Leiterplatte 256 KByte, bestückt (Ms 889 215-3, Änderungsstand 1) | Scan | Neuzeichnung |
| Stückliste, 3 Blätter (Ms st 889215-215-4) | Scans | Neuzeichnung |

Der spätere Stand DRAM.3 (256 KByte und 1 MByte) liegt im Ordner `Index_3`.

## Dateien

| Datei | Inhalt |
|---|---|
| `DRAM_Index_1_Leiterplatte.pdf` | Leiterplatte, bestückt, 1 Blatt |
| `DRAM_Index_1_Stromlaufplan.pdf` | Stromlaufplan, 1 Blatt |
| `DRAM_Index_1_Stueckliste.pdf` | Stückliste, 3 Blätter |
| `svg/` | dieselben Blätter einzeln als SVG |
| `kicad/` | Stromlaufplan als KiCad-10-Projekt, dazu `DRAM.pdf` und die Netzliste `DRAM.net` (siehe „KiCad-Fassung“) |
| `original/` | die Vorlagen als PNG (siehe unten) |

Die PDFs enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

Die Vorlagen sind lesbar gedreht. Die 1-Bit-Scans sind sonst unverändert. Die Stücklisten sind in 16 Graustufen mit weißem Grund umgerechnet, damit sie klein und gut lesbar bleiben. Dort ist auch der schwarze Scanrand entfernt. Bl. 3 der Stückliste hat einen sehr körnigen Grund. Dort sind alle Flächen ohne Schrift weiß gesetzt, die Schrift stammt aus dem Scan und ist nicht nachgezeichnet.

## Geprüft gegen

- **Untereinander:** Alle Bauteilnamen in Stromlaufplan, Stückliste und Leiterplatte stimmen überein, ebenso die Mengen.
- **Standard-Pinbelegungen:** alle Schaltkreise des Stromlaufplans.
- **Hardwarehandbuch, Kapitel DRAM:** Belegung des Steckers X1.
- **Fotos** von zwei 256-KByte-Karten: Bestückung und Schaltkreistypen.

## Das haben wir geändert

Die Änderungen stehen mit Datum auch im Korrekturblock des Blatts.

| Unterlage | Original | Neuzeichnung | Begründung |
|---|---|---|---|
| Stromlaufplan, Platz 40 | zusätzlich „18D14" | gelöscht | 18D14 sitzt auf Platz 70, Platz 40 ist 27D14 (Leiterplatte) |
| Leiterplatte 256 K, Rastertabelle | 1C2-57C2, zusammen 59 Stück | 1C2-21C2, 23 Stück | Stückliste, Stromlaufplan und Fotos: 21 Stück |
| Leiterplatte 256 K, Typentabelle | K555Kp11p (74s257) | K531Kp11p (74s257) | Stückliste und Fotos; K555 wäre 74LS257 |
| Leiterplatte 256 K, beide Achsen | 101,16 | 101,6 | 40 x 2,54 mm |

**Änderungen nur an der Darstellung**

- Knicke, Lochung, Flecken und Abhakstriche sind weggelassen, Linien gerade gezogen.
- Handschriftliche Nummern im Stromlaufplan liegen auf der Ebene „Notizen" und lassen sich ausblenden.
- Namen in engen Lücken der Leiterplatte sind kleiner geschrieben als im Original.
- Stückliste Bl. 3 hat im Original einen anderen Vordruck. Das Layout ist an Bl. 1 und 2 angeglichen.
- Unterschriften sind nachgezeichnet, gleiche Namen teils vom selben Zug übernommen.

## So gelassen, obwohl auffällig

| Unterlage | Stelle | Bemerkung |
|---|---|---|
| Stromlaufplan | CLR-PAR- an X1:B24 | das Handbuch schreibt CL_PAR- |
| Stützkondensatoren 1C2-21C2 | Stückliste: 0,22 µF, Index 3 (DRAM.3): 100 n | vermutlich Änderung zwischen den Ständen |

## Unsichere Lesungen

| Unterlage | Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|---|
| Stromlaufplan | Platz-Nr. von 2D50 | 10 | im Falz beschädigt, Wert aus der Leiterplatte |
| alle | Namenszüge | nachgezeichnet | nicht sicher lesbar |

## KiCad-Fassung

`kicad/DRAM.kicad_pro` enthält den Stromlaufplan auf zwei Blättern und davor ein Übersichtsblatt mit der Versorgung der Gatter, den freien Gattern und den Stützkondensatoren C1 und 1C2 bis 21C2. Bl. 2 zeigt die Speichermatrix 1D14 bis 36D14 mit den Datentreibern 1D52 bis 4D52, Bl. 1 alles andere. Symbole und Footprints, die KiCad nicht mitbringt, liegen in `../../P8000.kicad_sym` und `../../P8000.pretty`.

Gegenüber dem Original ist nur die Darstellung anders:

- Das Original hat ein Blatt (A2). Hier sind es zwei, weil alle 36 Speicherschaltkreise einzeln und vollständig gezeichnet sind. Paritätsprüfung und Fehlerspeicher stehen deshalb auf Bl. 1 rechts statt unter der Matrix.
- Die Kondensatoren 1C2 bis 21C2 sind einzeln gezeichnet und stehen mit C1 und den freien Gattern auf dem Übersichtsblatt.
- X1 ist als ganzer Stecker gezeichnet, im Original stehen die Kontakte verteilt am Rand.
- Die Verweiskreise 1 bis 4 sind Fahnen mit dem Signalnamen (MWR-, MRD-, LBE, HBE).
- Die Leitungen der Speicheradresse heißen MA1 bis MA8, die der Daten DI0 bis DI15 und DO0 bis DO15. Im Original stehen dort nur Ziffern. DIPL, DOPL, DIPH und DOPH (Paritätsbit für Low- und High-Byte) sind eigene Namen, im Original sind diese Leitungen unbenannt.
- An 1D11 und 2D11 liegt Teil 4 über Teil 3, das gibt das KiCad-Symbol vor.

Die Netzliste ist gegen die Neuzeichnung geprüft, die Belegung von X1 gegen das Hardwarehandbuch, die Bauteile gegen die Stückliste.
