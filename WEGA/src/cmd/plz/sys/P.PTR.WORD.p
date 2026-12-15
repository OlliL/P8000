! P.PTR.WORD.p: /usr/bin/plzsys 0x6c32..0x6c80 (PLZ/SYS), its data 0x79a6..0x79dc. !

ptr_word MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p9F9A PROCEDURE (POBJ) RETURNS (BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PTR.WORD.p%T1.1 11/05/81 10:40:11 - 87wega3.2c.%00'

GLOBAL

  p6C32 PROCEDURE (a1 PB, a2 PB) RETURNS (r WORD)
  ENTRY
    r := WORD a1 - WORD a2
  END p6C32

  p6C60 PROCEDURE (a1 POBJ) RETURNS (r BYTE)
  ENTRY
    r := p9F9A(a1)
  END p6C60

END ptr_word
