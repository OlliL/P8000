! P.SCANZ.p: /usr/bin/plzsys 0x71b6..0x7404 (PLZ/SYS), its data 0x7d6a..0x7dae. !

scanz MODULE

EXTERNAL
  p4ABA PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p5802 PROCEDURE
  x6557 BYTE
  x6ED8 BYTE
  x7B10 BYTE
  x7B12 WORD
  x7B16 BYTE
  x7B1A BYTE
  x7B1B BYTE
  x7B1C ARRAY [478 BYTE]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.SCANZ.p%T1.1 11/05/81 10:41:11 - 87wega3.2c.%00'

GLOBAL

  p71B6 PROCEDURE (a1 BYTE)
  ENTRY
    x7B1A := x6ED8 - 1
    p4ABA(a1)
  END p71B6

  p71D6 PROCEDURE
  ENTRY
    p4CD2
    IF x7B1C[x7B16]
    CASE 6 7 8 3 2 THEN
      p71B6(1)
    FI
  END p71D6

  p720E PROCEDURE
  LOCAL
    v1 WORD
    v2 WORD
    u1 WORD
  ENTRY
    p4CD2
    x7B10 := 2
    x7B12 := WORD (x7B16 - %30)
    DO
      p5802
      IF x7B1C[x7B16] <> 8 THEN EXIT FI
      IF x7B12 > %1999 THEN
        IF x6557 = 0 THEN
          p71B6(%F0)
        ELSE
          p71B6(%0A)
        FI
        x7B12 := 0
      FI
      v2 := x7B12 * %0A
      v1 := WORD (x7B16 - %30)
      IF %FFFF - v1 < v2 THEN
        IF x6557 = 0 THEN
          p71B6(%F0)
        ELSE
          p71B6(%0A)
        FI
      FI
      x7B12 := v2 + v1
    OD
    p71D6
  END p720E

  p72CA PROCEDURE RETURNS (r1 BYTE, r2 BYTE)
  ENTRY
    p4CD2
    r2 := 0
    IF x7B1C[x7B16] = 8 THEN
      r1 := x7B16 - %30
    ELSE
      IF x7B1C[x7B16] = 6 THEN
        r1 := x7B16 AND %4F - %37
      ELSE
        r2 := 1
      FI
    FI
  END p72CA

  p7324 PROCEDURE
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    p4CD2
    x7B10 := 2
    p5802
    v1, v1b := p72CA
    IF v1b = 1 THEN
      p71B6(%0D)
    ELSE
      x7B12 := WORD v1
      DO
        p5802
        v1, v1b := p72CA
        IF v1b = 1 THEN EXIT FI
        IF x7B12 > %0FFF THEN
          IF x6557 = 0 THEN
            p71B6(%F0)
          ELSE
            p71B6(%10)
          FI
          x7B12 := 0
        FI
        x7B12 := x7B12 * %10 + WORD v1
      OD
    FI
    p71D6
  END p7324

  p73C8 PROCEDURE RETURNS (r BYTE)
  ENTRY
    IF x7B1C[x7B1B] = 4 ANDIF x7B1C[x7B16] <> 4 THEN
      r := 1
    ELSE
      r := 0
    FI
  END p73C8

END scanz
