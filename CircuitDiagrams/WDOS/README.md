# P8000 WDOS-Erweiterungsmodul (CPU-Karte 80286 und 1-MByte-RAM-Karte)

Neuzeichnung als SVG und durchsuchbares PDF. Das Modul besteht aus zwei Karten, die mit zwei 26-poligen Flachbandkabeln verbunden sind. Als Originalunterlage liegt nur ein Foto des Bestückungsplans der CPU-Karte vor. Diese Datei nennt alles, was **rekonstruiert** oder **nicht sicher** ist.

Stand: 28.12.2026

## Unterlagen

| Unterlage | Vorlage | Art |
|---|---|---|
| Leiterplatte CPU-Karte, bestückt (Rs 721 070-3, Änderungsstand 1) | Foto der Originalzeichnung | Neuzeichnung |
| Leiterplatte RAM-Karte, bestückt (Karte 721 074, Lp 721 073) | nur Platinenfotos | **Rekonstruktion, eigener Entwurf** |
| Stückliste CPU-Karte | Original Rs St 721 070-070-4 liegt nicht vor | **Rekonstruktion** |
| Stückliste RAM-Karte | keine Unterlage bekannt | **Rekonstruktion** |

Stromlaufpläne liegen für beide Karten nicht vor. Sie sind nicht nachgezeichnet worden.

Stoff-Nummern stehen nur dort, wo dasselbe Teil in einer Original-Stückliste des P8000 vorkommt, sonst „offen".

## Dateien

| Datei | Inhalt |
|---|---|
| `WDOS_Leiterplatte_CPU.pdf` | Leiterplatte CPU-Karte, 1 Blatt |
| `WDOS_Leiterplatte_RAM.pdf` | Leiterplatte RAM-Karte (Rekonstruktion), 1 Blatt |
| `WDOS_Stueckliste_CPU.pdf` | Stückliste CPU-Karte (Rekonstruktion), 2 Blätter |
| `WDOS_Stueckliste_RAM.pdf` | Stückliste RAM-Karte (Rekonstruktion), 2 Blätter |
| `svg/` | dieselben Blätter einzeln als SVG |
| `original/` | die Vorlagen als PNG (siehe unten) |

Die PDFs enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

Die Vorlagen sind lesbar gedreht. Die Fotos sind in 16 Graustufen mit weißem Grund umgerechnet, damit sie klein und gut lesbar bleiben.

## RAM-Karte: was gesichert ist und was nicht

- **Gesichert:** Nummern der Leiterplatte und Karte, Typ und Lage der Schaltkreise, Zahl der Speicherschaltkreise. 36 Stück 256K x 1 ergeben 1 MByte mit Paritätsbit; das passt zur Beschreibung im Ergebnisbericht.
- **Lage:** aus entzerrten Fotos gemessen, auf etwa 1 mm genau.
- **Platznummern 1 bis 57:** eigene Zählung. Die Leiterplatte trägt keine Bauteilnamen.
- **Kondensatoren:** Die Zahl ist aus den Fotos ausgezählt. „100n" für die blauen ist aus gleich aussehenden Teilen der CPU-Karte geschlossen. Die drei übrigen Werte sind offen.
- **Widerstände:** 26 Stück gezählt. Auf dreien ist „1K0" lesbar, die übrigen Werte sind offen.
- **Drahtbrücke** bei Platz 22/23: auf den Fotos sichtbar, vermutlich eine Nachrüstung. Die Anschlusspunkte sind nicht sicher erkennbar.
- **9 Lötflächen** unter Platz 15: Funktion unbekannt.
- **Speichertyp:** Auf den fotografierten Karten sitzt KM 41256 AP-12 (Samsung). Andere Hersteller sind möglich.

## Geprüft gegen

- **Platinenfotos der CPU-Karte:** Plätze und Typen stimmen mit dem Bestückungsplan überein. Statt U 80612 und U 80606 sind auf den fotografierten Karten auch SAB 82284 und SAB 82288 (Siemens) eingebaut, auf einer Karte bei D13 ein 74LS04.
- **Stückzahlen im Plan:** 15x C1, 1x C2, 2x R1 und 4x R2 sind genau so oft eingezeichnet.
- **Stützkondensatoren:** Im Plan nicht einzeln benannt, nur als Gruppe 1C1 bis 15C1.

## Das haben wir geändert

| Unterlage | Original | Neuzeichnung | Begründung |
|---|---|---|---|
| Leiterplatte CPU, 3D9 | DS 074 D | DL 074 D | 1D9 und 2D9 heißen DL 074 D, auf den Fotos sitzt auch bei 3D9 ein DL 074 D |

Die Änderung steht mit Datum auch im Korrekturblock des Blatts.

**Änderungen nur an der Darstellung**

- Die Verzerrung des Fotos ist herausgerechnet, Linien sind gerade gezogen. Das durchscheinende Leiterbild ist weggelassen.
- Namen in engen Lücken sind etwas kleiner geschrieben.

## Auffälligkeiten, so gelassen

- D1 hat im Plan keinen Typ. Auf den Fotos ist es ein 80286 (Siemens oder Intel).
- D2 und X4 werden laut Plan nicht bestückt, auf den Fotos sind sie leer.

## Unsichere Lesungen

| Unterlage | Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|---|
| Leiterplatte CPU | Widerstand links oben | 3R2 | kaum lesbar |
| Leiterplatte CPU | Widerstand neben 1D7 | 4R2 | kaum lesbar, durch Ausschluss bestimmt |
| Leiterplatte CPU | Namenszüge | nachgezeichnet | nicht sicher lesbar |
| Stückliste CPU | Pos. 22 „Kühlkörper" | mit „?" | nur aus Zeichnung und Foto gedeutet |
