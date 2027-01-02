# P8000 Schaltpläne, Leiterplatten und Stücklisten

Neuzeichnungen der Originalunterlagen des P8000 und P8000 compact (EAW) als SVG und durchsuchbares PDF, dazu die Originale. Außerdem liegt hier die Neuentwicklung einer LAN-Karte.

## Originalunterlagen

| Ordner | Baugruppe |
|---|---|
| `16-Bit-Rechner/` | `GLE` (Entwicklungsmuster, vor 3/87), `Index_1`, `Index_4` |
| `8-Bit-Rechner/` | Index 1 |
| `Dynamischer-RAM/` | `Index_1` (256 KByte), `Index_3` (DRAM.3, 256 KByte und 1 MByte) |
| `Winchester-Disk-Controller/` | `Index_1`, `Index_3` |
| `Stromversorgung-Leistungsteil/` | Leistungsteil |
| `Stromversorgung-Steuerteil/` | `P8000`, `P8000-Compact` |
| `Anzeige/` | Leuchtdioden, RESET- und NMI-Taste: `P8000`, `P8000-Compact` |
| `Terminal/` | `Index_1` (KiCad-Projekt, in Arbeit) |
| `Uhr/` | Uhr (Timer) |
| `WDOS/` | WDOS-Erweiterungsmodul, CPU- und RAM-Karte |

## Neuentwicklung

| Ordner | Inhalt |
|---|---|
| `P8000_Ethernet/` | LAN-Karte (Ethernet) für den 16-Bit-Rechner, **in Planung**: [Anforderungen](P8000_Ethernet/REQUIREMENTS.md), [Schaltung](P8000_Ethernet/HARDWARE.md) und [Verdrahtungsliste](P8000_Ethernet/WIRING.md), auf Englisch. Keine Unterlage von EAW, noch nichts gebaut |

## Hilfsmittel

| Ordner | Inhalt |
|---|---|
| `Rahmen/` | leere Zeichnungsrahmen |
| `P8000.kicad_sym`, `P8000.pretty/` | gemeinsame KiCad-Bibliothek: Symbole und Footprints |
| `werkzeuge/` | Skripte, mit denen die Blätter gezeichnet und geprüft werden |

## Aufbau je Baugruppe (Originalunterlagen)

- `README.md`: Unterlagen, Abweichungen vom Original, unsichere Stellen
- `<Baugruppe>_Stromlaufplan.pdf`, `_Leiterplatte.pdf`, `_Stueckliste.pdf`: jeweils alle Blätter
- `svg/`: dieselben Blätter einzeln
- `original/`: Scans und Fotos der Vorlagen als PNG, lesbar gedreht

Was es nicht gibt, fehlt. Rekonstruktionen ohne Originalunterlage sind im README und auf dem Blatt gekennzeichnet.
