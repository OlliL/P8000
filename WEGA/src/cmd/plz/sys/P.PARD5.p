! P.PARD5.p: /usr/bin/plzsys 0x94d4..0x9d6a (PLZ/SYS), its data 0x82e2..0x834a: the initial values: they are first
  read into codebuf as a list of tokens (readinit), then given to the variables by their types !

pard5 MODULE

CONSTANT
  BBYTE := 1
  BWORD := 2
  BLONG := 3
  STRTOK := 3
  BSHORT := 4
  BINT := 5
  BLINT := 6
  BPTR := 7
  BARRAY := 8
  BRECORD := 9

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  dataaddr PROCEDURE (WORD WORD BYTE WORD)
  dataspace PROCEDURE (WORD)
  databyte PROCEDURE (BYTE WORD)
  dataword PROCEDURE (WORD WORD)
  datalong PROCEDURE (WORD WORD)
  datarep PROCEDURE (WORD)
  datastring PROCEDURE
  error PROCEDURE (BYTE)
  errorp PROCEDURE (BYTE)
  basetype PROCEDURE (POBJ) RETURNS (BYTE)
  typesize PROCEDURE (POBJ) RETURNS (BYTE)
  compatible PROCEDURE (POBJ POBJ) RETURNS (BYTE)
  next PROCEDURE
  trace PROCEDURE (BYTE)
  skipdecl PROCEDURE
  fillrest PROCEDURE (POBJ WORD)
  adddata PROCEDURE (WORD)
  allocate PROCEDURE (POBJ BYTE) RETURNS (BYTE)
  rdtok PROCEDURE
  rdaddr PROCEDURE RETURNS (POBJ POBJ WORD BYTE)
  rdnum PROCEDURE RETURNS (WORD)
  markinit PROCEDURE RETURNS (PB WORD BYTE WORD)
  resetinit PROCEDURE (PB WORD BYTE WORD)
  readinit PROCEDURE RETURNS (BYTE)
  inittype PROCEDURE (POBJ) RETURNS (BYTE)
  codeptr PB
  codeend BYTE
  tpointer POBJ
  tok BYTE
  ident PB
  idcount BYTE
  itok BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARD5.p%T1.1 11/05/81 11:25:26 - 87wega3.2c.%00'

INTERNAL

  ! A number for a simple type. !
  initsimple PROCEDURE (base BYTE, v WORD, isnum BYTE) RETURNS (bad BYTE)
  LOCAL
    hi WORD
  ENTRY
    bad := 0
    IF base
    CASE BBYTE BSHORT THEN
      IF v > %FF ANDIF v < %FF80 THEN
        errorp(120)
        bad := 1
      ELSE
        databyte(BYTE v, 1)
      FI
    CASE BWORD BINT THEN
      dataword(v, 1)
    CASE BLONG THEN
      datalong(0, v)
    CASE BLINT THEN
      IF v < %8000 THEN
        hi := 0
      ELSE
        hi := %FFFF
      FI
      datalong(hi, v)
    CASE BPTR THEN
      IF isnum = 0 THEN
        IF tpointer^.val = 2 THEN
          dataword(v, 1)
        ELSE
          datalong(0, v)
        FI
      ELSE
        errorp(141)
        bad := 1
      FI
    ELSE
      errorp(141)
      bad := 1
    FI
  END initsimple

GLOBAL

  ! The value of a simple variable: a number, an address, ? or NIL. !
  initvalue PROCEDURE (t POBJ) RETURNS (bad BYTE)
  LOCAL
    a WORD
    off WORD
    kind BYTE
    op BYTE
    t2 POBJ
    a2 POBJ
  ENTRY
    trace(%66)
    bad := 0
    IF itok
    CASE %0E %92 THEN
      IF basetype(t) <> BPTR THEN
        errorp(141)
        bad := 1
      ELSE
        op := itok
        t2, a2, off, kind := rdaddr
        IF compatible(t2, t^.link) = 0 THEN
          errorp(141)
          bad := 1
        ELSE
          IF op = %92 THEN
            a := a2^.val
          ELSE
            a := WORD a2
          FI
          dataaddr(a, off, kind, 1)
        FI
      FI
    CASE %51 %93 THEN
      op := itok
      t2, a2, off, kind := rdaddr
      IF compatible(t2, t) = 0 THEN
        errorp(141)
        bad := 1
      ELSE
        IF op = %93 THEN
          a := a2^.val
        ELSE
          a := WORD a2
        FI
        IF kind <> 8 ANDIF WORD typesize(t2) = tpointer^.val THEN
          dataaddr(a, off, kind, 1)
        ELSE
          bad := initsimple(basetype(t2), a + off, 0)
        FI
      FI
    CASE %13 THEN
      dataspace(t^.val)
      rdtok
    CASE %3F THEN
      rdtok
      IF basetype(t) <> BPTR THEN
        errorp(141)
        bad := 1
      ELSE
        databyte(0, tpointer^.val)
      FI
    CASE %0C %0B THEN
      errorp(80)
      bad := 1
    CASE 2 THEN
      a := rdnum
      bad := initsimple(basetype(t), a, 1)
    ELSE
      errorp(252)
    FI
  END initvalue

