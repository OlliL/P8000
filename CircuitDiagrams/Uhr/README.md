# P8000 Uhr (Timer, Echtzeituhr mit Zeitmodul U 1301)

Neuzeichnung als SVG und durchsuchbares PDF. Vorlagen sind zwei Fotos der Originalzeichnungen. Diese Datei nennt alles, was vom Original **abweicht** oder **nicht sicher** ist.

Stand: 29.12.2026

## Unterlagen

| Unterlage | Vorlage | Art |
|---|---|---|
| Stromlaufplan (Rs 721 067) | Foto | Neuzeichnung |
| Leiterplatte, bestückt (Rs 721 066-3, Änderungsstand 1) | Foto | Neuzeichnung |
| Stückliste | Original Rs St 721 066-066-4 liegt nicht vor | **Rekonstruktion** |

Die Stückliste ist aus Bestückungsplan, Stromlaufplan und Platinenfotos zusammengestellt. Stoff-Nummern stehen nur dort, wo dasselbe Teil in einer Original-Stückliste des P8000 vorkommt, sonst „offen". Mit „?" sind Benennungen markiert, die nur aus der Zeichnung gedeutet sind (Pos. 12 und 24 bis 28 sowie X2). Die 7 Nietmuttern sind 4 Befestigungspunkte und 3 Auflagen unter dem Zeitmodul.

## Dateien

| Datei | Inhalt |
|---|---|
| `Uhr_Leiterplatte.pdf` | Leiterplatte, bestückt, 1 Blatt |
| `Uhr_Stromlaufplan.pdf` | Stromlaufplan, 1 Blatt |
| `Uhr_Stueckliste.pdf` | Stückliste (Rekonstruktion), 2 Blätter |
| `Zeitmodul_U1301_Infoblatt.pdf` | Informationsblatt zum Zeitmodul D10, 15 Seiten (siehe „Informationsblatt U 1301“) |
| `svg/` | dieselben Blätter einzeln als SVG |
| `kicad/` | Stromlaufplan als KiCad-10-Projekt, dazu `Uhr.pdf` und die Netzliste `Uhr.net` (siehe „KiCad-Fassung“) |
| `kicad_neues_Layout/` | Timer mit neuer Leiterplatte (2009) als KiCad-10-Projekt: Stromlaufplan, Leiterplatte, Netzliste, PDFs und Gerber-Dateien (siehe „Neues Layout“) |
| `original/` | die Vorlagen als PNG (siehe unten) |

Die PDFs der Zeichnungen enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

Die Vorlagen sind lesbar gedreht. Die Fotos sind in 16 Graustufen mit weißem Grund umgerechnet, damit sie klein und gut lesbar bleiben.

## Geprüft gegen

- **Stromlaufplan gegen Leiterplatte:** gleiche Bauteile, gleiche Werte.
- **Platinenfotos (zwei Karten):** Bestückung und Schaltkreistypen stimmen. Statt U 40098 D und U 74 HCT sind V 40098 D und Schaltkreise anderer Hersteller (Philips, GoldStar, RCA) eingebaut.
- **Anschlussbelegung der Schaltkreise:** D1 bis D8 und 1D9 bis 6D9 entsprechen der üblichen Belegung der Typen.
- **Zeitmodul D10:** Die im Plan benutzten Anschlüsse sind genau die, die auf der Karte verlötet sind.
- **Busstecker X1:** Alle benutzten Kontakte stimmen mit der Steckertabelle des 16-Bit-Rechners überein.

## Das haben wir geändert

Am Inhalt nichts.

**Änderungen nur an der Darstellung**

- Die Verzerrung der Fotos ist herausgerechnet, Linien sind gerade gezogen. Blattrand und Feldeinteilung sind ergänzt, wo die Fotos sie nicht zeigen.
- Auf der Leiterplatte ist das durchscheinende Leiterbild weggelassen, ebenso die Punkte von XP1 und die Kontaktpunkte an den Schaltkreisen und Netzwerken.
- Namen in engen Lücken sind etwas kleiner geschrieben oder leicht verschoben.

## Auffälligkeiten, so gelassen

- Die Widerstandsnetzwerke heißen im Stromlaufplan 1NW1 bis 3NW1, auf der Leiterplatte 1N1 bis 3N1.
- XP1 (Adresseinstellung an D8) hat auf der Leiterplatte keinen Namen.
- Der Stromlaufplan nennt als Batterie „CR 2032 oder 2x SR44". Die Leiterplatte hat zwei Halter für Knopfzellen, passend zu 2x SR44.

## Unsichere Lesungen

| Unterlage | Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|---|
| Stromlaufplan | D10, Anschluss 27 | U<sub>EE</sub> | Index verschmiert; passt zur Beschreibung des Schaltkreises |
| Stromlaufplan | Änderung AM 405801 | 2.2.89 | Datum |
| Leiterplatte | Änderung AM 406052 | nachgezeichnet | Name nicht lesbar |
| beide | Namenszüge | nachgezeichnet | nicht sicher lesbar |

## Informationsblatt U 1301

