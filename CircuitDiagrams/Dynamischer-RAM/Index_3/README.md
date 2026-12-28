# P8000 Dynamischer RAM (P 8000/DRAM.3), Index 3

Neuzeichnung der Originalunterlagen als SVG und durchsuchbares PDF. Diese Datei nennt alles, was vom Original **abweicht**, und alles, was **nicht sicher** ist.

Stand: 29.12.2026

## Unterlagen

| Unterlage | Vorlage | Art |
|---|---|---|
| Leiterplatte 256 KByte und 1 MByte (Ms 889 215-3, Änderungsstand 3) | Foto des Plans | Neuzeichnung |
| Stückliste | keine | **Rekonstruktion** |

Ein eigener Stromlaufplan für DRAM.3 liegt nicht vor. Der Bestückungsplan verweist auf Ms 889 256-2 (Ordner `Index_1`), dort fehlen aber 3D11 und 15R1. Der Stromlaufplan in `kicad/` ist deshalb **abgeleitet** (siehe „KiCad-Fassung“).

## Dateien

| Datei | Inhalt |
|---|---|
| `DRAM_Index_3_Leiterplatte.pdf` | Leiterplatte, bestückt, 1 Blatt |
| `DRAM_Index_3_Stueckliste.pdf` | Stückliste (Rekonstruktion), 2 Blätter |
| `svg/` | dieselben Blätter einzeln als SVG |
| `kicad/` | abgeleiteter Stromlaufplan der 1-MByte-Karte als KiCad-10-Projekt, dazu `DRAM.pdf` und die Netzliste `DRAM.net` |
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

## KiCad-Fassung

`kicad/DRAM.kicad_pro` enthält den Stromlaufplan der 1-MByte-Karte. **Er ist keine Neuzeichnung eines Originals**, sondern abgeleitet aus:

- dem Stromlaufplan Ms 889 256-2 (KiCad-Fassung im Ordner `Index_1`), von dort stammen auch Aufbau und Lage der Bauteile,
- dem älteren gEDA-Plan der 1-MByte-Karte,
- Aufnahmen beider Seiten einer 1-MByte-Leiterplatte (889132 L3/B3),
- dem Bestückungsplan Ms 889 215-3 (Bauteile, Werte, Brücken).

Symbole und Footprints, die KiCad nicht mitbringt, liegen in `../../P8000.kicad_sym` und `../../P8000.pretty`.

**Unterschiede zu Index 1**

- 3D11 (Platz 13) schaltet A18 und A19 auf eine neunte Adressleitung. Sie heißt hier MA9 und führt über 15R1 an Pin 1 aller Speicher.
- Speicher 256 K x 1 statt 64 K x 1.
- A18 und A19 gehören nicht zur Moduladresse. Die Stifte 18 und 17 liegen über 1XR2 und 2XR2 an zwei zusätzlichen Stiften mit +5 V.
- 1C2 bis 21C2 sind ungepolt (100 n, auf den Aufnahmen Keramik).

**Was belegt ist**

| Stelle | Beleg |
|---|---|
| Logik wie Index 1 | auf der Lötseite keine Abweichung gefunden; Bahnen unter den Schaltkreisen sind nicht zu sehen |
| 15R1 an Pin 1 der Speicher, 3D11 Pin 3 an A18 | Bahnen sichtbar |
| 3D11 Pin 4 an 15R1 | Bahn von 15R1 bis unter 3D11 sichtbar (zwischen Pin 10 und 11), Anfang verdeckt; Pin 4 folgt aus Bahnführung und Funktion, der gEDA-Plan zeigt dasselbe |
| 3D11 Pin 2 an A19 | Bahn teilweise verdeckt; folgt aus Bahnführung und Funktion, der gEDA-Plan zeigt dasselbe |
| 3D11 Pin 1 an MUX-, Pin 15 an GND | folgt aus der Funktion, der gEDA-Plan zeigt dasselbe |
| 3D11 Pin 5, 6, 10, 11, 13, 14 offen | gEDA-Plan; außen keine Bahn zu sehen. **Nicht gemessen**, sie könnten über die Innenlage an GND oder +5 V liegen. Für die Funktion ohne Bedeutung |
| Brücken | Bestückungsplan, Moduladresse 0 |

Bei der 256-KByte-Karte entfallen 3D11 und 15R1, die Speicher sind U2164C20 und die Brücken anders gesteckt (Bestückungsplan).
