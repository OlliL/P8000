! RegMap.p: /usr/lib/plzcg2 0xdfac..0xe6c2 (PLZ/SYS), its data 0x9c50..0x9d8a. !

regmap MODULE

TYPE
  RMAP ARRAY [4 BYTE]

EXTERNAL
  p13F6 PROCEDURE (BYTE)
  x03B2 BYTE
  x03DC ARRAY [256 BYTE]
  x04DC BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]RegMap.p%T1.1 11/05/81 12:17:56 - 87wega3.2c.%00'
  x9C81 ARRAY [21 RMAP]
  x9CD5 BYTE
  x9CD6 RMAP
  x9CDA ARRAY [16 BYTE] := [0 2 3 1 %0F 8 %0C 4 %FF %20 %30 %10 %F0 %80 %C0 %40]
  x9CEA ARRAY [80 BYTE] := [0 3 0 0 0 7 2 0 0 %0B 0 0 4 %0F %0A 0 0 0 6 1 %0C 0 0 5 0 0 %0E 9 0 0 0 %0D 0 2 4 2 8 6 4
      6 0 %0A %0C %0A 8 %0E %0C %0E 0 0 3 0 2 0 7 0 4 0 %0B 0 %0A 0 %0F 0 0 0 1 0 6 0 5 0 %0C 0 9 0 %0E 0 %0D 0]
  x9D3A ARRAY [16 BYTE] := [0 1 3 1 7 1 3 1 %0F 1 3 1 7 1 3 1]
  x9D4A ARRAY [16 BYTE] := [0 8 0 0 0 9 1 1 0 %0A 2 2 2 %0B 3 ...]
  x9D5A ARRAY [16 WORD] := [0 %0202 0 2 0 %0206 0 6 0 %020A 0 %0A 0 %020E 0 %0E]

GLOBAL

  pDFAC PROCEDURE
  ENTRY
    IF x9CD5 >= %14 THEN p13F6(%97) FI
    x9CD5 += 1
    x9C81[x9CD5][0] := x9C81[x9CD5 - 1][0]
    x9C81[x9CD5][1] := x9C81[x9CD5 - 1][1]
    x9C81[x9CD5][2] := x9C81[x9CD5 - 1][2]
    x9C81[x9CD5][3] := x9C81[x9CD5 - 1][3]
  END pDFAC

  pE044 PROCEDURE
  ENTRY
    IF x9CD5 > 0 THEN
      x9CD5 -= 1
    ELSE
      p13F6(%98)
    FI
  END pE044

  pE066 PROCEDURE
  ENTRY
    IF x9CD5 >= %14 THEN p13F6(%97) FI
    x9CD5 += 1
    x9C81[x9CD5][0] := x9C81[0][0]
    x9C81[x9CD5][1] := x9C81[0][1]
    x9C81[x9CD5][2] := x9C81[0][2]
    x9C81[x9CD5][3] := x9C81[0][3]
  END pE066

  pE0CE PROCEDURE RETURNS (r BYTE)
  ENTRY
    IF x9C81[x9CD5][0] = x9C81[0][0] ANDIF x9C81[x9CD5][1] = x9C81[0][1] ANDIF
        x9C81[x9CD5][2] = x9C81[0][2] ANDIF x9C81[x9CD5][3] = x9C81[0][3] THEN
      r := 1
    ELSE
      r := 0
    FI
  END pE0CE

  pE13E PROCEDURE
  ENTRY
    x9CD5 := 0
    x9C81[0][0] := 0
    x9C81[0][1] := 0
    x9C81[0][2] := 0
    IF x03B2 = 1 THEN
      x9C81[0][3] := %0F - %10
    ELSE
      x9C81[0][3] := %30 + %C0
    FI
    x9CD6[0] := 0
    x9CD6[1] := 0
    x9CD6[2] := 0
    x9CD6[3] := 0
  END pE13E

  pE19A PROCEDURE
  ENTRY
    x9CD6[0] := 0
    x9CD6[1] := 0
    x9CD6[2] := 0
    x9CD6[3] := 0
  END pE19A

INTERNAL

  pE1BE PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE) RETURNS (r1 WORD, r2 WORD, r3 WORD, r4 BYTE)
  ENTRY
    IF a1
    CASE 1 THEN
      r1 := %0F
      r2 := 2
    CASE 3 THEN
      r1 := %0E
      r2 := 4
    CASE 7 THEN
      r1 := %0C
      r2 := 8
    CASE %0F THEN
      r1 := 8
      r2 := 8
    FI
    IF a2 = 1 THEN
      r3 := 1
    ELSE
      r3 := 3
    FI
    IF a3 = 1 THEN
      r4 := 3
    ELSE
      r4 := 0
    FI
  END pE1BE

