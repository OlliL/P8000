# P8000 16-Bit-Rechner, Index 1 (P 8000/16.1)

Neuzeichnung der Originalunterlagen als SVG und durchsuchbares PDF. Diese Datei nennt alles, was vom Original **abweicht**, und alles, was **nicht sicher** ist.

Stand: 28.12.2026

## Unterlagen

| Unterlage | Vorlage | Art |
|---|---|---|
| Stromlaufplan Bl. 5 bis 14 | Scans, Stand 9.11.87 (ÄM 317274) | Neuzeichnung |
| Stromlaufplan Bl. 1 bis 4 | – | **liegen nicht vor** |
| Leiterplatte Bl. 1 und 2 | Scans | Neuzeichnung |
| Stückliste, 7 Blätter | Scans, Stand 1.12.87 | Neuzeichnung |

Von Bl. 1 und 2 gibt es die ältere Fassung der Entwicklungsmuster im Ordner `GLE`, von Bl. 1 bis 4 die spätere im Ordner `Index_4`.

## Dateien

| Datei | Inhalt |
|---|---|
| `16-Bit_Index_1_Leiterplatte.pdf` | Leiterplatte, bestückt, 2 Blätter |
| `16-Bit_Index_1_Stromlaufplan.pdf` | Stromlaufplan, 10 Blätter |
| `16-Bit_Index_1_Stueckliste.pdf` | Stückliste, 7 Blätter |
| `svg/` | dieselben Blätter einzeln als SVG |
| `kicad/` | Stromlaufplan, Stand 9.11.87, als KiCad-10-Projekt, dazu `16-Bit_Rechner.pdf` und die Netzliste `16-Bit_Rechner.net`; Bl. 1 bis 4 sind abgeleitet (siehe „KiCad-Fassung“) |
| `original/` | die Vorlagen als PNG (siehe unten) |

Die PDFs enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

Die Vorlagen sind lesbar gedreht. Die 1-Bit-Scans sind sonst unverändert. Die Stücklisten sind in 16 Graustufen mit weißem Grund umgerechnet, damit sie klein und gut lesbar bleiben. Dort ist auch der schwarze Scanrand entfernt.

## Stromlaufplan: das haben wir geändert

Jede Änderung steht mit Datum auch im Korrekturblock des Blatts. Dieselben Fehler stehen auch in Index 4 und sind dort ebenso berichtigt; nur die beiden Fälle „ADIN7" (Bl. 5) und 2D9 (Bl. 6) betreffen allein Index 1.

