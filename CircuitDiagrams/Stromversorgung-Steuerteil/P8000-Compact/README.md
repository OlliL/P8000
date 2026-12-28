# P8000 compact, Stromversorgung, Steuerteil

Neuzeichnung als SVG und durchsuchbares PDF. Vorlagen sind zwei Fotos. Diese Datei nennt alles, was **fehlt**, vom Original **abweicht** oder **nicht sicher** ist.

Stand: 28.12.2026

## Unterlagen

| Unterlage | Vorlage | Art |
|---|---|---|
| Stromlaufplan (Rs 721 124-2, Änderungsstand 0) | Foto, **nur rechte Blatthälfte** | Neuzeichnung des sichtbaren Teils |
| Leiterplatte, bestückt (Rs 721 086-3, Änderungsstand 1) | Foto, rechts knapp angeschnitten | Neuzeichnung |
| Stückliste (Rs St 721 086-086-4) | liegt nicht vor | fehlt |

Die Baugruppe ist eine andere Konstruktion als das Steuerteil des P8000 (`../P8000`). Bauteilnamen sind nicht übertragbar.

## Dateien

| Datei | Inhalt |
|---|---|
| `Steuerteil_P8000-Compact_Leiterplatte.pdf` | Leiterplatte, bestückt, 1 Blatt |
| `Steuerteil_P8000-Compact_Stromlaufplan.pdf` | Stromlaufplan, 1 Blatt |
| `svg/` | dieselben Blätter einzeln als SVG |
| `original/` | die Vorlagen als PNG (siehe unten) |

Die PDFs enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

Die Vorlagen sind lesbar gedreht. Die Fotos sind in 16 Graustufen mit weißem Grund umgerechnet, damit sie klein und gut lesbar bleiben.

## Was fehlt

- **Linke Hälfte des Stromlaufplans.** Der Bildrand ist als Strichlinie gezeichnet, Leitungen enden dort. Ergänzt wurde nichts.
- Diese 34 Bauteile stehen auf der Leiterplatte, aber nicht lesbar im sichtbaren Teil des Stromlaufplans: 1C4, 3C4, 2C13, 3C13, 1C14, C16, 1D3, D4, 3R2, 6R5, 8R5, 11R5, 14R5, 1R12, 2R12, 2R13, 3R15, 5R15, 1R17 bis 6R17, 1R18, 3R18, 1R20, 1R22, R31, 4VD5, 6VD5, 4VT3, 6VT3, 3VT4, dazu der Stecker XB1.
- Am linken Bildrand stehen Namensreste („13", „D5", „2") und eine Ecke eines Schaltkreises. Sie sind so gezeichnet, wie sie zu sehen sind.
- Rechts sind zwei Widerstandsnamen bis auf die führende „1" abgeschnitten: der Vorwiderstand der LED 8B1 und der Widerstand am Koppler 2U1. Infrage kommen vermutlich 11R5 und 14R5.

## Geprüft gegen

- **Stromlaufplan gegen Leiterplatte:** Alle lesbaren Bauteilnamen des Stromlaufplans gibt es auf der Leiterplatte.
- **Rastertabelle der Leiterplatte:** 53 Widerstände (12,5 mm), 8 Kondensatoren (17,5 mm) und 2 Kondensatoren (20 mm) stimmen in Namen und Anzahl mit der Bestückung überein.

Die Anschlüsse der Schaltkreise sind nicht gegen Datenblätter geprüft.

## Das haben wir geändert

Am Inhalt nichts.

**Änderungen nur an der Darstellung**

- Die Verzerrung der Fotos ist herausgerechnet, Linien sind gerade gezogen.
- Blattgröße (A2 und A3) und Lage auf dem Blatt folgen aus der Zeichnungsnummer und den Maßen des Schriftfelds; die Blattränder sind auf den Fotos nicht zu sehen.
- Ein schwacher, unleserlicher Abdruck neben dem Schriftfeld ist weggelassen.
- Namen in engen Lücken sind etwas kleiner geschrieben oder leicht verschoben.

## Unsichere Lesungen

| Unterlage | Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|---|
| Stromlaufplan | XB2, Kontakt 4 | (ϑ) | Handzeichen, als Theta (Temperatur) gelesen |
| Stromlaufplan | Spalte Datum, Technol. | leer | nicht lesbar |
| Stromlaufplan | 2D7, Anschluss unten | 1 | sehr schwach |
| Leiterplatte | Mitteilung | 406051 | letzte Ziffer beschädigt |
| beide | Namenszüge | nachgezeichnet | nicht sicher lesbar |
