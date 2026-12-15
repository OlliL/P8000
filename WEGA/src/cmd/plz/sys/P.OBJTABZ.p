! P.OBJTABZ.p: /usr/bin/plzsys 0x65ea..0x6a40 (PLZ/SYS), its data 0x786c..0x7926: the types of the language, the test
  of types, the use of the table !

objtabz MODULE

CONSTANT
  U8000S := 1
  OTYPE := 3
  BPTR := 7

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  settab PROCEDURE
  empty3 PROCEDURE
  newobj PROCEDURE (PB BYTE) RETURNS (POBJ)
  put PROCEDURE (BYTE PB WORD)
  basetype PROCEDURE (POBJ) RETURNS (BYTE)
  typesize PROCEDURE (POBJ) RETURNS (BYTE)
  subptr PROCEDURE (PB PB) RETURNS (WORD)
  trace PROCEDURE (BYTE)
  machine BYTE
  objfirst POBJ
  objlast POBJ
  objmod POBJ
  objproc POBJ
  strlow PB
  tbyte POBJ
  tshort POBJ
  tword POBJ
  tint POBJ
  tlong POBJ
  tlint POBJ
  tpointer POBJ
  tarray POBJ
  trecord POBJ
  tproc POBJ
  tconst POBJ
  tlabel POBJ
  taddr POBJ
  tstring POBJ
  tnil POBJ
  textend BYTE
  textmax WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.OBJTABZ.p%T1.1 11/05/81 10:39:07 - 87wega3.2c.%00'
  strinit POBJ
  typename ARRAY [46 BYTE] := [2 %2A %42 2 %2A %57 2 %2A %58 2 %2A %53 2 %2A %49 2 %2A %45 2 %2A %5E 2 %2A %41 2 %2A
      %52 2 %2A %50 2 %2A %43 2 %2A %4C 2 %2A %20 2 %2A %54 2 %2A %4E 0]  ! the names of the types of the language !
  sizes ARRAY [16 WORD] := [1 2 4 1 2 4 2 0 0 0 2 0 2 2 2 0]  ! their sizes; addresses have 4 bytes for U8000S !

GLOBAL
  strsave PB
  objsave POBJ

INTERNAL
  minfree WORD := %FFFF  ! the least space left !

GLOBAL

  ! The types of the language. !
  inittypes PROCEDURE
  LOCAL
    o POBJ
    i BYTE
    j BYTE
    b BYTE
  ENTRY
    empty3
    settab
    objlast := DEC objfirst
    IF machine = U8000S THEN
      sizes[7 - 1] := 4
      sizes[%0D - 1] := 4
      sizes[%0E - 1] := 4
      sizes[%0F - 1] := 4
    FI
    i := 0
    j := 0
    DO
      b := i + 1
      IF typename[j] = 0 THEN EXIT FI
      o := newobj(#typename[j], 1)
      o^.kind := OTYPE
      o^.val := sizes[i]
      o^.link := POBJ (WORD b)
      IF b
      CASE 1 THEN
        tbyte := o
      CASE 4 THEN
        tshort := o
      CASE 2 THEN
        tword := o
      CASE 5 THEN
        tint := o
      CASE 3 THEN
        tlong := o
      CASE 6 THEN
        tlint := o
      CASE 7 THEN
        tpointer := o
      CASE 8 THEN
        tarray := o
      CASE 9 THEN
        trecord := o
      CASE %0A THEN
        tproc := o
      CASE %0B THEN
        tconst := o
      CASE %0C THEN
        tlabel := o
      CASE %0D THEN
        taddr := o
        o^.typ := tpointer
        o^.link := NIL
      CASE %0E THEN
        tstring := o
        o^.typ := tpointer
        o^.link := tbyte
      CASE %0F THEN
        tnil := o
        o^.typ := tpointer
        o^.link := NIL
      FI
      i += 1
      j += 3
    OD
    objmod := INC objlast
    strinit := POBJ strlow
    objproc := objmod
  END inittypes

  ! Whether two types fit: the same, a constant and a number, pointers by the names of their targets. !
  compatible PROCEDURE (a POBJ, b POBJ) RETURNS (r BYTE)
  LOCAL
    t POBJ
  ENTRY
    trace(%46)
    empty3
    IF a = b THEN
      r := 1
    ELSE
      r := 0
      IF b = tconst ORIF b = taddr ORIF b = tstring ORIF b = tnil THEN
        t := b
        b := a
        a := t
      FI
      IF a = tconst THEN
        IF basetype(b) < BPTR THEN r := 1 FI
      ELSE
        IF basetype(a) = BPTR ANDIF basetype(b) = BPTR THEN
          IF a = tnil THEN
            r := 1
          ELSE
            IF a = tstring THEN
              IF typesize(b^.link) = 1 THEN r := 1 FI
            ELSE
              IF a = taddr ORIF a^.id = b^.id THEN r := compatible(a^.link, b^.link) FI
            FI
          FI
        FI
      FI
    FI
  END compatible

  ! The least space left in objtab. !
  chkfree PROCEDURE
  LOCAL
    n WORD
  ENTRY
    n := subptr(strlow, PB INC objlast)
    IF n < minfree THEN minfree := n FI
  END chkfree

  ! How full the table was, in percent. !
  pctfull PROCEDURE RETURNS (r BYTE)
  LOCAL
    n WORD
    pc WORD
  ENTRY
    n := subptr(PB strinit, PB objmod)
    pc := (n + %32) / %64
    r := BYTE (%64 - (pc / 2 + minfree) / pc)
    IF SHORT_INTEGER r < 0 THEN r := 0 FI
  END pctfull

  putchr PROCEDURE (lu BYTE, c BYTE)
  ENTRY
    put(lu, #c, 1)
  END putchr

  putstr PROCEDURE (lu BYTE, p PB, n WORD)
  ENTRY
    put(lu, p, n)
  END putstr

  ! The text up to a /. !
  puttext PROCEDURE (lu BYTE, p PB)
  LOCAL
    n WORD
    q PB
  ENTRY
    n := 0
    q := p
    DO
      IF q^ = textend ORIF n = textmax THEN EXIT FI
      n += 1
      q := INC q
    OD
    put(lu, p, n)
  END puttext

END objtabz