| Blatt | Original | Neuzeichnung | Begründung |
|---|---|---|---|
| 5 | 5D24 (DS 8205), Y3 ohne Pin-Nr. | Pin 12 ergänzt | Datenblatt 8205 / 74LS138 |
| 5 | „ADIN7" auch an 8D22 Pin 1 | Text gestrichen | Pin 1 ist die Freigabe OE1, ADIN7 liegt an Pin 18. Die Leitung selbst ist unverändert |
| 6 | PHIDELAY-Gatter (Pin 3, 4, 5 → 6) als 3D9, Platz 94 | 2D9, Platz 63 | siehe unten, durch Messung bestätigt |
| 8 | ZBUSAK- | ZBUSACK- | Schreibweise auf Bl. 1 (GLE und Index 4) |
| 10 | CTC.1.CE- von Bl. 1 | von Bl. 7 | Signal kommt von Bl. 7 |
| 10 | 2D39, Pin „IET" | IEI | Schreibfehler |
| 10 | 2D31 Pin 6 als Q2 quer | Q1 quer | Pin 6 gehört zum ersten Flipflop |
| 11 | SIO.0.IEO „(Bl.13" | „(Bl.13)" | Klammer fehlte |
| 12 | 2D37, Pin „BSTY" | BSTB | Schreibfehler |

Auf Bl. 7, 9, 13 und 14 ist inhaltlich nichts geändert.

**Bl. 6, 2D9 statt 3D9: am 28.12.2026 durch Messung bestätigt**

- Das Original zeichnet das Gatter 3, 4, 5 → 6 von 3D9 (Platz 94) zweimal: bei PHIDELAY und bei MMU/EPUREF-, I/OREF-. Die beiden anderen Gatter von 3D9 sind auf Bl. 5 und Bl. 13 belegt. Eines der beiden muss also in einem anderen DL 011 liegen.
- Die Zuordnung stammt aus dem früheren gEDA-Plan vom 22.07.2009 (Blatt 11 von 14). Dort ist das PHIDELAY-Gatter 2D9 (Platz 63), das andere bleibt 3D9. Auf Bl. 5 bis 14 ist dieses Gatter von 2D9 frei.
- Auf der Leiterplatte führt eine Leitung von 2D9 zu 5D16. Das beweist nichts, weil der weitere Verlauf unter den ICs nicht zu sehen ist.
- Gemessen: 2D16 (Platz 81) Pin 3 hat Durchgang zu 2D9 (Platz 63) Pin 6, 2D16 Pin 10 zu 3D9 (Platz 94) Pin 6.

**Änderungen nur an der Darstellung**

- Knicke, Lochung und Flecken sind weggelassen, Linien gerade gezogen. Bl. 8 ist im Scan deutlich schief und wellig.
- Der rechte Blattrand ist auf allen A2-Scans abgeschnitten. Buchstabenspalte und Mittenmarken sind vom gleichen Vordruck des Stromlaufplans „dynamischer RAM" ergänzt.
- Die Zeichnungen sind aus denen von Index 4 abgeleitet, weil Index 4 aus denselben Originalen entstanden ist. Alle Unterschiede sind am Scan von Index 1 abgelesen. Texte können deshalb um wenige Millimeter anders liegen als im Original.
- Bl. 5: Der Verweis „(Bl.1)" bei ISNAD 0 ist im Original von Hand durchgestrichen. Er ist ohne den Strich gezeichnet.
- Unterschriften und Namenszüge sind auf allen Blättern vom selben Zug übernommen.

## Stromlaufplan: so gelassen, obwohl auffällig

| Blatt | Stelle | Bemerkung |
|---|---|---|
| 14 | Kontakt 23b nur „Bl.8", kein Signalname | kein Signal von Bl. 8 fehlt |
| 14 | TESTDATA- auf 24c und auf 13b | in Index 4 nur noch auf 13b. Gemessen: auf der Platine liegt es nur an 24c |
| 8 | 1D9 (1, 2, 13 → 12) und 2D6 (1 → 2) als freie Gatter | auf der Platine sind beide angeschlossen (gemessen, siehe „KiCad-Fassung“); in Index 4 sind beide benutzt |

## Stromlaufplan: unsichere Lesungen

| Blatt | Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|---|
| 6 | MMU/EPUREF- | MMU/EPUREF- | im Scan eher „MMUIEPUREF-"; Name wie auf Bl. 8 |
| 11 | 1R10, 2R10 | 383 | im Scan eher „393"; die Stückliste nennt 383, das ist auch ein Wert der Normreihe |
| 11 | 2D38, DCDA | Pin 19 | verschmiert, könnte auch „18" heißen; Pin 18 ist CTSA (Datenblatt, 1D38) |

## KiCad-Fassung

`kicad/16-Bit_Rechner.kicad_pro` enthält Bl. 1 bis 14 und davor ein Übersichtsblatt mit freien Gattern, Versorgung und den Stütz- und Siebkondensatoren 1C3 bis 43C3, 1C2 bis 4C2, 2C5 und 3C5 (im Original auf Bl. 6). Symbole und Footprints, die KiCad nicht mitbringt, liegen in `../../P8000.kicad_sym` und `../../P8000.pretty`.

**Bl. 1 bis 4 sind keine Abschrift.** Die Originale fehlen, die Blätter sind abgeleitet:

| Blatt | Grundlage |
|---|---|
| 1, 2 | GLE-Plan vom 13.7.87, Index 4, gEDA-Plan von 2009; dazu Stückliste, Bestückungsplan und Bl. 5 bis 14 von Index 1 |
| 3, 4 | gEDA-Plan von 2009 und Index 4; dazu Stückliste, Bestückungsplan und Bl. 5 bis 14 von Index 1 |

Unterschiede zum gezeichneten Stromlaufplan:

- **Symbole:** Schaltkreise haben die Symbole und Pin-Namen der westlichen Originale. Der angezeigte Wert ist der Typ der Stückliste, der westliche Typ steht in einem eigenen Feld.
- **5D20 (Platz 51, Bl. 1) und 1D31 (Platz 31, Bl. 3):** gezeichnet, aber als „nicht bestückt“ gekennzeichnet. Die Plätze sind auf der Leiterplatte vorhanden, die Stückliste kennt die Schaltkreise nicht. Bl. 7 und 9 führen die Signale dafür (SELSNVIOLREG-, SYSAS) weiterhin.
- **Namen auf der Leiterplatte:** 2D31 des Plans heißt im Bestückungsplan D31 (Platz 29), 4D25 heißt dort 3D25.
- **Stecker:** X1 bis X13 sind vollständig gezeichnet, belegt sind nur die Kontakte aus dem Plan. Ausnahme: Pin 7 von X4 bis X7 liegt auf Masse (SG, Hardwarehandbuch Tabellen 3.6-13 und 3.6-15), das Original zeichnet ihn nicht.
- **BWAIT- (Bl. 6 und 9)** ist dasselbe Netz wie BUSWAIT- und heißt hier so. **BUSIEO (Bl. 13 und 14)** heißt hier SYSIEO.

Am 28.12.2026 an einer Platine Index 1 mit dem Durchgangsprüfer gemessen:

| Blatt | Ergebnis |
|---|---|
| 1 | 10R5 an AS-, 1N1 Pin 8 an BUSBUSACK-, 2N1 Pin 7 an TESTDATA- |
| 2 | 18R5 an NMIU8000-. 3D3 Pin 4, 5, 6 und 8, 9, 10 bilden ein Flipflop wie im GLE-Plan, Eingänge an X3:A2 (Pin 4) und X3:B2 (Pin 10). Der Ausgang Pin 8 liegt nicht an NMIU8000- |
| 3 | 4R5 an SEGT-, 9R5 an SUP-, 2D31 Pin 12 und 14 direkt an +5 V. Die Schaltung um den leeren Platz 31 ist vorhanden, die Ausgänge 1D5 Pin 6 und 2D5 Pin 3 liegen aber nicht an SEGT- und SUP- |
| 5 | 1D22 Pin 3 liegt an POWERFAIL (D10 Pin 2 und 13), nicht an POWERFAIL-, wie es das Original schreibt |
| 6 | Das PHIDELAY-Gatter ist 2D9 (Platz 63), 3D9 (Platz 94) gehört zu MMU/EPUREF- und I/OREF- |
| 8 | Rest der Byte-Swap-Logik des S8000: 1D9 Pin 1 an IR/W-, Pin 2 an IB/W-, Pin 13 an Masse, Pin 12 an 2D6 Pin 1 und 2D11 Pin 4. 2D11 Pin 12 liegt an 2D6 Pin 2, nicht an +5 V. Vom zweiten Gatter von 2D11, das im Original fehlt, liegt Pin 1 an D28 Pin 3, Pin 2 an NONBD und Pin 5 an Pin 9. Die Namen ENABYTESWAP und ENABYTESWAP- stammen aus dem S8000-Plan. Weil 1D9 Pin 13 auf Masse liegt, ist die Funktion abgeschaltet |
| 8 | 7D22 Pin 9 liegt an Masse, im Original offen |
| 13 | 1D21 Pin 4 liegt an 1D37 Pin 32, im Original offen |
| 14 | TESTDATA- liegt nur an X9:c24, nicht an X9:b13 |
| 0 | Im Original nicht gezeichnet, aber angeschlossen: 4D6 (11 → 10) von INT2PHI (4D6 Pin 12) an D10 Pin 3; 4D7 (1, 2 → 3) mit 4D16 Pin 9 und IST3 an 1D3 Pin 2; 1D3 Pin 1 an IN/S-, Pin 3 an ein einzelnes Lötauge zwischen Platz 17 und X1. Der Name 9XL1 dafür stammt aus dem gEDA-Plan. Das Signal 4D16.Q (Bl. 5) hat im Original keinen Namen |
| 12 | Masse liegt an X3:B12, das Original zeichnet sie an X3:B2. Auch X2:A13 und X2:B13 sind Masse, im Original fehlen sie. Beides steht so im Hardwarehandbuch, Tabelle 3.6-20. Die Zählweise der Kontakte ist mit X3:B5 (NMIU8000-) und X3:B9 (Datenbit 6) gegengeprüft |

Offen:

- Bl. 1: Ziel von 2N1 Pin 8 und 9. Pin 8 liegt nicht an BUSSTOP-, Pin 9 nicht an NMIU8000-, beide nicht an 3D3 Pin 4 und 10. Sie sind als frei gezeichnet.
- Bl. 2: 3D3 Pin 8 führt auf ein Via, dessen Ziel ohne Demontage nicht zu sehen ist.
- Bl. 3: Ziel von 1D5 Pin 6 und 2D5 Pin 3. Sie sind als frei gezeichnet.
- Bl. 8: Ziel von 2D11 Pin 6. Er ist als frei gezeichnet.
- 1C3 bis 43C3: „100n“ wie im Plan; die Stückliste nennt 0,22.

## Leiterplatte

| Stelle | Gezeichnet | Bemerkung |
|---|---|---|
| Bl. 1, senkrechter Widerstand bei Platz 7/8 | 3R5 | Ziffer verschmiert; passt zur Zählung 1R5 bis 18R5 und zum Stromlaufplan Bl. 11 |
| Bl. 1, Platz 24 | 2D11 | im Scan von einer Hinweislinie verdeckt; Name aus dem Stromlaufplan |
| Bl. 2, Platz 89 | 3D25 | schlecht lesbar |
| Bl. 2, Widerstand links unten (x 26, y 84 bis 89) | ohne Namen | im Original ohne Namen, vermutlich 20R5 |
| Bl. 1, „verklebt" bei Y = 101,60 | wie im Original | Rest einer überschriebenen Bauabweichung |
| Eigentumsvermerk links | dreizeilig wie auf den Stromlaufplänen | im Scan von Bl. 1 ist der Anfang abgeschnitten; der Rest ist etwas anders formuliert („… Zuwiderhandlung zieht strafrechtliche Folgen nach sich") |

## Stückliste

80 Positionen, die Mengen stimmen mit den Bezeichnungen überein, Typen und Namen mit dem Bestückungsplan.

- Pos. 22, Stoff-Nr. 328382846: weicht vom Muster 329… der übrigen ab, der Scan zeigt aber klar 328. So gelassen.
- Weggelassen: Lochung, Flecken, Klebestreifen, handschriftliche Häkchen und Punkte sowie Randzeichen unten links.
- Der rechte Rand ist im Scan abgeschnitten und in der Zeichnung ergänzt.
- Handschrift: je Zeichen der sauberste Zug, auf allen Blättern gleich.

## Was sich an einer echten Platine klären ließe

1. Name des Widerstands links unten (20R5?)
2. Die unter „KiCad-Fassung“ als offen genannten Verbindungen.
