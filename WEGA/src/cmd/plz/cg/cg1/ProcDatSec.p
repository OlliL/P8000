! ProcDatSec.p: /usr/bin/plzcg 0x2d04..0x323c (PLZ/SYS), its data 0x618c..0x6206. !

procdatsec MODULE

TYPE
  PB ^BYTE
  PLNK ^LNK
  LNK RECORD [pos WORD next PLNK]
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PLTAB ^LTAB
  LTAB RECORD [pos WORD next PLTAB n BYTE tab PTAB]
  PPTAB ^PTAB

EXTERNAL
  p05DE PROCEDURE (BYTE PB)
  p0612 PROCEDURE (BYTE PB)
  p064E PROCEDURE (BYTE PB)
  p09AE PROCEDURE RETURNS (WORD)
  p0B92 PROCEDURE (WORD)
  p0C00 PROCEDURE RETURNS (BYTE)
  p0C22 PROCEDURE RETURNS (WORD)
  p0C44 PROCEDURE (BYTE)
  p0CDA PROCEDURE RETURNS (WORD)
  p11CE PROCEDURE (WORD BYTE) RETURNS (PPTAB)
  p13F6 PROCEDURE (BYTE)
  p1B54 PROCEDURE
  p2A42 PROCEDURE (PB PB) RETURNS (PB PB)
  p2AC0 PROCEDURE
  p2B32 PROCEDURE (PB) RETURNS (BYTE)
  p2B98 PROCEDURE (PB PB)
  p2C62 PROCEDURE
  x01FC ARRAY [11 PB]
  x0210 PB
  x0212 ARRAY [80 BYTE]
  x03B3 BYTE
  x03CC BYTE
  x03CD BYTE
  x03CE BYTE
  x03CF BYTE
  x03D0 BYTE
  x03D2 BYTE
  x03D8 PLTAB
  x03DA PLNK
  x6126 PB
  x612A PB
  x612C ARRAY [3 BYTE]
  x612F ARRAY [6 BYTE]
  x6135 BYTE
  x6136 ARRAY [3 BYTE]
  x6139 ARRAY [3 BYTE]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ProcDatSec.p%T1.1 11/05/81 11:57:24 - 87wega3.2c.%00'
  x61C2 PLNK
  x61C4 PLTAB

GLOBAL

  openall PROCEDURE (a1 PB)
  LOCAL
    v1 PB
  ENTRY
    x03CC := 0
    x03CD := 0
    x03CE := 0
    x03CF := 0
    x03D0 := 0
    x6126 := a1
    x612A := #x0212[0]
    p2AC0
    p2C62
    IF x01FC[4] = NIL THEN p13F6(1) FI
    IF p2B32(x01FC[4]) = 0 THEN p2B98(x01FC[4], #x612C[0]) FI
    p05DE(4, x01FC[4])
    p0612(6, NIL)
    IF x01FC[5] = NIL THEN
      x01FC[5] := x612A
      v1, x612A := p2A42(#x612F[0], x612A)
    ELSE
      p2B98(x01FC[5], #x6135)
    FI
    p0612(5, x01FC[5])
    IF x03CC = 1 ORIF x03CD = 1 THEN
      IF x01FC[8] = NIL THEN
        x01FC[8] := x612A
        v1, x612A := p2A42(x01FC[4], x612A)
        p2B98(x01FC[8], #x6136[0])
      FI
      p064E(8, x01FC[8])
    FI
    IF x03D0 = 1 THEN
      IF x01FC[%0A] = NIL THEN
        x01FC[%0A] := x612A
        v1, x612A := p2A42(x01FC[4], x612A)
        p2B98(x01FC[%0A], #x6139[0])
      FI
      p064E(%0A, x01FC[%0A])
    FI
  END openall

INTERNAL

  p2E62 PROCEDURE
  LOCAL
    v1 PLNK
  ENTRY
    v1 := PLNK p11CE(4, x03B3)
    v1^.pos := p0CDA - 4
    v1^.next := NIL
    IF x03DA = NIL THEN
      x03DA := v1
    ELSE
      x61C2^.next := v1
    FI
    x61C2 := v1
  END p2E62

  p2EC8 PROCEDURE (a1 BYTE)
  LOCAL
    v1 PLTAB
    v2 BYTE
  ENTRY
    v1 := PLTAB p11CE(WORD a1 * 4 + 6, x03B3)
    v1^.pos := p0CDA
    v1^.next := NIL
    v1^.n := a1
    v2 := 0
    DO
      IF v2 = a1 THEN EXIT FI
      v1^.tab[v2].val := p09AE
      v1^.tab[v2].adr := p09AE
      p0B92(0)
      p0B92(0)
      v2 += 1
    OD
    IF x03D8 = NIL THEN
      x03D8 := v1
    ELSE
      x61C4^.next := v1
    FI
    x61C4 := v1
  END p2EC8

GLOBAL

  procdata PROCEDURE
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 WORD
    v3 BYTE
    v4 WORD
    u1 WORD
    v6 WORD
  ENTRY
    x03DA := NIL
    x03D8 := NIL
    DO
      p1B54
      IF p0C00
      CASE %0F THEN
        v1 := p0C00
        EXIT
      CASE %41 THEN
        v1b := p0C00
        IF p0C00
        CASE %20 THEN
        CASE %21 THEN
          v1b += v1b
        CASE %22 THEN
          v1b := v1b * 4
        ELSE
          p13F6(%78)
        FI
        DO
          IF v1b = 0 THEN EXIT FI
          v1 := p0C00
          v1b -= 1
        OD
      CASE %20 %40 THEN
        v1 := p0C00
      CASE %21 %10 %45 %23 THEN
        v2 := p0C22
      CASE %22 THEN
        v2 := p0C22
        v2 := p0C22
      CASE %43 %44 THEN
      CASE %25 THEN
        v1 := p0C00
        v2 := p0C22
      CASE 7 THEN
        v3 := p0C00
        p0C44(v3)
      CASE %0B THEN
        v3 := p0C00
        v2 := p0C22
        v2 := p0C22
        v1 := p0C00
        IF v1 = %52 ORIF v1 = %62 THEN
          p2EC8((v3 - 5) / 4)
        ELSE
          p0C44(v3 - 5)
        FI
      CASE %0A THEN
        v3 := p0C00
        v2 := p0C22
        v2 := p0C22
        v1 := p0C00
        IF v1 = 0 THEN
          v6 := p09AE
          IF v6 = %2F THEN v6 := %2E FI
          p0B92(v6)
          p0C44(v3 - 7)
        ELSE
          IF v1 = 1 THEN
            v6 := p09AE
            IF x03D2 = 1 THEN
              IF v6 AND %8000 <> 0 THEN v6 := v6 AND %BFFF FI
            ELSE
              IF v6 = %2C THEN v6 := %2B FI
              IF v6 > %37 THEN v6 := 0 FI
            FI
            p0B92(v6)
            p0C44(v3 - 7)
          ELSE
            p0C44(v3 - 5)
          FI
        FI
      CASE 5 THEN
        v3 := p0C00
        v4 := p0C22
        IF v4 = 1 THEN p2E62 FI
        v2 := p0C22
        v1 := p0C00
        v6 := p09AE
        IF x03D2 = 1 THEN
          IF v6 AND %8000 <> 0 THEN v6 := v6 AND %BFFF FI
        ELSE
          IF v6 = %2C THEN v6 := %2B FI
          IF v6 > %37 THEN v6 := 0 FI
        FI
        p0B92(v6)
        p0C44(v3 - 7)
      ELSE
        p13F6(%79)
      FI
    OD
  END procdata

END procdatsec