INTERNAL

  ! The first element of a structure (base %10: of the list of variables). !
  firstelem PROCEDURE (base BYTE, t POBJ) RETURNS (size WORD, elem POBJ, field POBJ)
  ENTRY
    IF base = %10 THEN
      size := WORD idcount * t^.val
      elem := t
    ELSE
      size := t^.val
      field := t^.link
      elem := field^.typ
    FI
  END firstelem

  ! The next one. !
  nextelem PROCEDURE (base BYTE, pos WORD, elem POBJ, field POBJ, t POBJ) RETURNS (newpos WORD, elem2 POBJ, field2 POBJ)
  LOCAL
    n WORD
  ENTRY
    IF base = BRECORD THEN
      field2 := field^.link
      IF field2 <> NIL THEN
        elem2 := field2^.typ
        n := field2^.val - field^.val
      ELSE
        elem2 := NIL
        n := t^.val - field^.val
      FI
      databyte(0, n - elem^.val)
      newpos := pos + n
    ELSE
      newpos := elem^.val + pos
      field2 := field
      elem2 := elem
    FI
  END nextelem

GLOBAL

  ! A list [...] for a structure; ... repeats the last value. !
  initlist PROCEDURE (base BYTE, t POBJ) RETURNS (bad BYTE)
  LOCAL
    pos WORD
    size WORD
    op BYTE
    p PB
    wide WORD
    left WORD
    elem POBJ
    field POBJ
  ENTRY
    trace(%66)
    bad := 0
    IF itok <> %0B THEN
      errorp(43)
      bad := 1
    ELSE
      op := %FF
      rdtok
      pos := 0
      size, elem, field := firstelem(base, t)
      DO
        IF itok = %0C ORIF pos >= size THEN EXIT FI
        IF itok = %26 THEN
          IF base = BARRAY ANDIF field^.id = PB 1 THEN
            errorp(82)
            pos := size
          ELSE
            IF op = %FF ORIF op = %13 THEN
              fillrest(t, size - pos)
            ELSE
              IF base = BARRAY ANDIF basetype(elem) < BPTR ANDIF typesize(elem) <= 2 THEN
                datarep(size - pos)
              ELSE
                DO
                  IF pos >= size ORIF bad = 1 THEN EXIT FI
                  resetinit(p, wide, op, left)
                  bad := inittype(elem)
                  pos, elem, field := nextelem(base, pos, elem, field, t)
                OD
              FI
            FI
            pos := size
          FI
          rdtok
          EXIT
        FI
        p, wide, op, left := markinit
        bad := inittype(elem)
        pos, elem, field := nextelem(base, pos, elem, field, t)
      OD
      IF itok <> %0C THEN
        errorp(82)
        DO
          rdtok
          IF itok = %0C ORIF codeptr >= #codeend THEN EXIT FI
        OD
      FI
      rdtok
      IF base = BARRAY ANDIF field^.id = PB 1 THEN
        t^.val := pos
        field^.val := pos / elem^.val
        IF pos = 0 THEN errorp(2) FI
      ELSE
        fillrest(t, size - pos)
      FI
    FI
  END initlist

INTERNAL

  ! Strings for an ARRAY [* BYTE]. !
  initstring PROCEDURE (t POBJ)
  LOCAL
    n WORD
    b BYTE
  ENTRY
    b := basetype(t^.link^.typ)
    IF b <> BBYTE ANDIF b <> BSHORT THEN error(140) FI
    n := 0
    DO
      IF tok <> STRTOK THEN EXIT FI
      n += WORD ident^
      datastring
      next
    OD
    t^.val := n
    t^.link^.val := n
  END initstring

GLOBAL

  ! Behind :=, the values of the variables of the list. !
  initvars PROCEDURE (t POBJ, kind BYTE)
  LOCAL
    bad BYTE
    star BYTE
  ENTRY
    trace(%65)
    IF tok = STRTOK ANDIF basetype(t) = BARRAY ANDIF t^.link^.id = PB 1 THEN
      initstring(t)
      star := allocate(t, kind)
    ELSE
      bad := readinit
      star := allocate(t, kind)
      IF bad = 0 THEN
        IF idcount > 1 THEN
          bad := initlist(%10, t)
        ELSE
          bad := inittype(t)
        FI
        IF star = 1 THEN
          IF bad = 1 THEN t^.val := 0 FI
          adddata(t^.val)
        FI
      ELSE
        errorp(82)
        skipdecl
      FI
    FI
  END initvars

  ! From the list of tokens: a byte, !
  rdbyte PROCEDURE RETURNS (b BYTE)
  ENTRY
    IF codeptr <= #codeend THEN
      b := codeptr^
      codeptr := INC codeptr
    ELSE
      errorp(243)
    FI
  END rdbyte

  ! a word. !
  rdword PROCEDURE RETURNS (w WORD)
  LOCAL
    p PB
  ENTRY
    p := PB #w
    p^ := rdbyte
    p := INC p
    p^ := rdbyte
  END rdword

END pard5
