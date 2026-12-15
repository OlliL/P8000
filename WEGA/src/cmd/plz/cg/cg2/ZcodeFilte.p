! ZcodeFilte.p: /usr/lib/plzcg2 0xf356..0xf4d2 (PLZ/SYS), its data 0xa23a..0xa2a6. !

zcodefilte MODULE

EXTERNAL
  p095C PROCEDURE RETURNS (BYTE)
  p13F6 PROCEDURE (BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ZcodeFilte.p%T1.1 11/05/81 12:35:18 - 87wega3.2c.%00'

GLOBAL
  xA26F BYTE

INTERNAL
  xA270 BYTE

GLOBAL
  xA272 WORD

GLOBAL

  pF356 PROCEDURE RETURNS (r BYTE)
  ENTRY
    IF xA26F > 0 THEN
      r := p095C
      xA272 += 1
      xA26F -= 1
    ELSE
      DO
        IF p095C
        CASE 0 THEN
        CASE 3 THEN
          p13F6(%C3)
        CASE %41 THEN
          xA26F := p095C
          xA270 := p095C
          IF xA26F <> 0 THEN
            r := p095C
            xA272 += 1
            xA26F -= 1
            EXIT
          FI
        CASE %20 THEN
          r := p095C
          xA272 += 1
          EXIT
        ELSE
          p13F6(%C4)
        FI
      OD
    FI
  END pF356

  pF3E8 PROCEDURE RETURNS (r1 BYTE, r2 BYTE, r3 BYTE)
  ENTRY
    r1 := 0
    IF xA26F > 0 THEN
      r2 := p095C
      xA272 += 1
      xA26F -= 1
    ELSE
      DO
        IF p095C
        CASE 0 THEN
        CASE 3 THEN
          r1 := 3
          EXIT
        CASE %41 THEN
          xA26F := p095C
          xA270 := p095C
          IF xA26F <> 0 THEN
            r2 := p095C
            xA272 += 1
            xA26F -= 1
            EXIT
          FI
        CASE %20 THEN
          r2 := p095C
          xA272 += 1
          EXIT
        CASE %0C THEN
          IF p095C
          CASE 0 THEN
          CASE 1 3 THEN
            r1 := %0C
            r2 := p095C
            EXIT
          CASE 2 THEN
            r1 := %20
            r2 := p095C
            r3 := p095C
            EXIT
          ELSE
            p13F6(%C6)
          FI
        ELSE
          p13F6(%C5)
        FI
      OD
    FI
  END pF3E8

END zcodefilte
