! P.PARD3.p: /usr/bin/plzsys 0x838e..0x8c02 (PLZ/SYS), its data 0x81ba..0x824e. !

pard3 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p05D4 PROCEDURE (WORD)
  p062E PROCEDURE (BYTE WORD)
  p07CE PROCEDURE
  p0922 PROCEDURE (WORD WORD) RETURNS (BYTE)
  p1106 PROCEDURE (POBJ)
  p4ABA PROCEDURE (BYTE)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p507A PROCEDURE RETURNS (POBJ)
  p63E0 PROCEDURE (POBJ) RETURNS (BYTE)
  p6ED6 PROCEDURE
  p7404 PROCEDURE (BYTE)
  p7B4E PROCEDURE
  p8326 PROCEDURE (WORD BYTE) RETURNS (WORD)
  p8C02 PROCEDURE RETURNS (POBJ)
  p8C48 PROCEDURE RETURNS (POBJ)
  p8C72 PROCEDURE (POBJ) RETURNS (POBJ)
  p8D9E PROCEDURE (BYTE) RETURNS (POBJ)
  p90E0 PROCEDURE (BYTE) RETURNS (POBJ)
  p9218 PROCEDURE (BYTE) RETURNS (POBJ)
  p9C0A PROCEDURE (POBJ BYTE)
  pA6E6 PROCEDURE (BYTE)
  pA986 PROCEDURE
  pBE18 PROCEDURE (POBJ BYTE) RETURNS (WORD POBJ)
  x6555 BYTE
  x784E POBJ
  x7850 POBJ
  x7852 POBJ
  x7854 POBJ
  x7856 POBJ
  x7858 POBJ
  x785C POBJ
  x7862 POBJ
  x7866 POBJ
  x7868 POBJ
  x7B10 BYTE
  x7B14 PB
  x8166 BYTE
  x8282 POBJ
  x8284 POBJ
  x8286 BYTE
  x8454 WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARD3.p%T1.1 11/05/81 11:23:13 - 87wega3.2c.%00'
  x81EC POBJ
  x81EE WORD

GLOBAL
  x81F0 WORD

