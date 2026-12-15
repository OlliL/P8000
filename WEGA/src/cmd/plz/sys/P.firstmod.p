! P.firstmod.p: /usr/bin/plzsys 0x4c86..0x4cc6 (PLZ/SYS), its data 0x071e..0x6514. !

firstmod MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  x6592 POBJ
  x784C PB

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.firstmod.p%T1.1 11/05/81 10:41:32 - 87wega3.2c.%00'
  x0754 ARRAY [12000 WORD]

GLOBAL

  p4C86 PROCEDURE
  ENTRY
  END p4C86

  p4C92 PROCEDURE
  ENTRY
    x6592 := POBJ #x0754[0]
    x784C := PB #x0754[%5DC0 / 2]
  END p4C92

END firstmod
