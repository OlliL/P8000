! P.OBJTAB.p: /usr/bin/plzsys 0x6372..0x65ea (PLZ/SYS), its data 0x7818..0x786c: the objects: types, variables,
  constants, procedures, fields, labels. A type is an object too: link leads to the type it is made of, typ of the
  last one to its kind (a basic type has its code BBYTE .. in link) !

objtab MODULE

CONSTANT
  NOBASE := %FF

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  empty3 PROCEDURE
  copy PROCEDURE (PB PB WORD)
  chktable PROCEDURE
  addptr PROCEDURE (PB WORD) RETURNS (PB)
  trace PROCEDURE (BYTE)
  objlast POBJ
  objmod POBJ
  objproc POBJ
  strsave PB
  objsave POBJ

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.OBJTAB.p%T1.1 11/05/81 10:38:46 - 87wega3.2c.%00'

GLOBAL
  strlow PB  ! the last name, the names grow down !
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
  tconst POBJ  ! a constant, fits every number !
  tlabel POBJ
  taddr POBJ  ! the address of a variable (#v); link its type !
  tstring POBJ  ! the address of a string !
  tnil POBJ

GLOBAL

  ! The name into the table. !
  addname PROCEDURE (id PB) RETURNS (p PB)
  LOCAL
    n WORD
  ENTRY
    empty3
    IF id = NIL THEN
      p := NIL
    ELSE
      n := WORD id^ + 1
      strlow := addptr(strlow, (-n))
      chktable
      copy(id, strlow, n)
      p := strlow
    FI
  END addname

  ! The code of the kind of a type. !
  basetype PROCEDURE (t POBJ) RETURNS (b BYTE)
  ENTRY
    trace(2)
    empty3
    IF t = NIL ORIF t = POBJ 1 THEN
      b := NOBASE
    ELSE
      DO
        IF t^.typ = NIL THEN EXIT FI
        t := t^.typ
      OD
      b := BYTE t^.link
    FI
  END basetype

  ! The last object of a chain of types but the kind. !
  roottype PROCEDURE (t POBJ) RETURNS (o POBJ)
  ENTRY
    trace(3)
    empty3
    o := t
    IF o <> NIL ANDIF o^.typ <> NIL THEN
      DO
        t := o^.typ
        IF t^.typ = NIL THEN EXIT FI
        o := t
      OD
    FI
  END roottype

  ! The size of a type; 0 for structures. !
  typesize PROCEDURE (t POBJ) RETURNS (r BYTE)
  ENTRY
    t := roottype(t)
    IF t = NIL THEN
      r := %FF
    ELSE
      IF t^.typ = NIL THEN
        r := BYTE t^.val
      ELSE
        r := BYTE t^.typ^.val
      FI
    FI
  END typesize

  ! The names declared from here on belong to the procedure. !
  beginproc1 PROCEDURE
  ENTRY
    empty3
    objproc := INC objlast
    strsave := strlow
  END beginproc1

  ! Behind the heading: what follows is dropped at the end (dropnames, endscope). !
  beginlocal PROCEDURE
  ENTRY
    empty3
    objsave := objlast
  END beginlocal

  ! Drops the objects and names of the procedure. !
  endscope PROCEDURE
  ENTRY
    empty3
    objlast := objsave
    objproc := objmod
    strlow := strsave
  END endscope

  ! The parameters of a procedure lose their names. !
  noparms PROCEDURE (o POBJ)
  LOCAL
    p POBJ
  ENTRY
    empty3
    p := o^.link
    DO
      IF p = NIL THEN EXIT FI
      p^.id := NIL
      p := p^.link
    OD
  END noparms

END objtab
