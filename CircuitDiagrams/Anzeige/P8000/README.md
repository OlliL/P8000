# P8000 Anzeige (Leuchtdioden, RESET- und NMI-Taste)

Stromlaufplan und Leiterplatte als KiCad-Projekt. **Eine Originalzeichnung ist nicht überliefert.** Beides ist von einer vorhandenen Leiterplatte (Aufdruck „EAW 889133“) nach Fotos und Messungen aufgenommen. Diese Datei nennt, woher die Angaben stammen und was **nicht sicher** ist.

Stand: 29.12.2026

## Dateien

| Datei | Inhalt |
|---|---|
| `kicad/Anzeige.kicad_pro` | KiCad-10-Projekt mit Stromlaufplan und Leiterplatte |
| `kicad/Anzeige.pdf` | Stromlaufplan, 1 Blatt |
| `kicad/Anzeige_Leiterplatte.pdf` | Bestückungs- und Lötseite, Maßstab 1:1 |
| `kicad/Anzeige.net` | Netzliste |
| `kicad/gerber/` | Gerber- und Bohrdaten |

Symbole und Footprints, die KiCad nicht mitbringt, liegen in `../P8000.kicad_sym` und `../P8000.pretty`.

## Woher die Angaben stammen

- **Schaltung:** Leiterzüge der Lötseite, vom Foto abgenommen.
- **Namen der Bauteile und Anordnung im Plan:** von der Anzeige der P8000 compact (Rs 721 020-3) übernommen, gleiche Stelle = gleicher Name. Auf der Leiterplatte stehen keine Namen.
- **Vorwiderstände der Leuchtdioden:** an der Leiterplatte geprüft, von oben nach unten 511 (1R5), 178 (R4) und 511 Ω (2R5).
- **Lötaugen 1 bis 8:** Nummern stehen auf der Lötseite. LA1 ist ein eigener Name.
- **Belegung von XS11:** stimmt mit X11 des 8-Bit-Rechners überein. A4 und B4 sind frei.

Unterschiede zur P8000 compact: D2 ist ein DL000D, zwei seiner Gatter sind frei. Es gibt nur drei Leuchtdioden (kein RUN, kein UNIT16) und keinen Lüfterstecker. Die Tasten liegen zusätzlich an den Lötaugen 1 (NMI) und 2 (RESET).

## Gemessen

| Maß | Wert in mm |
|---|---|
| Leiterplatte | 190 × 50 × 1,5 |
| 6 Befestigungslöcher, Ø 3,2 | 4,3 und 45,2 von links; 7,3 / 94,95 / 182,5 von oben |
| 2 Löcher für die Kabelbefestigung, Ø 3,2 | 14,9 und 34,8 von links; 185,1 von oben |
| Leuchtdioden | 22 / 37 / 52 von oben |
| große Lötbefestigungen der Tasten | 11,7 Abstand, 19,15 und 30,85 von links; 143 und 173 von oben |

Von links heißt: Blick auf die Bestückungsseite, Leuchtdioden oben.

## Nicht sicher

| Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|
| 3C2, 4C2 | 0,1 µ | Wert angenommen |
| übrige Bauteile, seitliche Lage der Leuchtdioden | nach Foto | auf etwa 0,5 bis 1 mm genau |
| Bohrungen der Bauteile | 0,8 bis 1,3 mm | angenommen |
| Breite der Leiterbahnen | 0,4 und 0,8 mm | nach Foto geschätzt |
| oberer Rand der Lötseite | weggelassen | weiterer Schriftzug, vom Halteblech verdeckt |

**Vor einer Fertigung** das PDF in Originalgröße drucken und mit Leiterplatte und Frontplatte vergleichen.

## Anders als bei der Leiterplatte von EAW

- Das Original hat Leiterbahnen und Lötaugen nur auf der Lötseite. Die Leiterbahnen sind auch hier nur dort, die Lötaugen liegen aber auf beiden Seiten, die Bohrungen sind durchkontaktiert.
- Bestückungsdruck und Lötstopplack sind ergänzt.
- BR1 ist die Drahtbrücke auf der Bestückungsseite (+5V), der Name ist neu.
