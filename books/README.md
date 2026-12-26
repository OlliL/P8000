# P8000-Bücher

Jedes Buch liegt in `<Buch>/<Ausgabe>/`:

| Datei | Inhalt |
|---|---|
| `book.txt` | der ganze Text, UTF-8, durchsuchbar mit `grep` |
| `book.toml` | Titel, Version, Umschlag, Unterstreichungen, Bilder |
| `img/` | Zeichnungen (SVG) |
| `<Buch>.pdf` | erzeugt, nicht von Hand ändern |

## PDF erzeugen

    make

Nötig sind Python ab 3.11 und beim ersten Aufruf eine Netzverbindung (`make` legt `.venv` an).
Die Schriften liegen in `fonts/`, Systemschriften werden nicht benutzt.

## Text ändern

- Eine Seite hat höchstens 65 Zeilen. Zeile 1 bleibt normalerweise leer, in Zeile 2 steht die Kopfzeile.
- Seiten sind durch ein Formfeed-Zeichen (`^L`) getrennt. Leerzeilen am Seitenende sind nicht nötig.
- Tabulatoren sind nicht erlaubt.
- Danach `version` in `book.toml` erhöhen und `make` aufrufen.

## Unterstreichungen

    [unterstrichen]
    7 = "5:1,5-14 51:1,5-16"     # Seite 7: Zeile 5, Spalte 1 und 5 bis 14; Zeile 51 ...

Seite, Zeile und Spalte zählen ab 1. Steht an einer Stelle kein Text mehr, warnt `mkbook.py`.

## Bilder

    [[bild]]
    seite  = 214
    datei  = "img/seite214.svg"
    x      = 20.46     # mm von links
    y      = 16.93     # mm von oben
    breite = 100       # mm, bei SVG optional, sonst Originalgröße

Der Platz für das Bild wird im Text mit Leerzeilen freigehalten. Schriften im SVG: `Liberation Sans`
(normal, fett) und `Courier Prime` (normal, kursiv).

## Umschlag

    [umschlag]
    vorne  = "wega-vorn.svg"                     # Vorlage aus covers/
    hinten = "wega-heim-electric-hinten.svg"
    reihe  = "SOFTWARE"
    titel1 = "DIENSTPROGRAMME"
    titel2 = "BAND B"
    geraet = "P8000"

Die Vorlagen in `covers/` ersetzen die erste und letzte Seite. `{{titel1}}` usw. im SVG wird durch den Wert
aus `book.toml` ersetzt. Koordinaten in den Vorlagen sind Millimeter im gedruckten Original. Die Schriftzüge
und das EAW-Zeichen liegen als transparente SVGs in `covers/logos/`. Ohne `[umschlag]` wird die
ASCII-Fassung aus `book.txt` gesetzt.

Vorhandene Vorlagen: `wega-vorn`, `wega-heim-electric-hinten` (blau), `weiss-vorn`, `weiss-hinten`
(UDOS, IS/M, OS/M und frühe WEGA-Bände; hinten mit `druck = "Ausgabe August 1986"`) und `hardwarehandbuch-vorn`.

Weitere Rückseiten nach den alten Abschriften: `weiss-hinten-zentriert` (UDOS, IS/M, Einführung; `druck` darf leer
sein) und `wega-exporteur-hinten` (WEGA-Systemhandbuch, mit `druck`).

## Abweichender Satz

Ohne Angabe gilt 10 pt im Raster 6 × 9,05 pt. Andere Werte (in Punkt) für das ganze Buch oder einzelne Zeilen:

    [satz]
    grad   = 8
    x      = 21.8       # linker Rand
    spalte = 4.704      # Zeichenbreite; zeile = Zeilenabstand, y = Grundlinie der ersten Zeile

    [[schrift]]
    seite  = 112
    zeilen = "7-60"
    grad   = 8          # auch x, spalte, fett = true

## Hinweis auf die Abschrift

    abschrift = "Digitale Abschrift: O. Lehmann, Version {version}"

steht klein unten auf der ersten leeren Innenseite, mit `abschrift_seite = 2` auf einer bestimmten Seite.

## Vergleich mit den alten PDFs

    make check ALT=/pfad/zum/alten/books

vergleicht Zeichen, ihre Lage und Unterstreichungen (benötigt `mutool`). `tools/import_book.py` übernimmt
ein Buch aus dem alten Bestand.

## Schriften

Alle Schriften stehen unter der SIL Open Font License 1.1, die Lizenztexte liegen daneben:
Courier Prime und Liberation Sans.