`Zeitmodul_U1301_Infoblatt.pdf` ist das „Informationsblatt Digitales Zeitmodul U 1301“ (VEB Uhrenwerke Ruhla), nach einer Kopie neu gesetzt. Text und Bilder sind Vektoren, die Schriften sind der Schreibmaschine und der Normschrift des Originals nachgezeichnet. Schmutz, Schräglage und übertippte Stellen sind nicht übernommen.

**Ergänzt**

- In der Kopie am rechten Rand abgeschnitten: Seite 7 „30 s,“ (das „s,“ ist erschlossen), „Sekunden-“ und „gesetzt.“, Seite 8 „Einstellung.“ und „200 /uA“
- Bild 2 und 3: Die im Text genannte schattierte Fläche ist in der Kopie kaum zu sehen und hier grau angelegt.
- Bild 4: Leiterbahnen in einem verdeckten Streifen und direkt am Chip sind nach ihrem Verlauf gezogen. Das Bild taugt nicht als Maßvorlage.

**Vermutliche Fehler im Original, so gelassen**

- Seite 5: Oszillatoreingang und Rückkopplungsanschluss heißen in der Liste T1 und T2, in den Bildern I1 und I2.
- Seite 12: einmal U<sub>IB</sub> statt U<sub>IH</sub>
- Seite 15: „Abschrimung“, „Befestigungslöscher“

## KiCad-Fassung

`kicad/Uhr.kicad_pro` enthält den Stromlaufplan auf einem Blatt (A3). Anordnung, Namen und Verbindungen sind wie im Original. Symbole und Footprints, die KiCad nicht mitbringt, liegen in `../P8000.kicad_sym` und `../P8000.pretty`.

**Anders dargestellt als im Original**

- Der Busstecker X1 ist vollständig gezeichnet. Seine Signale laufen über einen Bus, statt einzeln an den Schaltungsteilen zu stehen.
- Das Zeitmodul D10 hat alle 67 Anschlüsse. Die Namen stammen aus dem Informationsblatt „Digitales Zeitmodul U 1301“ (VEB Uhrenwerke Ruhla). Der Anschluss a11 des Originals heißt dort a1, /RESET heißt /RSET. Das Blatt bestätigt auch U<sub>EE</sub> an Anschluss 27.
- Die freien Gatter stehen unter dem Zeitmodul statt rechts oben, die Ansicht des Moduls links davon.
- X2 zeigt auch die Kontakte A4 und A5, die im Original nicht vorkommen.
- Wo sich vier Leitungen in einem Punkt treffen, sind sie um ein kleines Stück versetzt.

**Angenommen, vor einem Leiterplattenentwurf zu prüfen**

- Lochlage der beiden Batteriehalter (B1) und der Lötaugen XP1
- Gehäuse der Leuchtdioden (5 mm) und von VT1 (TO-92)

## Neues Layout

`kicad_neues_Layout/Uhr_neu.kicad_pro` ist der Timer mit einer 2009 neu entworfenen Leiterplatte (139,6 x 150 mm, zweiseitig). Zwei schwer beschaffbare Schaltkreise sind ersetzt: D1 (DS8286D) durch einen 74245, D8 (DL8121D) durch einen 74688. Grundlage sind der gEDA-Plan und das gEDA-Layout von 2009. Lage der Bauteile und Leiterbahnen sind übernommen, die Bauteilnamen sind die des EAW-Originals.

**Die berichtigte Platine ist nicht gebaut und nicht erprobt.** Geprüft sind nur die Verbindungen und die Entwurfsregeln.

**Fehler von 2009, hier berichtigt**

| Stelle | 2009 | Hier |
|---|---|---|
| D1, Anschluss 1 (DIR) und 19 (/CE), Plan und Platine | vertauscht: DIR an der Kartenauswahl, /CE an R/W | DIR an R/W, /CE an der Kartenauswahl. Vorher war Lesen nicht möglich, und D1 hätte bei Schreibzugriffen auf andere Karten den Bus getrieben. |
| D4, Anschluss 12, nur Platine | an der invertierten Kartenauswahl | an der Kartenauswahl |
| D3, freies Gatter, nur Platine | Pull-up am Ausgang 8, Eingang 9 offen | Pull-up am Eingang 9 |

Außerdem führt die Zuleitung von D7 jetzt um den unbenutzten Anschluss 13 herum. In jedem der beiden Batteriefelder war ein Lötauge nicht angeschlossen.

**Unterschiede zum Original**

- X2 und XP1 entfallen. Die Adresse ist fest und dieselbe wie im Original.
- D3, D4 und D5 nutzen andere Gatter, die Widerstandsnetzwerke andere Anschlüsse.
- Das Zeitmodul D10 sitzt auf Kontaktleisten. Die unbenutzten Anschlüsse 1 bis 6, 21, 54 und 55 sind nicht herausgeführt.
- X1 nutzt zusätzlich b5 (+5 V) sowie b26 und b27 (Masse). Das passt zur Belegung am 16-Bit-Rechner.
- Nur vier statt sechs Stützkondensatoren.
- Für die Batterie gibt es zwei Lochfelder, in die verschiedene Halter passen.

**Angenommen:** Der Plan von 2009 nennt für C2 und die Stützkondensatoren keine Werte. Eingetragen sind die des Originals (100 µF, 100 nF).
