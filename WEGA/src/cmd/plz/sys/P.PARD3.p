! P.PARD3.p: /usr/bin/plzsys 0x838e..0x8c02 (PLZ/SYS), its data 0x81ba..0x824e: the declarations of variables: data,
  parameters, locals; the types !

pard3 MODULE

CONSTANT
  OGLOBAL := 0
  IDENT := 1
  OINTERN := 1
  OEXTERN := 2
  OTYPE := 3
  STRTOK := 3
  OLOCAL := 6
  BPTR := 7
  BARRAY := 8
  OCONST := 8
  BRECORD := 9
  OLABEL := %0A
  ODIM := %0B
  OFWDTYP := %0C
  ASSIGN := %21
  KBYTE := %4B
  KWORD := %52
  KLONG := %54
  KINTEGER := %79
  KPROC := %8C
  KLINT := %8E
  KSINT := %91

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  dataspace PROCEDURE (WORD)
  databyte PROCEDURE (BYTE WORD)
  datastring PROCEDURE
  overflow PROCEDURE (WORD WORD) RETURNS (BYTE)
  dbgsym PROCEDURE (POBJ)
  error PROCEDURE (BYTE)
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  lookup PROCEDURE RETURNS (POBJ)
  basetype PROCEDURE (POBJ) RETURNS (BYTE)
  next PROCEDURE
  trace PROCEDURE (BYTE)
  skipdecl PROCEDURE
  padding PROCEDURE (WORD BYTE) RETURNS (WORD)
  takeid PROCEDURE RETURNS (POBJ)
  firstid PROCEDURE RETURNS (POBJ)
  nextid PROCEDURE (POBJ) RETURNS (POBJ)
  pointertype PROCEDURE (BYTE) RETURNS (POBJ)
  recordtype PROCEDURE (BYTE) RETURNS (POBJ)
  arraytype PROCEDURE (BYTE) RETURNS (POBJ)
  initvars PROCEDURE (POBJ BYTE)
  idlist PROCEDURE (BYTE)
  procdecl PROCEDURE
  selectors PROCEDURE (POBJ BYTE) RETURNS (WORD POBJ)
  evenalign BYTE
  tbyte POBJ
  tshort POBJ
  tword POBJ
  tint POBJ
  tlong POBJ
  tlint POBJ
  tarray POBJ
  tconst POBJ
  taddr POBJ
  tstring POBJ
  tok BYTE
  ident PB
  declclass BYTE
  idlast POBJ
  idfirst POBJ
  idcount BYTE
  localsize WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARD3.p%T1.1 11/05/81 11:23:13 - 87wega3.2c.%00'
  dimension POBJ
  nextern WORD  ! the number of the next EXTERNAL object in use !

GLOBAL
  datasize WORD

GLOBAL

  ! The bytes before a variable of the type t at pos. !
  typepad PROCEDURE (t POBJ, pos WORD) RETURNS (r WORD)
  LOCAL
    n BYTE
    max BYTE
  ENTRY
    r := 0
    IF evenalign > 1 THEN
      IF basetype(t)
      CASE BARRAY THEN
        r := typepad(t^.link^.typ, pos)
      CASE BRECORD THEN
        max := 1
        DO
          t := t^.link
          IF t <> NIL THEN
            n := BYTE typepad(t^.typ, 1) + 1
            IF n > max THEN max := n FI
            IF max <> evenalign THEN REPEAT FI
          FI
          EXIT
        OD
        r := padding(pos, max)
      ELSE
        max := BYTE t^.val
        IF evenalign > max THEN
          r := padding(pos, max)
        ELSE
          r := padding(pos, evenalign)
        FI
      FI
    FI
  END typepad

INTERNAL

  ! Whether a structure has unused bytes. !
  hasgaps PROCEDURE (t POBJ) RETURNS (r BYTE)
  LOCAL
    f POBJ
    pos WORD
  ENTRY
    r := 0
    IF basetype(t)
    CASE BRECORD THEN
      f := t^.link
      pos := 0
      DO
        IF f = NIL THEN EXIT FI
        IF f^.val > pos THEN
          r := 1
          RETURN
        FI
        r := hasgaps(f^.typ)
        IF r = 1 THEN RETURN FI
        pos += f^.typ^.val
        f := f^.link
      OD
      IF t^.val > pos THEN r := 1 FI
    CASE BARRAY THEN
      r := hasgaps(t^.link^.typ)
    FI
  END hasgaps

GLOBAL

  ! n bytes without a value (0 for a structure with gaps). !
  fillrest PROCEDURE (t POBJ, n WORD)
  ENTRY
    IF evenalign = 1 THEN
      dataspace(n)
    ELSE
      IF hasgaps(t) = 1 THEN
        databyte(0, n)
      ELSE
        dataspace(n)
      FI
    FI
  END fillrest

INTERNAL

  ! Type and kind for all names of the list. !
  settypes PROCEDURE (t POBJ, kind BYTE)
  LOCAL
    o POBJ
  ENTRY
    trace(%24)
    empty3
    o := firstid
    DO
      IF o = NIL THEN EXIT FI
      o^.typ := t
      o^.kind := kind
      o := nextid(o)
    OD
  END settypes