GLOBAL

  pE260 PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE) RETURNS (r WORD)
  LOCAL
    v1 WORD
    v2 WORD
    v3 WORD
    v4 BYTE
    v4b BYTE
    v5 BYTE
  ENTRY
    v5 := 1
    DO
      v1, v2, v3, v4 := pE1BE(a1, a2, a3)
      DO
        r := v1
        v4b := x9C81[x9CD5][v3]
        IF v3 = 0 THEN v4b := v4b OR v4 FI
        IF v5 = 1 THEN v4b := x9CD6[v3] OR v4b FI
        DO
          IF INTEGER r <= 0 THEN EXIT FI
          IF x9CDA[r] AND v4b = 0 THEN
            r += v3 * %0100
            RETURN
          FI
          r -= v2
        OD
        IF v3 <= 0 THEN EXIT FI
        v3 -= 1
      OD
      IF v5 <> 1 THEN EXIT FI
      v5 := 0
    OD
    r := 0
  END pE260

  pE352 PROCEDURE (a1 WORD) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    v1 := BYTE (a1 / %0100)
    v1b := BYTE a1
    IF x9C81[x9CD5][v1] AND x9CDA[v1b] = 0 THEN
      r := 1
    ELSE
      r := 0
    FI
  END pE352

  pE3A6 PROCEDURE (a1 WORD, a2 BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
  ENTRY
    v1 := BYTE (a1 / %0100)
    v1b := BYTE a1
    v2 := x9CD5
    IF a2 = 1 THEN v2 := v2 - 1 FI
    x9C81[v2][v1] := x9C81[v2][v1] OR x9CDA[v1b]
  END pE3A6

  pE416 PROCEDURE (a1 WORD)
  LOCAL
    v1 BYTE
  ENTRY
    v1 := BYTE (a1 / %0100)
    IF v1 = 2 ORIF v1 = 3 THEN x03DC[x04DC] := 1 FI
  END pE416

  pE448 PROCEDURE (a1 WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    v1 := BYTE (a1 / %0100)
    v1b := BYTE a1
    x9C81[x9CD5][v1] := x9C81[x9CD5][v1] AND (NOT x9CDA[v1b])
  END pE448

  pE49C PROCEDURE (a1 WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    v1 := BYTE (a1 / %0100)
    v1b := BYTE a1
    x9CD6[v1] := x9CD6[v1] OR x9CDA[v1b]
  END pE49C

  pE4D2 PROCEDURE (a1 WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    v1 := BYTE (a1 / %0100)
    v1b := BYTE a1
    x9CD6[v1] := x9CD6[v1] AND (NOT x9CDA[v1b])
  END pE4D2

  pE50C PROCEDURE (a1 WORD, a2 BYTE) RETURNS (r WORD)
  LOCAL
    v1 WORD
    v2 BYTE
  ENTRY
    v1 := a1 AND %FF00
    v2 := BYTE a1
    r := WORD x9CEA[v2 + a2]
    IF r <> 0 THEN r += v1 FI
  END pE50C

  pE560 PROCEDURE (a1 WORD) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    v1 := BYTE (a1 / %0100)
    v1b := BYTE a1
    r := x9D3A[v1b]
  END pE560

  pE592 PROCEDURE (a1 WORD) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    v1 := BYTE (a1 / %0100)
    v1b := BYTE a1
    r := x9D4A[v1b] + 4 * v1
  END pE592

  pE5D2 PROCEDURE (a1 WORD, a2 WORD) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
    v2b BYTE
  ENTRY
    r := 0
    v1 := BYTE (a1 / %0100)
    v1b := BYTE (a2 / %0100)
    IF v1 = v1b THEN
      v2 := BYTE a1
      v2b := BYTE a2
      IF x9CDA[v2] AND x9CDA[v2b] <> 0 THEN r := 1 FI
    FI
  END pE5D2

  pE632 PROCEDURE (a1 WORD) RETURNS (r WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    v1 := BYTE a1
    v1b := BYTE (a1 / %0100)
    r := x9D5A[v1]
    r += WORD v1b * %0100
  END pE632

  pE682 PROCEDURE (a1 WORD) RETURNS (r BYTE)
  LOCAL
    v1 BYTE
  ENTRY
    r := 0
    v1 := BYTE a1
    v1 -= v1 / 4 * 4
    IF v1 = 3 THEN r := 1 FI
  END pE682

END regmap
