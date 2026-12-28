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
| `original/` | die Vorlagen als PNG (siehe unten) |

Die PDFs enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

Die Vorlagen sind lesbar gedreht. Die 1-Bit-Scans sind sonst unverändert. Die Stücklisten sind in 16 Graustufen mit weißem Grund umgerechnet, damit sie klein und gut lesbar bleiben. Dort ist auch der schwarze Scanrand entfernt.

## Stromlaufplan: das haben wir geändert

Jede Änderung steht mit Datum auch im Korrekturblock des Blatts. Dieselben Fehler stehen auch in Index 4 und sind dort ebenso berichtigt; nur die beiden Fälle „ADIN7" (Bl. 5) und 2D9 (Bl. 6) betreffen allein Index 1.

| Blatt | Original | Neuzeichnung | Begründung |
|---|---|---|---|
| 5 | 5D24 (DS 8205), Y3 ohne Pin-Nr. | Pin 12 ergänzt | Datenblatt 8205 / 74LS138 |
| 5 | „ADIN7" auch an 8D22 Pin 1 | Text gestrichen | Pin 1 ist die Freigabe OE1, ADIN7 liegt an Pin 18. Die Leitung selbst ist unverändert |
| 6 | PHIDELAY-Gatter (Pin 3, 4, 5 → 6) als 3D9, Platz 94 | 2D9, Platz 63 | siehe unten, **noch nachzumessen** |
| 8 | ZBUSAK- | ZBUSACK- | Schreibweise auf Bl. 1 (GLE und Index 4) |
| 10 | CTC.1.CE- von Bl. 1 | von Bl. 7 | Signal kommt von Bl. 7 |
| 10 | 2D39, Pin „IET" | IEI | Schreibfehler |
| 10 | 2D31 Pin 6 als Q2 quer | Q1 quer | Pin 6 gehört zum ersten Flipflop |
| 11 | SIO.0.IEO „(Bl.13" | „(Bl.13)" | Klammer fehlte |
| 12 | 2D37, Pin „BSTY" | BSTB | Schreibfehler |

Auf Bl. 7, 9, 13 und 14 ist inhaltlich nichts geändert.

**Bl. 6, 2D9 statt 3D9: nicht gesichert, bitte nachmessen**

- Das Original zeichnet das Gatter 3, 4, 5 → 6 von 3D9 (Platz 94) zweimal: bei PHIDELAY und bei MMU/EPUREF-, I/OREF-. Die beiden anderen Gatter von 3D9 sind auf Bl. 5 und Bl. 13 belegt. Eines der beiden muss also in einem anderen DL 011 liegen.
- Die Zuordnung stammt aus dem früheren gEDA-Plan vom 22.07.2009 (Blatt 11 von 14). Dort ist das PHIDELAY-Gatter 2D9 (Platz 63), das andere bleibt 3D9. Auf Bl. 5 bis 14 ist dieses Gatter von 2D9 frei.
- Auf der Leiterplatte führt eine Leitung von 2D9 zu 5D16. Das beweist nichts, weil der weitere Verlauf unter den ICs nicht zu sehen ist.
- Messen: 2D16 (Platz 81) Pin 3 sollte Durchgang zu 2D9 (Platz 63) Pin 6 haben, 2D16 Pin 10 zu 3D9 (Platz 94) Pin 6. Gegenprobe: 5D16 (Platz 95) Pin 8 zu 3D9 Pin 5. Hat 5D16 Pin 8 stattdessen Durchgang zu 2D9 Pin 5, sind die beiden Gatter vertauscht.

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
| 14 | TESTDATA- auf 24c und auf 13b | in Index 4 nur noch auf 13b |
| 8 | 1D9 (1, 2, 13 → 12) und 2D6 (1 → 2) als freie Gatter | hier richtig; in Index 4 sind beide benutzt |

## Stromlaufplan: unsichere Lesungen

| Blatt | Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|---|
| 6 | MMU/EPUREF- | MMU/EPUREF- | im Scan eher „MMUIEPUREF-"; Name wie auf Bl. 8 |
| 11 | 1R10, 2R10 | 383 | im Scan eher „393"; die Stückliste nennt 383, das ist auch ein Wert der Normreihe |
| 11 | 2D38, DCDA | Pin 19 | verschmiert, könnte auch „18" heißen; Pin 18 ist CTSA (Datenblatt, 1D38) |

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

1. Bl. 6: PHIDELAY-Gatter 2D9 (Platz 63) oder 3D9 (Platz 94), Messpunkte siehe oben.
2. Name des Widerstands links unten (20R5?)
