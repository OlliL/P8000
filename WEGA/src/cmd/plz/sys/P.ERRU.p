! P.ERRU.p: /usr/bin/plzsys 0x4930..0x4c86 (PLZ/SYS), its data 0x063e..0x071e. !

erru MODULE

TYPE
  PB ^BYTE
  BA ARRAY [256 BYTE]
  PBA ^BA
  ERRS ARRAY [31 BYTE]
  LINE ARRAY [137 BYTE]
  PERRS ^ERRS
  PLINE ^LINE

EXTERNAL
  p5230 PROCEDURE (WORD PB BYTE BYTE) RETURNS (PB BYTE)
  p545A PROCEDURE (BYTE PB WORD)
  p61BA PROCEDURE (PB)
  p7404 PROCEDURE (BYTE)
  x6EC8 PLINE
  x7B19 BYTE
  x7B1A BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.ERRU.p%T1.1 11/05/81 10:36:30 - 87wega3.2c.%00'
  x066F BYTE
  x0670 BYTE

GLOBAL
  x0671 BYTE
  x0672 BYTE
  x0674 WORD
  x0676 WORD
  x0678 BYTE

INTERNAL
  x0679 ARRAY [4 ERRS]
  x06F6 PERRS := #x0679[0]
  x06F8 PERRS := #x0679[1]
  x06FA PERRS := #x0679[2]
  x06FC PERRS := #x0679[3]
  x06FE BYTE := %20
  x06FF BYTE := 9
  x0700 BYTE := %5E
  x0701 BYTE := %0D
  x0702 ARRAY [* BYTE] := '***error(S)  '
  x070F ARRAY [* BYTE] := '***warning(S)  '

GLOBAL

  p4930 PROCEDURE
  LOCAL
    v1 PERRS
    v2 PERRS
  ENTRY
    x0671 := x066F
    x0672 := x0670
    x066F := 0
    x0670 := 0
    v1 := x06F8
    x06F8 := x06F6
    x06F6 := v1
    v2 := x06FC
    x06FC := x06FA
    x06FA := v2
    x06F6^[0] := 0
  END p4930

INTERNAL

  p4994 PROCEDURE (a1 BYTE, a2 PBA, a3 PBA, a4 BYTE, a5 PERRS)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
  ENTRY
    p7404(0)
    IF (a1 < %F1 ORIF x0674 <= 0) ANDIF a5^[0] < %1E THEN
      v1b := a5^[0]
      v2 := 1
      DO
        IF v2 > v1b THEN EXIT FI
        IF a5^[v2] = a4 THEN RETURN FI
        IF a5^[v2] > a4 THEN
          v1 := a5^[v2]
          a5^[v2] := a4
          a4 := v1
          v1 := a2^[v2]
          a2^[v2] := a1
          a1 := v1
        FI
        v2 += 1
      OD
      a5^[0] += 1
      a5^[v2] := a4
      a2^[v2] := a1
      IF a1 > 9 THEN
        x0674 += 1
        a3^[0] := 1
      ELSE
        x0676 += 1
        a3^[1] := 1
      FI
    FI
  END p4994

GLOBAL

  p4ABA PROCEDURE (a1 BYTE)
  ENTRY
    p4994(a1, PBA x06FA, PBA #x066F, x7B1A, x06F6)
  END p4ABA

  p4AE0 PROCEDURE (a1 BYTE)
  ENTRY
    IF x0678 = 0 THEN
      p4994(a1, PBA x06FA, PBA #x066F, x7B19, x06F6)
    ELSE
      p4994(a1, PBA x06FC, PBA #x0671, x7B19, x06F8)
    FI
  END p4AE0

INTERNAL

  p4B28 PROCEDURE (a1 BYTE)
  ENTRY
    p4AE0(a1)
  END p4B28

GLOBAL

  p4B3E PROCEDURE (a1 BYTE)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
    v3 PB
    v4 BYTE
    v5 ARRAY [4 BYTE]
  ENTRY
    v2 := x06F8^[0]
    v1 := 1
    v1b := 0
    DO
      IF v1 > v2 THEN EXIT FI
      DO
        IF x06F8^[v1] <= v1b THEN EXIT FI
        IF x6EC8^[v1b] = 9 THEN
          p545A(a1, #x06FF, 1)
        ELSE
          p545A(a1, #x06FE, 1)
        FI
        v1b += 1
      OD
      p545A(a1, #x0700, 1)
      v1b += 1
      v1 += 1
    OD
    p545A(a1, #x0701, 1)
    IF x0671 = 1 THEN p545A(a1, #x0702[0], %0D) FI
    IF x0672 = 1 THEN p545A(a1, #x070F[0], %0F) FI
    v1 := 1
    DO
      IF v1 > v2 THEN EXIT FI
      v3, v4 := p5230(WORD x06FC^[v1], #v5[0], %0A, 4)
      p545A(a1, #v5[0], 4)
      v1 += 1
    OD
    p545A(a1, #x0701, 1)
  END p4B3E

  p4C70 PROCEDURE (a1 PB)
  ENTRY
    p61BA(a1)
  END p4C70

END erru
