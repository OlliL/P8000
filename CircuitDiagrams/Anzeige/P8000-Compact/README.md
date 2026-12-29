# P8000 compact Anzeige (Leuchtdioden, RESET- und NMI-Taste)

Neuzeichnung als SVG und durchsuchbares PDF. Vorlage ist ein Foto der Originalzeichnung. Diese Datei nennt alles, was vom Original **abweicht** oder **nicht sicher** ist.

Stand: 29.12.2026

## Unterlagen

| Unterlage | Vorlage | Art |
|---|---|---|
| Stromlaufplan (Rs 721 020-3, Änderungsstand 1) | Foto | Neuzeichnung |
| Anzeigeleiterplatte, bestückt (Rs 721 012-4) | liegt nicht vor | – |
| Anzeigeleiterplatte (Rs 721 013-4) | liegt nicht vor | – |
| Anzeigeleitung (Rs 721 016-4) | liegt nicht vor | – |

## Dateien

| Datei | Inhalt |
|---|---|
| `Anzeige_P8000-Compact_Stromlaufplan.pdf` | Stromlaufplan, 1 Blatt |
| `svg/` | dasselbe Blatt als SVG |
| `kicad/` | Stromlaufplan als KiCad-10-Projekt, dazu `Anzeige.pdf` und die Netzliste `Anzeige.net` (siehe „KiCad-Fassung“) |
| `original/` | die Vorlage als PNG (siehe unten) |

Rahmen und Plan sind im PDF Ebenen und lassen sich im PDF-Betrachter abschalten.

Das Foto ist in 16 Graustufen mit weißem Grund umgerechnet, damit es klein und gut lesbar bleibt.

## Geprüft gegen

- **Anschlussbelegung der Schaltkreise:** D1 (DL 132) und D2 (DL 037) entsprechen der üblichen Belegung; alle acht Gatter sind genau einmal verwendet.
- **Zweiter Plan (LED & Switch PCB, 2008):** Schaltung, Lötaugen 1 bis 8 und Stecker XS11 stimmen überein. Der Lüfterstecker liegt dort an +5V (Pin 2) statt an +12V (Pin 3). Andere Werte stehen an den Vorwiderständen der Leuchtdioden: +5V 262 Ω statt 178, +12V und −12V 1 kΩ statt 511. Die Werte des Originals sind plausibler: Sie ergeben 16 bis 19 mA wie bei den gelben Leuchtdioden (150 Ω), und 262 Ω gibt es in keiner Normreihe.

## Das haben wir geändert

Am Inhalt nichts.

**Änderungen nur an der Darstellung**

- Die Verzerrung des Fotos ist herausgerechnet, Linien sind gerade gezogen. Blattrand und Feldeinteilung sind ergänzt, wo das Foto sie nicht zeigt.
- Namen in engen Lücken sind etwas kleiner geschrieben oder leicht verschoben, ebenso der senkrechte Text „P8000 compact" am Schriftfeld.

## KiCad-Fassung

`kicad/Anzeige.kicad_pro` enthält den Stromlaufplan auf einem Blatt (A4). Anordnung, Namen und Werte sind wie im Original, auch 1C2 = 0,4 µ und der Lüfter an +12V. Symbole und Footprints, die KiCad nicht mitbringt, liegen in `../../P8000.kicad_sym` und `../../P8000.pretty`.

Nur die Darstellung ist anders: Die Gatter haben die amerikanische Form, die Versorgung der Schaltkreise ist als eigenes Symbol gezeichnet, und 1C1/2C1 sitzen etwas rechts von 1R2/2R2. Das Lagebild der Leiterplatte fehlt, die Footprints sind deshalb angenommen.

## Auffälligkeiten, so gelassen

- **1C2 = 0,4 µ:** Das entsprechende 2C2 im gleich aufgebauten NMI-Zweig hat 0,1 µ. Vermutlich ein Schreibfehler, 0,4 µ steht aber so im Original.
- Die Leuchtdiode an +12V heißt „+12", die an −12V „-12V".
- Der Kontakt von 1S1 ist im Foto ausgefüllt, der von 2S1 offen.

## Unsichere Lesungen

| Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|
| Gez., Datum | 20.5. | Monat, auch 6 möglich; 5 passt zum Prüfdatum 7.6. |
| Änderung 0, Datum | 1.11.88 | Jahr verschmiert |
| Lötaugen 2 bis 8 | Nummern | verschwommen, aus der Reihenfolge bestätigt |
| Stecker XB111 | nachgezeichnet | feine Linien laufen im Foto ineinander |
| unter „EAW", Blattrand | weggelassen | Kürzel, im Foto abgeschnitten |
| Namenszüge | nachgezeichnet | nicht lesbar |