GLOBAL

  ! datasize += n; error 237 beyond 64 KB. !
  adddata PROCEDURE (n WORD)
  ENTRY
    IF overflow(datasize, n) = 1 THEN errorp(237) FI
    datasize += n
  END adddata

  ! An EXTERNAL object gets its number at its first use. !
  useextern PROCEDURE (o POBJ)
  ENTRY
    IF o^.kind = OEXTERN ANDIF o^.val = %FFFF THEN
      o^.val := nextern
      nextern += 1
      dbgsym(o)
    FI
  END useextern

  ! The names of the list become variables: their address; star 1: the size is not known yet (ARRAY [* ...]). !
  allocate PROCEDURE (t POBJ, kind BYTE) RETURNS (star BYTE)
  LOCAL
    o POBJ
    n WORD
  ENTRY
    trace(%1E)
    empty3
    star := 0
    DO
      o := takeid
      IF o = NIL THEN EXIT FI
      o^.typ := t
      o^.kind := kind
      IF kind
      CASE OEXTERN THEN
        REPEAT
      CASE OINTERN OGLOBAL THEN
        n := typepad(t, datasize)
        dataspace(n)
        adddata(n)
        o^.val := datasize
        IF t^.val = %FFFF THEN
          star := 1
        ELSE
          adddata(t^.val)
        FI
      CASE OLOCAL THEN
        localsize += typepad(t, localsize)
        o^.val := localsize
        localsize += t^.val
      ELSE
        errorp(245)
      FI
      dbgsym(o)
    OD
  END allocate

  ! The name of a type that is no structure, or NIL. !
  simpletype PROCEDURE RETURNS (t POBJ)
  ENTRY
    trace(%1F)
    empty3
    IF tok
    CASE KBYTE THEN
      next
      t := tbyte
    CASE KWORD THEN
      next
      t := tword
    CASE KLONG THEN
      next
      t := tlong
    CASE KINTEGER THEN
      next
      t := tint
    CASE KSINT THEN
      next
      t := tshort
    CASE KLINT THEN
      next
      t := tlint
    CASE IDENT THEN
      t := lookup
      IF t <> NIL THEN
        IF t^.kind = OTYPE THEN
          IF basetype(t) < BPTR THEN
            next
          ELSE
            t := NIL
          FI
        ELSE
          t := NIL
        FI
      FI
    ELSE
      t := NIL
    FI
  END simpletype

  ! A type; kind what is declared with it (OFIELD ..; 9 the target of a pointer or the elements of an array). !
  gettype PROCEDURE (kind BYTE) RETURNS (t POBJ)
  ENTRY
    trace(%20)
    empty3
    t := simpletype
    IF t = NIL THEN
      t := arraytype(kind)
      IF t = NIL THEN
        t := recordtype(kind)
        IF t = NIL THEN t := pointertype(kind) FI
      FI
    FI
  END gettype

  ! The current string as data. !
  putstring PROCEDURE
  ENTRY
    IF overflow(datasize, WORD ident^) = 1 THEN error(237) FI
    datasize += WORD ident^
    datastring
    next
  END putstring

  ! Behind a # (size 0): a variable with constant selectors, or a string: its type, its number or address, the offset;
    behind SIZEOF (size 1). !
  addrconst PROCEDURE (size BYTE) RETURNS (t POBJ, val WORD, off WORD, kind BYTE)
  LOCAL
    o POBJ
    mode BYTE
  ENTRY
    trace(%2A)
    empty3
    off := 0
    t := taddr
    taddr^.link := NIL
    IF tok
    CASE IDENT THEN
      o := lookup
      next
      IF o <> NIL THEN
        kind := o^.kind
        IF kind
        CASE OLABEL 9 ODIM OFWDTYP THEN
          errorp(101)
        CASE OTYPE OCONST THEN
          IF size = 1 THEN
            IF kind = OTYPE THEN
              taddr^.link := o
            ELSE
              taddr^.link := tconst
            FI
          ELSE
            errorp(101)
          FI
        ELSE
          IF size = 1 THEN
            mode := 0
          ELSE
            mode := 1
            useextern(o)
            val := o^.val
          FI
          off, taddr^.link := selectors(o^.typ, mode)
        FI
      ELSE
        errorp(50)
      FI
    CASE STRTOK THEN
      IF size = 1 THEN errorp(101) FI
      t := tstring
      val := datasize
      kind := OINTERN
      putstring
    ELSE
      IF size = 1 THEN taddr^.link := simpletype FI
      IF taddr^.link = NIL THEN
        error(101)
        next
      FI
    FI
  END addrconst

  ! The declarations of a GLOBAL, INTERNAL or EXTERNAL class. !
  vardecls PROCEDURE
  LOCAL
    t POBJ
    star BYTE
    n BYTE
  ENTRY
    trace(%23)
    empty3
    DO
      IF tok <> IDENT THEN EXIT FI
      idlist(0)
      IF tok = KPROC THEN
        procdecl
      ELSE
        t := gettype(declclass)
        IF t <> NIL THEN
          IF declclass <> OEXTERN THEN
            IF tok = ASSIGN THEN
              next
              settypes(t, declclass)
              initvars(t, declclass)
            ELSE
              n := idcount
              star := allocate(t, declclass)
              fillrest(t, t^.val * WORD n)
              IF t^.typ = tarray THEN
                dimension := t^.link
                IF dimension^.id = PB 1 THEN error(64) FI
              FI
            FI
          ELSE
            star := allocate(t, declclass)
            IF tok = ASSIGN THEN
              error(82)
              skipdecl
            FI
          FI
        ELSE
          error(60)
        FI
      FI
    OD
  END vardecls

  ! An object to the list of the names being declared. !
  addid PROCEDURE (o POBJ)
  ENTRY
    empty3
    IF idlast = NIL THEN
      idlast := o
      idfirst := idlast
    ELSE
      idlast^.link := o
      idlast := o
    FI
    idlast^.link := NIL
    idcount += 1
  END addid

END pard3
