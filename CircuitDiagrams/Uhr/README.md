# P8000 Uhr (Timer, Echtzeituhr mit Zeitmodul U 1301)

Neuzeichnung als SVG und durchsuchbares PDF. Vorlagen sind zwei Fotos der Originalzeichnungen. Diese Datei nennt alles, was vom Original **abweicht** oder **nicht sicher** ist.

Stand: 28.12.2026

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
| `svg/` | dieselben Blätter einzeln als SVG |
| `original/` | die Vorlagen als PNG (siehe unten) |

Die PDFs enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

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
