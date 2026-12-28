# Werkzeuge

Python-Skripte, mit denen die Blätter gezeichnet, geprüft und abgelegt werden. SVG und PDF entstehen beide direkt aus derselben Quelle (`blatt_*.py`, `stl_*.py`), keines aus dem anderen.

## Einrichten

    python3 -m venv ~/.cache/p8000-env
    ~/.cache/p8000-env/bin/pip install -r requirements.txt

Ein anderes Python wird mit `P8000_PYTHON=...` gewählt. Aus dem System kommen die Schriften URW Base 35 und Courier 10 Pitch (`c0419bt_.pfb`, für die Stücklisten) und `pdftotext`. Skripte aus diesem Ordner heraus aufrufen. Zwischenergebnisse liegen in `_arbeit/` (nicht im Repo).

## Bauen

| Aufruf | Wirkung |
|---|---|
| `bau_alle.sh` | alles neu: SVGs und Gesamt-PDFs. Nach dem Klonen einmal nötig, bevor einzelne Blätter gebaut werden |
| `bau.sh I4_09` | ein Blatt bauen und prüfen (Text auffindbar, enge Stellen), Gesamt-PDF aktualisieren |
| `stl_zeichnen.py`, `stl_zeichnen4.py`, `stl_zeichnen8.py` | Stücklisten 16-Bit Index 1, 16-Bit Index 4, 8-Bit |
| `stl_neu.py DR\|LT\|ST\|W1\|W1V`, `stl_rek.py D3\|UH\|WD1\|WD2` | übrige Stücklisten und Rekonstruktionen |
| `plan_leerrahmen.py` | leere Rahmen (A, B und C werden nicht überschrieben) |
| `ablage.py` | Gesamt-PDFs aus den Einzelblättern zusammenfügen |

Blattnamen: `I1`, `I4`, `GLE` = 16-Bit; `R8` = 8-Bit; `DR` = DRAM; `LT`, `ST`, `SC` = Leistungsteil, Steuerteil, Steuerteil Compact; `UH` = Uhr; `AZ` = Anzeige; `W1`, `W3` = WDC Index 1 und 3; `WD2` = WDOS-RAM-Karte; `LP...` = Leiterplatten.

`P8000_ZIEL=/pfad/CircuitDiagrams` schreibt an eine andere Stelle, zum Beispiel zum Probieren.

## Prüfen

- `plan_pruefen.py`, `plan_abstand.py`, `ablage_pruefen.py`: Text im PDF, Abstände, Gesamt-PDFs gegen Einzelblätter
- `cross_*.py`, `abgleich_*.py`, `nb_pins.py`, `r8_pins.py`, `stecker_r8.py`, `sym_pins.py`: Anschlüsse, Bauteile und Mengen zwischen den Unterlagen vergleichen

## Neue Vorlagen

- `nb_drehen.py`, `r8_drehen.py`, `plan_passpunkte*.py`, `plan_ausrichten.py`, `r8_entzerren.py`, `foto_*.py`: Scan oder Foto drehen, ausrichten, entzerren
- `lupe.py`, `lp_raster.py`, `plan_paar.py`, `plan_diff.py`, `zwei.py`: Ausschnitte ansehen und vergleichen
- `scan_grau.py EIN AUS 90`: Scan drehen und in 16 Graustufen mit weißem Grund umrechnen; mit `foto` für Fotos mit flauem Kontrast, mit `fleckig` für körniges Druckerpapier
- `liste_saeubern.py PDF SEITE EIN AUS [KONTROLLE]`: Druckerlisten auf körnigem Papier säubern. Die gezeichnete Stückliste sagt, wo Schrift steht; diese Flächen sind gesperrt, der Rest wird weiß. KONTROLLE zeigt Gelöschtes rot und Gesperrtes blau. `originale_bauen.py` ruft es selbst auf
- `originale_bauen.py ZIEL`: alle Bilder in `original/` neu erzeugen (erwartet die Rohscans neben den Skripten und in `P8000_SCANS`)
- `stl_auf.py`, `stl_laden.py`: erwarten die Rohscans in `scans/` oder in `P8000_SCANS`
- `originale.json`: Zuordnung der ursprünglichen Scan-Namen zu `original/`

Die Skripte sind auf diese Unterlagen zugeschnitten, viele Koordinaten stehen fest im Code.
