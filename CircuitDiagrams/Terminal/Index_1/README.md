# P8000 Terminal, Index 1

Stromlaufplan und Leiterplatte als KiCad-Projekt, in Arbeit. Ziel ist eine Leiterplatte, die dem Original möglichst genau entspricht. Aufgenommen ist sie nach Scans, Fotos und Messungen an vorhandenen Leiterplatten.

Stand: 02.01.2027

## Dateien

| Datei | Inhalt |
|---|---|
| `kicad/Terminal.kicad_pro` | KiCad-10-Projekt mit Stromlaufplan (4 Blätter) und Leiterplatte |

Symbole und Footprints, die KiCad nicht mitbringt, liegen in `../../P8000.kicad_sym` und `../../P8000.pretty`.

## Regeln für die Leiterplatte

- Sichtbare Leiterbahnen werden nicht verändert, nur berichtigt, wenn ein Foto es belegt.
- Unter Bauteilen verdeckte Bahnen sind nach bestem Wissen ergänzt.
- Nachträglich eingelötete Drähte liegen auf der Innenlage `In1.Cu`.
- Offene Bahnen des Originals bleiben erhalten.

## Zwei Plätze für den Leistungstransistor

Am Kühlkörper gibt es zwei Gruppen von je drei Löchern, elektrisch parallel. Je nach Leiterplatte ist eine davon bestückt. **Nur einen Transistor bestücken.** Beide sitzen mit der Schrift zur Platinenmitte.

| Name | Platz | Typ | Anschlüsse von oben nach unten |
|---|---|---|---|
| 1VT2 | obere drei Löcher | BDT92 | Basis, Kollektor, Emitter |
| 2VT2 | untere drei Löcher | KT818B | Emitter, Kollektor, Basis |

Der Plan nennt das Bauteil nur VT2, die Vorsätze 1 und 2 sind ergänzt. Die Anschlussfolge des KT818B ist aus den Leiterbahnen abgeleitet, nicht aus einem Datenblatt.

## Netzteil

- **+5 V:** selbstschwingender Schaltregler aus 3S1, VT2, VD4 und T1. R18 stellt die Spannung ein, gerechnet etwa 237 Ω für 5,0 V, 0 Ω für 2,5 V und 1 kΩ für 13 V. Schleifer und Pin auf der Spulenseite sind verbunden (gemessen, die Bahn liegt unter R18).
- **Einstellen ohne Gefahr für die ICs:** XS3 abziehen. Der Ausgang (Pin 2) ist auf der Leiterplatte nicht mit +5 V der Logik (Pin 1) verbunden. Danach unter Last nachmessen.
- **±12 V:** gerechnet etwa ±12,7 V. 1R14 und 2R14 sind 2,15 kΩ (am Original bestätigt).

## Anders als im alten Plan

- **2D10:** Ausgang 15 geht an 1D11.8 und 2D11.8, Ausgang 14 an 3D11.8 und 4D11.8. Im alten Plan ist es umgekehrt. Nach Foto berichtigt, 2D10.15 an 1D11.8 gemessen.

## Gemessen: Verbindungen unter der V.24-Buchse

Alle wie gezeichnet, mit gesteckten Brücken gemessen:

- XB5.10 an C7.2, über Brücke 8–9 an GND
- XB5.12 an 1S1.1, XB5.13 an R5.1, XB5.14 an Brückenstift 12, XB5.19 an VT1.1
- D13.1 an D7.3, D3.12 an D9.11

## Nicht sicher

Lage in mm wie in KiCad angezeigt (Seitenkoordinaten).

| Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|
| Bahn P31 unter der V.24-Buchse, x = 41,35 bis 42,62 | nach Foto begonnen, Rest ergänzt | nur der Verlauf unter der Buchse, die Verbindung ist gemessen |
| +5V (103,58 / 146,2) – 1D21.21, (115,01 / 169,07) – (115,01 / 171,6), (169,62 / 143,67) – 3D15.14 | vorn verbunden | verdeckt, ergänzt |
| Durchkontaktierungen +5V (103,58 / 45,88), GND (87,07 / 193,2) und (103,58 / 236,38) | vorn offen | Anschluss unter 3D8, 1D10 und 1D4 verdeckt |
| Bahn von (179,78 / 106,84) bis (111,2 / 236,38) | offen, ohne Netz | an keinem Bauteil gefunden, vermutlich für eine spätere Ausführung |

Die fünf offenen Durchkontaktierungen sind im Projekt als begründete DRC-Ausnahmen eingetragen.