GLOBAL

  p838E PROCEDURE (a1 POBJ, a2 WORD) RETURNS (r WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
  ENTRY
    r := 0
    IF x6555 > 1 THEN
      IF p63E0(a1)
      CASE 8 THEN
        r := p838E(a1^.link^.typ, a2)
      CASE 9 THEN
        v1b := 1
        DO
          a1 := a1^.link
          IF a1 <> NIL THEN
            v1 := BYTE p838E(a1^.typ, 1) + 1
            IF v1 > v1b THEN v1b := v1 FI
            IF v1b <> x6555 THEN REPEAT FI
          FI
          EXIT
        OD
        r := p8326(a2, v1b)
      ELSE
        v1b := BYTE a1^.size
        IF x6555 > v1b THEN
          r := p8326(a2, v1b)
        ELSE
          r := p8326(a2, x6555)
        FI
      FI
    FI
  END p838E

INTERNAL

  p8480 PROCEDURE (a1 POBJ) RETURNS (r BYTE)
  LOCAL
    v1 POBJ
    v2 WORD
  ENTRY
    r := 0
    IF p63E0(a1)
    CASE 9 THEN
      v1 := a1^.link
      v2 := 0
      DO
        IF v1 = NIL THEN EXIT FI
        IF v1^.size > v2 THEN
          r := 1
          RETURN
        FI
        r := p8480(v1^.typ)
        IF r = 1 THEN RETURN FI
        v2 += v1^.typ^.size
        v1 := v1^.link
      OD
      IF a1^.size > v2 THEN r := 1 FI
    CASE 8 THEN
      r := p8480(a1^.link^.typ)
    FI
  END p8480

GLOBAL

  p8556 PROCEDURE (a1 POBJ, a2 WORD)
  ENTRY
    IF x6555 = 1 THEN
      p05D4(a2)
    ELSE
      IF p8480(a1) = 1 THEN
        p062E(0, a2)
      ELSE
        p05D4(a2)
      FI
    FI
  END p8556

INTERNAL

  p859A PROCEDURE (a1 POBJ, a2 BYTE)
  LOCAL
    v1 POBJ
  ENTRY
    p7404(%24)
    p4CD2
    v1 := p8C48
    DO
      IF v1 = NIL THEN EXIT FI
      v1^.typ := a1
      v1^.kind := a2
      v1 := p8C72(v1)
    OD
  END p859A

GLOBAL

  p85F6 PROCEDURE (a1 WORD)
  ENTRY
    IF p0922(x81F0, a1) = 1 THEN p4AE0(%ED) FI
    x81F0 += a1
  END p85F6

  p8636 PROCEDURE (a1 POBJ)
  ENTRY
    IF a1^.kind = 2 ANDIF a1^.size = %FFFF THEN
      a1^.size := x81EE
      x81EE += 1
      p1106(a1)
    FI
  END p8636

  p8680 PROCEDURE (a1 POBJ, a2 BYTE) RETURNS (r BYTE)
  LOCAL
    v1 POBJ
    v2 WORD
  ENTRY
    p7404(%1E)
    p4CD2
    r := 0
    DO
      v1 := p8C02
      IF v1 = NIL THEN EXIT FI
      v1^.typ := a1
      v1^.kind := a2
      IF a2
      CASE 2 THEN
        REPEAT
      CASE 1 0 THEN
        v2 := p838E(a1, x81F0)
        p05D4(v2)
        p85F6(v2)
        v1^.size := x81F0
        IF a1^.size = %FFFF THEN
          r := 1
        ELSE
          p85F6(a1^.size)
        FI
      CASE 6 THEN
        x8454 += p838E(a1, x8454)
        v1^.size := x8454
        x8454 += a1^.size
      ELSE
        p4AE0(%F5)
      FI
      p1106(v1)
    OD
  END p8680

  p8782 PROCEDURE RETURNS (r POBJ)
  ENTRY
    p7404(%1F)
    p4CD2
    IF x7B10
    CASE %4B THEN
      p6ED6
      r := x784E
    CASE %52 THEN
      p6ED6
      r := x7852
    CASE %54 THEN
      p6ED6
      r := x7856
    CASE %79 THEN
      p6ED6
      r := x7854
    CASE %91 THEN
      p6ED6
      r := x7850
    CASE %8E THEN
      p6ED6
      r := x7858
    CASE 1 THEN
      r := p507A
      IF r <> NIL THEN
        IF r^.kind = 3 THEN
          IF p63E0(r) < 7 THEN
            p6ED6
          ELSE
            r := NIL
          FI
        ELSE
          r := NIL
        FI
      FI
    ELSE
      r := NIL
    FI
  END p8782

  p885A PROCEDURE (a1 BYTE) RETURNS (r POBJ)
  ENTRY
    p7404(%20)
    p4CD2
    r := p8782
    IF r = NIL THEN
      r := p9218(a1)
      IF r = NIL THEN
        r := p90E0(a1)
        IF r = NIL THEN r := p8D9E(a1) FI
      FI
    FI
  END p885A

  p88B8 PROCEDURE
  ENTRY
    IF p0922(x81F0, WORD x7B14^) = 1 THEN p4ABA(%ED) FI
    x81F0 += WORD x7B14^
    p07CE
    p6ED6
  END p88B8

  p8908 PROCEDURE (a1 BYTE) RETURNS (r1 POBJ, r2 WORD, r3 WORD, r4 BYTE)
  LOCAL
    v1 POBJ
    v2 BYTE
  ENTRY
    p7404(%2A)
    p4CD2
    r3 := 0
    r1 := x7866
    x7866^.link := NIL
    IF x7B10
    CASE 1 THEN
      v1 := p507A
      p6ED6
      IF v1 <> NIL THEN
        r4 := v1^.kind
        IF r4
        CASE %0A 9 %0B %0C THEN
          p4AE0(%65)
        CASE 3 8 THEN
          IF a1 = 1 THEN
            IF r4 = 3 THEN
              x7866^.link := v1
            ELSE
              x7866^.link := x7862
            FI
          ELSE
            p4AE0(%65)
          FI
        ELSE
          IF a1 = 1 THEN
            v2 := 0
          ELSE
            v2 := 1
            p8636(v1)
            r2 := v1^.size
          FI
          r3, x7866^.link := pBE18(v1^.typ, v2)
        FI
      ELSE
        p4AE0(%32)
      FI
    CASE 3 THEN
      IF a1 = 1 THEN p4AE0(%65) FI
      r1 := x7868
      r2 := x81F0
      r4 := 1
      p88B8
    ELSE
      IF a1 = 1 THEN x7866^.link := p8782 FI
      IF x7866^.link = NIL THEN
        p4ABA(%65)
        p6ED6
      FI
    FI
  END p8908

  p8A94 PROCEDURE
  LOCAL
    v1 POBJ
    v2 BYTE
    v2b BYTE
  ENTRY
    p7404(%23)
    p4CD2
    DO
      IF x7B10 <> 1 THEN EXIT FI
      pA6E6(0)
      IF x7B10 = %8C THEN
        pA986
      ELSE
        v1 := p885A(x8166)
        IF v1 <> NIL THEN
          IF x8166 <> 2 THEN
            IF x7B10 = %21 THEN
              p6ED6
              p859A(v1, x8166)
              p9C0A(v1, x8166)
            ELSE
              v2b := x8286
              v2 := p8680(v1, x8166)
              p8556(v1, v1^.size * WORD v2b)
              IF v1^.typ = x785C THEN
                x81EC := v1^.link
                IF x81EC^.id = PB 1 THEN p4ABA(%40) FI
              FI
            FI
          ELSE
            v2 := p8680(v1, x8166)
            IF x7B10 = %21 THEN
              p4ABA(%52)
              p7B4E
            FI
          FI
        ELSE
          p4ABA(%3C)
        FI
      FI
    OD
  END p8A94

  p8BAC PROCEDURE (a1 POBJ)
  ENTRY
    p4CD2
    IF x8282 = NIL THEN
      x8282 := a1
      x8284 := x8282
    ELSE
      x8282^.link := a1
      x8282 := a1
    FI
    x8282^.link := NIL
    x8286 += 1
  END p8BAC

END pard3
