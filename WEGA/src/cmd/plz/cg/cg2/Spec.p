! Spec.p: /usr/lib/plzcg2 0xedce..0xf2ae (PLZ/SYS), its data 0x9f82..0xa1a2. !

spec MODULE

TYPE
  PSPEC ^SPEC
  SPEC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE w6 WORD w8 WORD w10 WORD w12 WORD next WORD]

EXTERNAL
  p13F6 PROCEDURE (BYTE)
  xA1D8 ARRAY [20 WORD]
  xA200 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Spec.p%T1.1 11/05/81 12:31:40 - 87wega3.2c.%00'
  x9FB2 ARRAY [31 SPEC]

GLOBAL

  pEDCE PROCEDURE
  LOCAL
    v1 PSPEC
  ENTRY
    v1 := #x9FB2[0]
    DO
      IF v1 = #x9FB2[%1E] THEN
        v1^.next := 0
        EXIT
      FI
      v1^.next := WORD INC v1
      v1 := INC v1
    OD
  END pEDCE

  pEE1A PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 BYTE, a5 BYTE) RETURNS (r PSPEC)
  ENTRY
    r := PSPEC x9FB2[0].next
    IF r = NIL THEN p13F6(%AF) FI
    x9FB2[0].next := r^.next
    r^.b0 := a1
    r^.b1 := a2
    r^.b2 := a3
    r^.b3 := a4
    r^.b4 := a5
    r^.w6 := %FFFF
    r^.w8 := %FFFF
    r^.w10 := %FFFF
    r^.w12 := %FFFF
    IF a2 = 1 THEN r^.b3 := 1 FI
    r^.next := %FFFF
  END pEE1A

  pEEF2 PROCEDURE (a1 PSPEC)
  ENTRY
    IF a1 <> NIL ANDIF a1^.next = %FFFF THEN
      a1^.next := x9FB2[0].next
      x9FB2[0].next := WORD a1
    FI
  END pEEF2

  pEF36 PROCEDURE (a1 PSPEC) RETURNS (r BYTE)
  ENTRY
    r := a1^.b0
  END pEF36

  pEF60 PROCEDURE (a1 PSPEC) RETURNS (r BYTE)
  ENTRY
    r := a1^.b1
  END pEF60

  pEF8C PROCEDURE (a1 PSPEC) RETURNS (r BYTE)
  ENTRY
    r := a1^.b2
  END pEF8C

  pEFB8 PROCEDURE (a1 PSPEC) RETURNS (r BYTE)
  ENTRY
    r := a1^.b3
  END pEFB8

  pEFE4 PROCEDURE (a1 PSPEC) RETURNS (r BYTE)
  ENTRY
    r := a1^.b4
  END pEFE4

  pF010 PROCEDURE (a1 PSPEC, a2 WORD)
  ENTRY
    a1^.w6 := a2
  END pF010

  pF038 PROCEDURE (a1 PSPEC, a2 WORD)
  ENTRY
    a1^.w8 := a2
  END pF038

  pF060 PROCEDURE (a1 PSPEC, a2 WORD)
  ENTRY
    a1^.w10 := a2
  END pF060

  pF088 PROCEDURE (a1 PSPEC, a2 WORD)
  ENTRY
    a1^.w12 := a2
  END pF088

  pF0B0 PROCEDURE (a1 PSPEC) RETURNS (r WORD)
  ENTRY
    r := a1^.w6
  END pF0B0

  pF0DC PROCEDURE (a1 PSPEC) RETURNS (r WORD)
  ENTRY
    r := a1^.w8
  END pF0DC

  pF108 PROCEDURE (a1 PSPEC) RETURNS (r WORD)
  ENTRY
    r := a1^.w10
  END pF108

INTERNAL

  pF134 PROCEDURE (a1 PSPEC) RETURNS (r WORD)
  ENTRY
    r := a1^.w12
  END pF134

GLOBAL

  pF160 PROCEDURE
  ENTRY
    xA200 := 0
    xA1D8[0] := 0
  END pF160

  pF178 PROCEDURE RETURNS (r WORD)
  ENTRY
    r := xA1D8[xA200]
  END pF178

  pF1A8 PROCEDURE (a1 INTEGER)
  ENTRY
    xA1D8[xA200] += WORD a1
    IF INTEGER xA1D8[xA200] < 0 THEN p13F6(%B6) FI
  END pF1A8

  pF1F2 PROCEDURE (a1 WORD)
  ENTRY
    xA1D8[xA200 - 1] += a1
    IF INTEGER xA1D8[xA200 - 1] < 0 THEN p13F6(%B6) FI
  END pF1F2

  pF240 PROCEDURE
  ENTRY
    IF xA200 < %13 THEN
      xA200 += 1
      xA1D8[xA200] := xA1D8[xA200 - 1]
    ELSE
      p13F6(%B4)
    FI
  END pF240

  pF28C PROCEDURE
  ENTRY
    IF xA200 > 0 THEN
      xA200 -= 1
    ELSE
      p13F6(%B5)
    FI
  END pF28C

END spec
