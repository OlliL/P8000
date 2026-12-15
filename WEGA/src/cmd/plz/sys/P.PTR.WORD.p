! P.PTR.WORD.p: /usr/bin/plzsys 0x6c32..0x6c80 (PLZ/SYS), its data 0x79a6..0x79dc: pointers as words !

ptr_word MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  wrword PROCEDURE (WORD) RETURNS (BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PTR.WORD.p%T1.1 11/05/81 10:40:11 - 87wega3.2c.%00'

GLOBAL

  subptr PROCEDURE (p PB, q PB) RETURNS (r WORD)
  ENTRY
    r := WORD p - WORD q
  END subptr

  wrptr PROCEDURE (p POBJ) RETURNS (r BYTE)
  ENTRY
    r := wrword(WORD p)
  END wrptr

END ptr_word
