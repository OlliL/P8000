! P.PARD7.p: /usr/bin/plzsys 0xa52e..0xa630 (PLZ/SYS), its data 0x83dc..0x8422. !

pard7 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p4ABA PROCEDURE (BYTE)
  p64B4 PROCEDURE (POBJ) RETURNS (BYTE)
  p6ED6 PROCEDURE
  p8782 PROCEDURE RETURNS (POBJ)
  p8D9E PROCEDURE (BYTE) RETURNS (POBJ)
  pA03E PROCEDURE RETURNS (BYTE POBJ WORD WORD BYTE BYTE)
  x7B10 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARD7.p%T1.1 11/05/81 11:27:48 - 87wega3.2c.%00'

GLOBAL

  pA52E PROCEDURE RETURNS (r1 BYTE, r2 POBJ, r3 WORD, r4 WORD, r5 BYTE, r6 BYTE)
  LOCAL
    v1 POBJ
  ENTRY
    r2 := p8782
    IF r2 = NIL ANDIF x7B10 <> %0F THEN r2 := p8D9E(9) FI
    IF r2 = NIL THEN
      p4ABA(%50)
      r6 := 1
      p6ED6
    ELSE
      r1, v1, r3, r4, r5, r6 := pA03E
      IF r6 <> 1 THEN
        IF r1
        CASE %92 %93 THEN
          r1 := %93
        ELSE
          r1 := %51
        FI
        IF r1 <> %93 THEN
          IF p64B4(r2)
          CASE 1 THEN
            r3 := WORD (BYTE r3)
          CASE 2 THEN
            r3 := r3
          FI
        FI
      FI
    FI
  END pA52E

END pard7
