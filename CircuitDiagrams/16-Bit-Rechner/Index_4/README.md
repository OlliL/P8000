# P8000 16-Bit-Rechner, Index 4 (P 8000/16.4)

Neuzeichnung der Originalunterlagen als SVG und durchsuchbares PDF. Diese Datei nennt alles, was vom Original **abweicht**, und alles, was **nicht sicher** ist.

Stand: 28.12.2026

## Unterlagen

| Unterlage | Vorlage | Art |
|---|---|---|
| Stromlaufplan Bl. 1 bis 14 | Scans, Stand 1.7.88 | Neuzeichnung |
| Stromlaufplan Bl. 2 und 4, Stand 22.3.89 | Fotos | Neuzeichnung |
| Stromlaufplan Bl. 11, Stand 19.7.89 | Foto | Neuzeichnung |
| Leiterplatte Bl. 1 und 2 | zwei Platinenfotos, Bestückungsplan Index 1 | **Rekonstruktion**, kein Original vorhanden |
| Stückliste | Stromlaufplan, Platinenfotos, Stückliste Index 1 | **Rekonstruktion**, kein Original vorhanden |

## Dateien

| Datei | Inhalt |
|---|---|
| `16-Bit_Index_4_Leiterplatte.pdf` | Leiterplatte, bestückt (Rekonstruktion), 2 Blätter |
| `16-Bit_Index_4_Stromlaufplan.pdf` | Stromlaufplan, 17 Blätter |
| `16-Bit_Index_4_Stueckliste.pdf` | Stückliste (Rekonstruktion), 8 Blätter |
| `svg/` | dieselben Blätter einzeln als SVG |
| `kicad/` | Stromlaufplan, Stand 1.7.88, als KiCad-10-Projekt, dazu `16-Bit_Rechner.pdf` und die Netzliste `16-Bit_Rechner.net` |
| `original/` | die Vorlagen als PNG (siehe unten) |

Die PDFs enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

Die Vorlagen sind lesbar gedreht. Die 1-Bit-Scans sind sonst unverändert. Die Fotos sind in 16 Graustufen mit weißem Grund umgerechnet, damit sie klein und gut lesbar bleiben.
Von Bl. 2, 4 und 11 gibt es zwei Stände. Sie stehen hintereinander, das Lesezeichen nennt das Datum.

## Stromlaufplan: das haben wir geändert

Jede Änderung steht mit Datum auch im Korrekturblock des Blatts: auf A3 über dem Eigentumsvermerk, auf A2 links unten am Schriftfeld.

