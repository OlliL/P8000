# P8000 Dynamischer RAM (P 8000/DRAM), Index 1

Neuzeichnung der Originalunterlagen als SVG und durchsuchbares PDF. Diese Datei nennt alles, was vom Original **abweicht**, und alles, was **nicht sicher** ist.

Stand: 28.12.2026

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
