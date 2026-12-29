# P8000 Stromversorgung, Steuerteil 5V/12V

Neuzeichnung der Originalunterlagen als SVG und durchsuchbares PDF. Diese Datei nennt alles, was vom Original **abweicht**, und alles, was **nicht sicher** ist.

Stand: 29.12.2026

## Unterlagen

| Unterlage | Vorlage | Art |
|---|---|---|
| Stromlaufplan (Ms 889 235-3) | Scan | Neuzeichnung |
| Leiterplatte, bestückt (Ms 889 234-3, Änderungsstand 1) | Scan | Neuzeichnung |
| Stückliste, 5 Blätter (Ms st 889234-234-4) | Scans | Neuzeichnung |

## Dateien

| Datei | Inhalt |
|---|---|
| `Steuerteil_P8000_Leiterplatte.pdf` | Leiterplatte, bestückt, 1 Blatt |
| `Steuerteil_P8000_Stromlaufplan.pdf` | Stromlaufplan, 1 Blatt |
| `Steuerteil_P8000_Stueckliste.pdf` | Stückliste, 5 Blätter |
| `svg/` | dieselben Blätter einzeln als SVG |
| `kicad/` | Stromlaufplan als KiCad-10-Projekt, dazu `Steuerteil.pdf` und die Netzliste `Steuerteil.net` (siehe „KiCad-Fassung“) |
| `original/` | die Vorlagen als PNG (siehe unten) |

Die PDFs enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

Die Vorlagen sind lesbar gedreht. Die 1-Bit-Scans sind sonst unverändert. Die Stücklisten sind in 16 Graustufen mit weißem Grund umgerechnet, damit sie klein und gut lesbar bleiben. Dort ist auch der schwarze Scanrand entfernt. Bl. 5 der Stückliste hat einen sehr körnigen Grund. Dort sind alle Flächen ohne Schrift weiß gesetzt, die Schrift stammt aus dem Scan und ist nicht nachgezeichnet.

## Geprüft gegen

- **Untereinander:** Alle Bauteilnamen in Stromlaufplan, Stückliste und Leiterplatte stimmen überein. Die Rastertabelle der Leiterplatte passt in Anzahl und Lochabstand zu den gezeichneten Bauteilen.
- **Hardwarehandbuch, Kapitel Stromversorgung:** zwei gleiche Steuerteile auf eigenen Leiterkarten, je eines für 5 V und 12 V.

Fotos der Baugruppe lagen nicht vor. D1 (B 260 D) entspricht dem TDA1060. Die Anschlüsse von D2 (B 2765 D) stimmen mit dem Siemens-Datenblatt des TAA2765 überein. Für D1 lag kein vollständiges Datenblatt vor: Die Funktionen der Anschlüsse passen zu einem Philips-Aufsatz über den TDA1060, Anschluss 14 (Emitter) und 15 (Kollektor) sind nur indirekt belegt.

## Das haben wir geändert

Am Inhalt nichts.

**Änderungen nur an der Darstellung**

- Knicke, Flecken und Abhakstriche sind weggelassen, Linien gerade gezogen.
- Namen in engen Lücken sind kleiner geschrieben oder leicht verschoben.
- Stücklistenblätter mit anderem Druckvordruck sind an das Layout der übrigen Blätter angeglichen.
- Unterschriften sind nachgezeichnet, gleiche Namen teils vom selben Zug übernommen.

## KiCad-Fassung

`kicad/Steuerteil.kicad_pro` enthält den Stromlaufplan auf einem Blatt (A3). Anordnung, Namen, Werte und Verbindungen sind wie im Original. Symbole und Footprints, die KiCad nicht mitbringt, liegen in `../../P8000.kicad_sym` und `../../P8000.pretty`.

**Anders dargestellt als im Original**

- Wo sich vier Leitungen in einem Punkt treffen, sind sie um ein kleines Stück versetzt.
- Die Kontakte A3, A7, A9, C7 und C9 von XS1 kommen im Original nicht vor. Sie sind als unbenutzt gezeichnet.
- 23XL1 bis 26XL1 sind die Lötösen für die Drahtenden von T1 und haben keinen eigenen Footprint.

**Angenommen, vor einem Leiterplattenentwurf zu prüfen**

KiCad braucht Anschlussnummern, das Original nennt sie nur für D1 und D2.

| Bauteil | Angenommen |
|---|---|
| U1, U2 (MB104) | Belegung wie CNY17 |
| Transistoren, VD9 (KT201/100), D3 (B589NP) | Reihenfolge der Anschlüsse |
| R19, R25, R26 | Bauform der Einstellregler |
| XS1 | Steckertyp unbekannt. 2 × 7 Kontakte im 5-mm-Raster nach der Leiterplattenzeichnung; Zuordnung der Reihen A und C und Zählrichtung angenommen |
| T1 | Lage nach der Leiterplattenzeichnung, Bohrungen geschätzt |

## So gelassen, obwohl auffällig

| Unterlage | Stelle | Bemerkung |
|---|---|---|
| Stückliste | „gleichteile" Kat. 35 | sonst 05, vermutlich Tippfehler |
| Stückliste | Lfd.-Nr. 49 bis 58 | fehlen im Original; die Leiterplatte nennt Pos. 59 und 60 |
| Stromlaufplan | R6 | der Name steht rechts neben der Leitung, der Widerstand links davon |

## Unsichere Lesungen

| Unterlage | Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|---|
| Leiterplatte | 13XL1, 15XL1, 19XL1 | wie genannt | zweite Ziffer kaum lesbar; Zuordnung zusätzlich aus der Lage neben U2, R23/R26 und D2 |
| Leiterplatte | Maßstab | 1:1 | fast verblasst |
| Leiterplatte | Tag Gepr. | 12.2.87 | überschrieben |
| Stromlaufplan | T1, Anschluss 1 | „ge" | verschmiert; durch die Leiterplatte (23XL1 = ge) gestützt |
| Stückliste | Lfd.-Nr. 14, 18, 20, 25 | siehe Blatt | Ziffern beschädigt |
| alle | Namenszüge | nachgezeichnet | nicht sicher lesbar |
