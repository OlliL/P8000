! CloseFiles.p: /usr/bin/plzcg 0x0340..0x038c (PLZ/SYS), its data 0x01b4..0x0262. !

closefiles MODULE

TYPE
  PB ^BYTE

EXTERNAL
  p0684 PROCEDURE (BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]CloseFiles.p%T1.1 11/05/81 11:39:52 - 87wega3.2c.%00'
  y01E9 ARRAY [* BYTE] := '(ErrorMessageFile) '

GLOBAL
  x01FC ARRAY [9 PB] := [NIL NIL NIL NIL NIL NIL NIL #y01E9[0] NIL]
  x020E PB
  x0210 PB
  x0212 ARRAY [80 BYTE]

GLOBAL

  p0340 PROCEDURE
  ENTRY
    p0684(4)
    p0684(5)
    p0684(7)
    p0684(8)
    p0684(6)
    x01FC[4] := NIL
    x01FC[5] := NIL
    x01FC[8] := NIL
    x01FC[6] := NIL
  END p0340

END closefiles
