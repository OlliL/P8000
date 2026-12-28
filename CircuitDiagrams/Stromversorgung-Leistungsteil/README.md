# P8000 Stromversorgung, Leistungsteil

Neuzeichnung der Originalunterlagen als SVG und durchsuchbares PDF. Diese Datei nennt alles, was vom Original **abweicht**, und alles, was **nicht sicher** ist.

Stand: 28.12.2026

## Unterlagen

| Unterlage | Vorlage | Art |
|---|---|---|
| Stromlaufplan (Ms 889 227-3) | Scan | Neuzeichnung |
| Leiterplatte, bestückt (Ms 889 225-3, Änderungsstand 2) | Scan | Neuzeichnung |
| Stückliste, 4 Blätter (Ms st 889225-225-4) | Scans | Neuzeichnung |

## Dateien

| Datei | Inhalt |
|---|---|
| `Leistungsteil_Leiterplatte.pdf` | Leiterplatte, bestückt, 1 Blatt |
| `Leistungsteil_Stromlaufplan.pdf` | Stromlaufplan, 1 Blatt |
| `Leistungsteil_Stueckliste.pdf` | Stückliste, 4 Blätter |
| `svg/` | dieselben Blätter einzeln als SVG |
| `original/` | die Vorlagen als PNG (siehe unten) |

Die PDFs enthalten alle Blätter mit Lesezeichen; Rahmen, Plan und Notizen sind Ebenen und lassen sich im PDF-Betrachter abschalten.

Die Vorlagen sind lesbar gedreht. Die 1-Bit-Scans sind sonst unverändert. Die Stücklisten sind in 16 Graustufen mit weißem Grund umgerechnet, damit sie klein und gut lesbar bleiben. Dort ist auch der schwarze Scanrand entfernt. Bl. 4 der Stückliste hat einen sehr körnigen Grund. Dort sind alle Flächen ohne Schrift weiß gesetzt, die Schrift stammt aus dem Scan und ist nicht nachgezeichnet.

## Geprüft gegen

- **Untereinander:** Bauteilnamen und Mengen in Stromlaufplan, Stückliste und Leiterplatte. Die Rastertabelle der Leiterplatte passt in Anzahl und Lochabstand zu den gezeichneten Bauteilen.
- **Übliche Beschaltung:** D1 (B 3370 V, entspricht LM337): Anschlüsse 1 = Einstellung, 2 = Eingang, 3 = Ausgang. Mit R11 = 2,26 kOhm und R12 = 261 Ohm ergeben sich rechnerisch -12,1 V. Die Schutzdioden 1VD6 und 3VD6 sind richtig gepolt.
- **Hardwarehandbuch, Kapitel Stromversorgung:** zwei Leistungsteile auf einer Leiterplatte (+5 V mit -12 V, und +12 V), -12 V aus dem 5-V-Wandler.

Fotos der Baugruppe lagen nicht vor.

## Das haben wir geändert

Die Änderung steht mit Datum auch im Korrekturblock des Blatts.

| Unterlage | Original | Neuzeichnung | Begründung |
|---|---|---|---|
| Stromlaufplan, Kondensator an D1 | C11 | 1C11 | Stückliste (1C11-2C11) und Leiterplatte |

**Änderungen nur an der Darstellung**

- Knicke, Flecken und Abhakstriche sind weggelassen, Linien gerade gezogen.
- 2VT1 hat im Original am Kollektor eine Verdickung wie ein zweiter Emitterpfeil. Gezeichnet ist er wie 1VT1.
- Namen in engen Lücken der Leiterplatte sind kleiner geschrieben oder leicht verschoben.
- Stückliste, Lfd.-Nr. 7: das doppelte, im Original von Hand gestrichene „tgl" ist weggelassen.
- Stücklistenblätter mit anderem Druckvordruck sind an das Layout der übrigen Blätter angeglichen.
- Unterschriften sind nachgezeichnet, gleiche Namen teils vom selben Zug übernommen.

## So gelassen, obwohl auffällig

| Unterlage | Stelle | Bemerkung |
|---|---|---|
| Stückliste | Lfd.-Nr. 47 und 48 | fehlen im Original |
| Stückliste | 1VT1, 2VT1, 1VD4, 2VD4, 1VD5, 2VD5 | nicht einzeln aufgeführt; vermutlich in den kompletten Kühlblechen und Kühlkörpern (Lfd.-Nr. 42 bis 44) enthalten |

## Unsichere Lesungen

| Unterlage | Stelle | Gezeichnet | Was unsicher ist |
|---|---|---|---|
| Stückliste | Lfd.-Nr. 6 | SAY 12 TGL 25184 „1 2/4" | im Steuerteil steht „12/4" |
| Stückliste | Lfd.-Nr. 23 | 23.309 | Ziffern teils beschädigt |
| Leiterplatte | „Ersatz für" | gl. Nr. AZ (e) | sehr schwach gedruckt |
| alle | Namenszüge | nachgezeichnet | nicht sicher lesbar |
