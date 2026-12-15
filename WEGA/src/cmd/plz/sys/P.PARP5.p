! P.PARP5.p: /usr/bin/plzsys 0xbe18..0xc830 (PLZ/SYS), its data 0x8620..0x86ee. !

parp5 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p1DF6 PROCEDURE (BYTE)
  p21B8 PROCEDURE (WORD)
  p2212 PROCEDURE RETURNS (BYTE PB PB)
  p2262 PROCEDURE (PB PB)
  p22E4 PROCEDURE (BYTE POBJ POBJ) RETURNS (POBJ)
  p2E92 PROCEDURE (BYTE BYTE BYTE) RETURNS (WORD)
  p2F48 PROCEDURE (BYTE BYTE WORD) RETURNS (WORD)
  p4090 PROCEDURE (POBJ)
  p41B4 PROCEDURE (WORD WORD POBJ)
  p4352 PROCEDURE (WORD)
  p43DE PROCEDURE (POBJ)
  p449E PROCEDURE
  p44C4 PROCEDURE (WORD)
  p45D4 PROCEDURE (WORD)
  p4632 PROCEDURE
  p46B6 PROCEDURE (POBJ POBJ)
  p4ABA PROCEDURE (BYTE)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p507A PROCEDURE RETURNS (POBJ)
  p63E0 PROCEDURE (POBJ) RETURNS (BYTE)
  p64B4 PROCEDURE (POBJ) RETURNS (BYTE)
  p67D2 PROCEDURE (POBJ POBJ) RETURNS (BYTE)
  p6ED6 PROCEDURE
  p7404 PROCEDURE (BYTE)
  p7B8A PROCEDURE (BYTE)
  p7D08 PROCEDURE RETURNS (BYTE)
  p7D52 PROCEDURE RETURNS (BYTE)
  p7D9C PROCEDURE RETURNS (BYTE WORD)
  p7E58 PROCEDURE RETURNS (BYTE WORD)
  p8636 PROCEDURE (POBJ)
  p8782 PROCEDURE RETURNS (POBJ)
  p88B8 PROCEDURE
  pB4EE PROCEDURE (POBJ) RETURNS (POBJ)
  pB618 PROCEDURE (POBJ) RETURNS (POBJ WORD WORD WORD)
  pB794 PROCEDURE (POBJ) RETURNS (POBJ WORD WORD WORD)
  pB8FE PROCEDURE (POBJ BYTE) RETURNS (POBJ)
  x6554 BYTE
  x6557 BYTE
  x784E POBJ
  x7850 POBJ
  x7852 POBJ
  x7854 POBJ
  x785A POBJ
  x7860 POBJ
  x7862 POBJ
  x7866 POBJ
  x7868 POBJ
  x786A POBJ
  x7B10 BYTE
  x81F0 WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARP5.p%T1.1 11/05/81 11:32:33 - 87wega3.2c.%00'

