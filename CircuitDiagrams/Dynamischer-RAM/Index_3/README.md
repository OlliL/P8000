# P8000 Dynamischer RAM (P 8000/DRAM.3), Index 3

Neuzeichnung der Originalunterlagen als SVG und durchsuchbares PDF. Diese Datei nennt alles, was vom Original **abweicht**, und alles, was **nicht sicher** ist.

Stand: 28.12.2026

## Unterlagen

| Unterlage | Vorlage | Art |
|---|---|---|
| Leiterplatte 256 KByte und 1 MByte (Ms 889 215-3, Änderungsstand 3) | Foto des Plans | Neuzeichnung |
| Stückliste | keine | **Rekonstruktion** |

Ein eigener Stromlaufplan für DRAM.3 liegt nicht vor. Der Bestückungsplan verweist auf Ms 889 256-2 (Ordner `Index_1`), dort fehlen aber 3D11 und 15R1.

## Dateien

| Datei | Inhalt |
|---|---|
| `DRAM_Index_3_Leiterplatte.pdf` | Leiterplatte, bestückt, 1 Blatt |
| `DRAM_Index_3_Stueckliste.pdf` | Stückliste (Rekonstruktion), 2 Blätter |
| `svg/` | dieselben Blätter einzeln als SVG |
| `original/` | die Vorlage als PNG (siehe unten) |

Die PDFs enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

Die Vorlage ist ein Foto. Es ist in 16 Graustufen mit weißem Grund umgerechnet, damit es klein und gut lesbar bleibt.

## Geprüft gegen

- **Hardwarehandbuch, Kapitel DRAM:** Belegung des Steckers X1 und die Wickelbrücken der 1-MByte-Karte (Moduladresse 0 bis 3).
- **Fotos** von zwei 1-MByte-Karten: Bestückung und Schaltkreistypen.

## Das haben wir geändert

Die Änderungen stehen mit Datum auch im Korrekturblock des Blatts.

| Unterlage | Original | Neuzeichnung | Begründung |
|---|---|---|---|
| Leiterplatte, Typentabelle | K555Kp11p (74s257) | K531Kp11p (74s257) | Stückliste Index 1 und Fotos; K555 wäre 74LS257 |
| Leiterplatte, Kodierung 1 M Byte, Moduladresse 0, Brücke an Stift 18 | 1XR1 (steht dort zweimal) | 1XR2 | gestanzte Brücke, laut Symbolerklärung 1XR2 bis 4XR2; 1XR1 ist die Wickelbrücke an Stift 16 |
| Leiterplatte, Wertetabelle | C3 = 47 n | 47 p | Stückliste Index 1 (NP0, 47 pF); mit R4 = 3,01 kOhm ergibt das rund 140 ns, mit 47 nF wären es 140 µs |

**Änderungen nur an der Darstellung**

- Im Original scheinen die Lötaugen und Durchkontaktierungen der nackten Platine grau durch. Gezeichnet sind nur die Anschlüsse der Bauteile.
- Namen in engen Lücken der Leiterplatte sind kleiner geschrieben als im Original.
- Unterschriften sind nachgezeichnet, gleiche Namen teils vom selben Zug übernommen.

## So gelassen, obwohl auffällig

| Unterlage | Stelle | Bemerkung |
|---|---|---|
| Leiterplatte | Stützkondensatoren 100 n | Stückliste Index 1: 0,22 µF; vermutlich Änderung zwischen den Ständen |

## Unsichere Lesungen

| Unterlage | Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|---|
| Leiterplatte, Typentabelle 1 M Byte | Speicherschaltkreis | U 61256 DC 12 | „6 DC" durch Lichtreflex kaum lesbar; auf den Fotos sitzen KM41256AP-12 |
| Leiterplatte, Schriftfeld | Tag Konstr. | 10.11. | unscharf |
| Leiterplatte | Namenszüge | nachgezeichnet | nicht sicher lesbar |