| Blatt | Original | Neuzeichnung | Begründung |
|---|---|---|---|
| 1 | CRLPARITY-, BUSCRLPARITY- | CLRPARITY-, BUSCLRPARITY- | Bl. 9 und 14 sowie der S8000-Plan schreiben CLR |
| 1 | „IAD 8" an 3D26 (DS 8286) Pin 9 | gestrichen | Pin 9 ist die Freigabe OE und liegt an BDDATAEN-; die Daten IAD 0 bis 7 liegen an Pin 1 bis 8 |
| 3 | LAD 2 an 2D36: „(Bl.2)" | „(Bl.1)" | LAD 2 kommt von Bl. 1 |
| 5 | 5D24 (DS 8205), Y3 ohne Pin-Nr. | Pin 12 ergänzt | Datenblatt 8205 / 74LS138 |
| 6 | MRESET- mit Verweis auch auf Bl. 12 | Bl. 12 gestrichen | auf Bl. 12 gilt PIORESET- |
| 8 | 5D26 auf Platz 65 | Platz 66 | Platz 65 ist 2D7; Index 1 und Leiterplatte: 66 |
| 8 | 1D11 (DL 020), Ausgang Pin 6 | Pin 8 | zu den Eingängen 9, 10, 12, 13 gehört Pin 8 (Datenblatt 74LS20, Index 1) |
| 8 | ZBUSAK- | ZBUSACK- | Schreibweise auf Bl. 1 und 3 |
| 8 | 1D9 (1, 2, 13 → 12) als freies Gatter | gestrichen | wird auf Bl. 5 benutzt |
| 8 | 2D6 (1 → 2) als freies Gatter | gestrichen | wird auf Bl. 11 benutzt |
| 10 | CTC.1.CE- von Bl. 1 | von Bl. 7 | Signal kommt von Bl. 7 |
| 10 | 2D39, Pin „IET" | IEI | Schreibfehler |
| 10 | D31 Pin 6 als Q2 quer | Q1 quer | Pin 6 gehört zum ersten Flipflop |
| 10 | zweites Flipflop auf Platz 78: 5D16 | 3D16 | auf Platz 78 sitzt 3D16 |
| 10 | zweites Flipflop auf Platz 91: 6D16 | 5D16 | auf Platz 91 sitzt 5D16; die Platinenfotos zeigen genau fünf DL 074 (1D16 bis 5D16) |
| 11 (1988 und 1989) | SIO.0.IEO „(Bl.13" | „(Bl.13)" | Klammer fehlte |
| 12 | 2D37, Pin „BSTY" | BSTB | Schreibfehler |
| 13 | 1D37 ohne Pin-Nr. 16 | Pin 16 ergänzt | fehlte |
| 13 | 1D37 ohne Kreis an ASTB | Kreis ergänzt | Eingang ist L-aktiv |
| 13 | 1D21 ohne Kreis an Y2 | Kreis ergänzt | invertierender Ausgang |

Auf Bl. 2, 4, 7, 9 und 14 ist inhaltlich nichts geändert.

**Änderungen nur an der Darstellung**

- Knicke, Lochung und Flecken sind weggelassen, Linien gerade gezogen.
- Der rechte Blattrand ist auf allen A2-Scans abgeschnitten. Buchstabenspalte und Mittenmarken sind vom gleichen Vordruck des Stromlaufplans „dynamischer RAM" ergänzt.
- Bl. 10: Die senkrechte Leitung LATCHMEMERROR- ist um 6,6 mm verschoben, damit der Korrekturblock Platz hat.
- Bl. 13: Die handschriftliche Notiz „B1 ?" und die Kreuze entfallen. Die Angaben zu X16 bleiben.
- Bl. 7: Der rechte Stempel „Nur für den Dienstgebrauch" ist ganz gezeichnet, im Original ist er nur teilweise abgedruckt.
- Stempel liegen in einer eigenen Ebene. Ihre Farbe ist unbekannt (Schwarzweiß-Scan), gezeichnet sind sie grau.
- Die Unterschrift „Gez." ist auf allen Blättern vom selben Zug auf Bl. 9 übernommen.

## Stromlaufplan: so gelassen, obwohl auffällig

| Blatt | Stelle | Bemerkung |
|---|---|---|
| 6 | Datum 01.04. und Jahr nur mit einer „8" | wie im Original (andere Blätter: 01.07.) |
| 8, 9 | ADDRENAL (Bl. 8) und ADRENAL (Bl. 9) | zwei Schreibweisen für dasselbe Signal |
| 14 | Kontakt 23b nur „Bl.8", kein Signalname | schon in Index 1 so; kein Signal von Bl. 8 fehlt |
| 2, 11 | Bauteilnamen 1988 und 1989 verschieden | siehe nächster Abschnitt |

### Neue Bauteilnamen 1989

Auf den Ständen von 1989 sind einige Schaltkreise umbenannt oder ersetzt:

| Platz | Stand 1988 | Stand 1989 |
|---|---|---|
| 8 | 1D6 (DL 004) | D44 (7406PC) |
| 62 | 2D3 (DL 000) | D42 (U74HCT00DK) |
| 103 | 5D6 | 1D6 |
| 120 | 6D6 | 4D6 |
| 121 | 3D3 | 2D3 |

Von Bl. 6 und 9 gibt es keinen Stand 1989. Dort heißen Platz 62 weiter 2D3 und Platz 64 weiter 4D6. **Wer Blätter beider Stände mischt, findet 2D3 und 4D6 doppelt.** Platz 64 hieß 1989 vermutlich D43, das ist nicht belegt.

## Stromlaufplan: da sind wir uns nicht sicher

| Blatt | Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|---|
| 11 (1989) | 1C11, 2C11 | 1 nF | Wert auf dem Foto kaum lesbar. Er passt zur Schaltung (Störschutz am Empfänger MB 111 mit 866 Ω, höchstens 19200 Bit/s). Denkbar sind etwa 1 bis 10 nF. |
| 6 | C10, R15 | ohne Wert | im Original steht kein Wert |
| 6 | 1VT2, 2VT2 | ohne Typ | im Original steht kein Typ |
| 10 | C8 (Quarz) | ohne Frequenz | im Original steht keine Frequenz |

Die Pinbelegungen sind an westlichen Vergleichstypen geprüft (74LS04, 74LS11, 74LS20, 74LS138, 74LS541, 8205, 82C86H). Datenblätter der DDR-Typen selbst lagen nicht vor.

## KiCad-Fassung

`kicad/16-Bit_Rechner.kicad_pro` enthält Bl. 1 bis 14 im Stand 1.7.88 und davor ein Übersichtsblatt mit freien Gattern, Versorgung und den Stütz- und Siebkondensatoren 1C3 bis 36C3, 1C2 bis 4C2, 2C5 und 3C5 (im Original auf Bl. 6). Symbole und Footprints, die KiCad nicht mitbringt, liegen in `../../P8000.kicad_sym` und `../../P8000.pretty`.

Unterschiede zum gezeichneten Stromlaufplan:

- **Symbole:** Schaltkreise haben die Symbole und Pin-Namen der westlichen Originale. Der angezeigte Wert ist der Typ der Stückliste, der westliche Typ steht in einem eigenen Feld.
- **Stecker:** X1 bis X13 und X16 sind vollständig gezeichnet. X8 und X16 führen dieselben Signale und haben einen gemeinsamen Bus.
- **Widerstandsnetzwerke 1N1 bis 5N1:** Jedes steht ganz auf einem Blatt. Wo ein einzelner Widerstand auf einem anderen Blatt gezeichnet ist, steht dort ein Hinweis.
- **Bl. 6, SSND:** heißt hier SSNO wie auf Bl. 14, im Hardwarehandbuch und am Pin des Am8127.
- **Bl. 9, ADRENAL:** heißt hier ADDRENAL wie auf Bl. 8.
- **Bl. 13 und 14, BUSIEO:** ist dasselbe Netz wie SYSIEO und heißt hier SYSIEO.
- **Bl. 12, X2/X3:** IMT wie im Plan, im Hardwarehandbuch heißt das Signal INT.

Angenommen, nicht belegt:

- Bl. 11: 2D2 Pin 3 liegt an +12 V wie bei 1D2. Im Original endet die Leitung ohne Bezeichnung.
- Bl. 6: 1VT2 und 2VT2 als PNP-Transistor 2N3906 ohne Typangabe, C10 und R15 ohne Wert.
- Bl. 10: Frequenz von C8 aus der Stückliste Index 1.

## Leiterplatte (Rekonstruktion)

Grundlage sind der Bestückungsplan Index 1 und zwei Fotos einer Platine Index 4 ([Foto 1](https://pics.pofo.de/P8000/P8000_boards/P8000_16Bit_Index4_1.jpg), [Foto 2](https://pics.pofo.de/P8000/P8000_boards/P8000_16Bit_Index4_2.jpg)). Bezeichnungen stehen nicht auf der Platine, sie stammen aus dem Stromlaufplan. **Ein „?" im Plan heißt: Name nicht eindeutig zuzuordnen.**

### Unterschiede zu Index 1

- Plätze 31, 63, 80, 81 und 89 sind nicht mit Schaltkreisen bestückt.
- Platz 7 trägt zwei Optokoppler MB 104/4C.
- Platz 95 ist D15 (DL 112, 16 Pins).
- Platz 8 zeigt den Stand 1989 (D44, 7406PC). Alle anderen Namen folgen dem Stand 1988.
- X2 und X3 sowie die Plätze 52, 53, 66 und 67 sind verschoben.

### Unsicher

| Stelle | Im Plan | Was unsicher ist |
|---|---|---|
| Lage aller Teile | aus den Fotos | Genauigkeit etwa 1 Raster (2,54 mm), am linken Rand 2 |
| Platz 66 | ein Raster tiefer als Index 1 | Lage am wenigsten sicher |
| Taktteil (Bl. 6) | `VT2?`, `C7?`, drei `R?` | zu sehen ist nur **einer** der beiden Zweige R12 bis R14, C7, VT2; offen ist, ob Zweig 1 oder 2 |
| neben Platz 103 | `R15?`, `C10?` | Zuordnung nach der Lage vermutet |
| am Quarz C9 | `C1?` | 1C1 oder 2C1; nur ein Teil ist sichtbar |
| übrige Widerstände | `R?` | gesehen, Name offen; insgesamt 27 Widerstände auf den Fotos, 30 im Stromlaufplan |
| Diode bei den Optokopplern | `VD?` | könnte auch ein Transistor sein; rechnerisch fehlt eine der Dioden 3VD1, 4VD1 |
| 1U2/2U2, 1VT1/2VT1, 1VD2/2VD2, 1R8/2R8, 1D2/2D2 | mit `?` | Art des Teils klar, offen ist, welches von beiden welches ist |
| Elkos | `C2?`, `C5?` | Fotos deuten auf 3 × C2 und 4 × C5, der Stromlaufplan nennt 4 × C2 und 3 × C5 |
| C3 | ohne laufende Nummer | 36 Stück, Reihenfolge unbekannt |
| Platz 62 | 2D3 | Aufdruck auf den Fotos nicht lesbar |
| Brücken 4XR1, 5XR1 | weggelassen | auf den Fotos nicht sicher zu erkennen |

### Drähte (Bl. 2)

| Draht | Verlauf | Vermutete Anschlüsse |
|---|---|---|
| 1, rot, beide Fotos | D31 (Platz 29) → 1D7 (Platz 32) | D31 Pin 13; 1D7 Pin 9 oder 10 |
| 2, rot, beide Fotos | 1D7 (Platz 32) → 4D6 (Platz 64) | 1D7 Pin 9 oder 10; 4D6 Pin 13 |
| 3, weiß, nur Foto 1 | zwischen 2D25 und 2D21 (Platz 68/69) → 2D26 (Platz 39) | 2D26 Pin 7 |

Die Anschlüsse sind aus der Lage abgelesen und **nicht gemessen**. Drähte auf der Leiterseite sind auf den Fotos nicht zu sehen.

## Stückliste (Rekonstruktion)

Die Liste gilt für den Stand 1.7.88. Die Änderungen von 1989 stehen als eigener Block auf dem letzten Blatt. Sie enthält 86 Positionen und stimmt in beiden Richtungen mit dem Stromlaufplan von 1988 überein.

- Laufende Nummern sind neu vergeben.
- Stoff-Nummern stehen nur dort, wo sie aus Index 1 bekannt sind. Sonst steht **„offen"**, erfunden ist keine.

### Unsicher

| Position | Was offen ist |
|---|---|
| C10, R15 | Wert unbekannt |
| 1VT2, 2VT2 | Typ unbekannt |
| C8 | Frequenz aus Index 1 übernommen |
| C3 (36 Stück) | 100 nF laut Bl. 6, in Index 1 war es ein anderer Wert |
| 1C11, 2C11 (1989) | 1 nF, schlecht lesbar |
| Fassungsstreifen, Isolierplatte, Verbindungen, Draht, Paste | Menge „?", nur aus Index 1 übernommen |
| D35 | Stromlaufplan: UB 8001 C, Platine auf den Fotos: Z8001B1 |
| Taktteil | Liste nennt beide Zweige wie der Stromlaufplan, auf den Fotos ist nur einer zu sehen |

## Was sich an einer echten Platine klären ließe

1. Aufdruck oder Messwert von 1C11 und 2C11 nahe Platz 9 und 6 (Stand 1989)
2. Wert von C10 und R15 nahe Platz 103, Typ von VT2 nahe Platz 82
3. Welcher Taktzweig bestückt ist
4. Aufdruck der Schaltkreise auf Platz 62 und 64
5. Anschlüsse der drei Drähte