GLOBAL

  pBE18 PROCEDURE (a1 POBJ, a2 BYTE) RETURNS (r1 WORD, r2 POBJ)
  LOCAL
    v1 POBJ
    v2 POBJ
    v3 POBJ
    v4 WORD
    v5 BYTE
    v6 WORD
    v7 BYTE
    v8 WORD
    v9 BYTE
  ENTRY
    p7404(%50)
    p4CD2
    r2 := a1
    r1 := 0
    DO
      v7 := p63E0(r2)
      IF x7B10
      CASE %0B THEN
        IF v7 <> 8 THEN
          p4ABA(%67)
          p7B8A(%0C)
          p6ED6
        ELSE
          p6ED6
          v1 := r2^.link
          r2 := v1^.typ
          v4 := r2^.size
          v2 := v1
          DO
            v2 := v2^.link
            IF v2 = NIL THEN EXIT FI
            v4 := v2^.size * v4
          OD
          DO
            IF a2
            CASE 0 1 THEN
              v5, v6 := p7D9C
              IF v5 = %FF THEN
                p4ABA(%72)
                IF x7B10 <> %0C THEN p6ED6 FI
              ELSE
                IF v1^.size < v6 THEN p4AE0(%7A) FI
                r1 += v6 * v4
              FI
            ELSE
              v3, v8, v8, v8 := pB618(x7852)
              IF v3 = NIL ORIF v3 = POBJ 1 THEN
                p4ABA(%72)
                IF x7B10 <> %0C THEN p6ED6 FI
              ELSE
                IF p63E0(v3)
                CASE 2 5 %0B THEN
                CASE 1 THEN
                  p46B6(x784E, x7852)
                CASE 4 THEN
                  p46B6(x7850, x7854)
                ELSE
                  p4AE0(%9A)
                FI
              FI
              p45D4(v4)
            FI
            v1 := v1^.link
            IF v1 = NIL THEN EXIT FI
            v4 := v4 / v1^.size
          OD
          IF x7B10 <> %0C THEN
            p4ABA(%2A)
          ELSE
            p6ED6
          FI
        FI
      CASE %0D THEN
        p6ED6
        IF v7 <> 9 THEN
          p4AE0(%68)
          p6ED6
        ELSE
          r2 := pB4EE(r2)
          IF r2 = NIL THEN
            p4ABA(%66)
            IF x7B10 = 1 THEN p6ED6 FI
          ELSE
            IF a2
            CASE 0 1 THEN
              r1 += r2^.size
            ELSE
              p44C4(r2^.size)
            FI
            r2 := r2^.typ
            p6ED6
          FI
        FI
      CASE %0F THEN
        p6ED6
        IF v7 <> 7 THEN
          p4AE0(%69)
        ELSE
          r2 := r2^.link
          IF r2 = NIL ORIF r2^.kind <> 3 THEN
            v9 := 1
          ELSE
            v9 := 0
          FI
          IF a2
          CASE 0 THEN
            IF v9 = 1 THEN p4AE0(%65) FI
          CASE 2 THEN
            IF v9 = 1 THEN p4AE0(%64) FI
            p1DF6(BYTE x785A^.size)
          ELSE
            p4AE0(%65)
          FI
        FI
      ELSE
        EXIT
      FI
    OD
  END pBE18

INTERNAL

  pC15C PROCEDURE (a1 POBJ) RETURNS (r POBJ)
  LOCAL
    v1 WORD
    v2 BYTE
  ENTRY
    p7404(%51)
    p4CD2
    p6ED6
    IF a1^.kind
    CASE 2 1 0 4 7 6 THEN
    ELSE
      p4AE0(%64)
      RETURN
    FI
    p8636(a1)
    p43DE(a1)
    v2 := p63E0(a1)
    IF v2 >= 1 ANDIF v2 <= 9 THEN
      v1, r := pBE18(a1^.typ, 2)
    ELSE
      p4AE0(%64)
    FI
    IF p63E0(r) = 7 ANDIF r^.link^.kind <> 3 THEN p4AE0(%64) FI
  END pC15C

