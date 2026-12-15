! P.firstmod.p: /usr/bin/plzsys 0x4c86..0x4cc6 (PLZ/SYS), its data 0x071e..0x6514: the object table and, from its
  other end, the characters of the names !

firstmod MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  objfirst POBJ
  strlow PB

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.firstmod.p%T1.1 11/05/81 10:41:32 - 87wega3.2c.%00'
  objtab ARRAY [12000 WORD]  ! objects from the start up, names from the end down !

GLOBAL

  ! Empty; called before a file is opened and at a line end. !
  empty1 PROCEDURE
  ENTRY
  END empty1

  ! The bounds of the table. !
  settab PROCEDURE
  ENTRY
    objfirst := POBJ #objtab[0]
    strlow := PB #objtab[%5DC0 / 2]
  END settab

END firstmod