GLOBAL

  pC220 PROCEDURE (a1 POBJ) RETURNS (r POBJ)
  LOCAL
    v1 WORD
  ENTRY
    p7404(%52)
    p4CD2
    IF a1^.typ = x7860 THEN
      r := pB8FE(a1, 1)
      IF p63E0(r) = 7 THEN
        r := r^.link
        IF x7B10 <> %0F THEN
          p4AE0(%2D)
        ELSE
          p6ED6
        FI
      ELSE
        p4AE0(%9F)
      FI
      v1, r := pBE18(r, 2)
    ELSE
      r := pC15C(a1)
    FI
  END pC220

  pC2C6 PROCEDURE (a1 POBJ) RETURNS (r1 POBJ, r2 WORD, r3 WORD, r4 WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 WORD
    v3 WORD
    v4 POBJ
    v5 POBJ
    v6 BYTE
  ENTRY
    p7404(%55)
    p4CD2
    r1 := NIL
    r2 := 0
    r3 := 0
    r4 := 0
    v1 := p7D52
    IF v1 <> %FF THEN
      r1, r2, r3, r4 := pC2C6(a1)
      r1 := p22E4(v1, r1, a1)
    ELSE
      v1b, v2 := p7E58
      IF v1b <> %FF THEN
        r1 := x7862
        p41B4(0, v2, a1)
      ELSE
        IF x7B10
        CASE %3F THEN
          p6ED6
          p41B4(0, 0, x785A)
          r1 := x786A
        CASE %0E THEN
          p6ED6
          IF x7B10
          CASE 1 THEN
            v4 := p507A
            IF v4 <> NIL THEN
              r1 := pC220(v4)
              IF r1 = NIL THEN
                p4ABA(%65)
              ELSE
                x7866^.link := r1
                r1 := x7866
              FI
            ELSE
              p4ABA(%32)
              p6ED6
            FI
          CASE 3 THEN
            p4352(x81F0)
            p88B8
            r1 := x7868
          ELSE
            p4ABA(%65)
            p6ED6
          FI
        CASE 9 THEN
          p6ED6
          r1, r2, r3, r4 := pB794(a1)
          IF x7B10 <> %0A THEN
            p4AE0(%28)
          ELSE
            p6ED6
          FI
        CASE %52 %4B %91 %79 %54 %8E THEN
          r1 := p8782
          p4090(r1)
          v5, r2, r3, r4 := pC2C6(x7862)
          p4090(v5)
          p46B6(v5, r1)
        CASE 1 THEN
          v4 := p507A
          IF v4 <> NIL THEN
            IF v4^.kind = 3 THEN
              p6ED6
              r1 := v4
              p4090(r1)
              v5, r2, r3, r4 := pC2C6(x7862)
              p4090(v5)
              p46B6(v5, r1)
            ELSE
              IF v4^.typ = x7860 THEN
                r1 := pB8FE(v4, 1)
                IF x7B10 = %0F THEN
                  p6ED6
                  IF p63E0(r1) = 7 THEN
                    v3, r1 := pBE18(r1^.link, 2)
                  ELSE
                    p4AE0(%69)
                    v3, r1 := pBE18(r1, 2)
                  FI
                ELSE
                  IF p63E0(r1) <> 4 THEN RETURN FI
                  p4632
                  RETURN
                FI
              ELSE
                r1 := pC15C(v4)
              FI
              v6 := p64B4(r1)
              IF v6 <> 0 THEN
                p1DF6(v6)
              ELSE
                IF x6557 = 0 THEN
                  p21B8(r1^.size)
                ELSE
                  p4AE0(%64)
                FI
              FI
              IF p63E0(r1) = 4 THEN p4632 FI
            FI
          ELSE
            r1 := NIL
            p4AE0(%32)
            p6ED6
          FI
        ELSE
          r1 := NIL
        FI
      FI
    FI
  END pC2C6

  pC61C PROCEDURE (a1 POBJ) RETURNS (r1 POBJ, r2 WORD, r3 WORD, r4 WORD)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
    v3 POBJ
    v4 PB
    v5 PB
    v6 PB
    v7 PB
    v8 BYTE
    v8b BYTE
    v9 WORD
  ENTRY
    p7404(%53)
    p4CD2
    r1, r2, r3, r4 := pB618(a1)
    IF r1 <> NIL ANDIF r1 <> POBJ 1 THEN
      v1 := p7D08
      IF v1 <> %FF THEN
        IF x6554 = 1 ANDIF p63E0(r1) = 7 THEN p449E FI
        v8, v4, v5 := p2212
        v3, v9, v9, v9 := pB618(r1)
        IF p67D2(r1, v3) = 0 THEN p4AE0(%A2) FI
        IF r1 = x7862 THEN r1 := v3 FI
        IF p63E0(r1)
        CASE 5 4 6 THEN
          v1b := 1
        CASE 7 THEN
          IF x6554 = 1 THEN p449E FI
          v1b := 0
        ELSE
          v1b := 0
        FI
        v2 := p64B4(r1)
        IF v2 = 0 THEN
          IF x6557 = 0 THEN
            IF v1
            CASE %10 %20 THEN
              v8b, v6, v7 := p2212
              IF v8 = 1 ANDIF v8b = 1 THEN
                p2262(v4, v5)
                p2262(v6, v7)
              ELSE
                v8 := %FE
              FI
              r4 := p2F48(v1, v8, r1^.size)
            ELSE
              p4AE0(%A4)
            FI
          ELSE
            p4AE0(%A1)
          FI
        ELSE
          r4 := p2E92(v1, v1b, v2)
        FI
        p4090(r1)
        r1 := POBJ 1
      FI
    FI
  END pC61C

END parp5
