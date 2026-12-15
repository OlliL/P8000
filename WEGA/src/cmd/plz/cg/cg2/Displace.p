! Displace.p: /usr/lib/plzcg2 0x620e..0x6ba4 (PLZ/SYS), its data 0x69f6..0x6a6a: address + index: ZDISP !

displace MODULE

CONSTANT
  IADD := 0
  SNONE := 0
  TNONE := 0
  MIMM := 1
  MREG := 2
  WSRC := 2
  MIR := 3
  MDA := 4
  TFRAME := 4
  MX := 5
  WADR := 5
  MBA := 6
  MBX := 7
  RLOHALF := %40

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  gen2 PROCEDURE (BYTE BYTE PDESC PDESC)
  usedesc PROCEDURE (PDESC)
  coerce PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  dmode PROCEDURE (PDESC) RETURNS (BYTE)
  dtag PROCEDURE (PDESC) RETURNS (BYTE)
  doff PROCEDURE (PDESC) RETURNS (WORD)
  dbase PROCEDURE (PDESC) RETURNS (WORD)
  dreg PROCEDURE (PDESC) RETURNS (WORD)
  dindex PROCEDURE (PDESC) RETURNS (WORD)
  dval PROCEDURE (PDESC) RETURNS (WORD)
  setmode PROCEDURE (PDESC BYTE)
  settag PROCEDURE (PDESC BYTE WORD)
  setreg PROCEDURE (PDESC WORD)
  setindex PROCEDURE (PDESC WORD)
  setatag PROCEDURE (PDESC BYTE)
  setval PROCEDURE (PDESC WORD)
  addval PROCEDURE (PDESC WORD)
  newdesc PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  freedesc PROCEDURE (PDESC)
  eval PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  orderdesc PROCEDURE (PNODE PDESC PDESC) RETURNS (PDESC PDESC)
  orderspc2 PROCEDURE (PNODE PSPEC PSPEC) RETURNS (PSPEC PSPEC)
  pushregs PROCEDURE
  popregs PROCEDURE
  isfreereg PROCEDURE (WORD) RETURNS (BYTE)
  related PROCEDURE (WORD BYTE) RETURNS (WORD)
  newspec PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  freespec PROCEDURE (PSPEC)
  depth PROCEDURE RETURNS (WORD)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  segment BYTE
  adrsize BYTE
  idxsize BYTE
  regfp WORD
  regfpo WORD
  sindex SPEC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Displace.p%T1.1 11/05/81 12:09:45 - 87wega3.2c.%00'

INTERNAL

  isfreer PROCEDURE (reg WORD) RETURNS (yes BYTE)
  ENTRY
    yes := isfreereg(reg)
  END isfreer

  indexreg PROCEDURE (o PDESC) RETURNS (r PDESC)
  LOCAL
    reg WORD
  ENTRY
    r := newdesc(MREG, idxsize)
    reg := dindex(o)
    setreg(r, reg)
  END indexreg

  basereg PROCEDURE (o PDESC) RETURNS (r PDESC)
  LOCAL
    reg WORD
  ENTRY
    r := newdesc(MREG, idxsize)
    reg := dbase(o)
    IF segment = 1 THEN reg := related(reg, RLOHALF) FI
    setreg(r, reg)
  END basereg

  dispda PROCEDURE (o PDESC, i PDESC) RETURNS (r PDESC)
  ENTRY
    IF dmode(i)
    CASE MIMM THEN
      addval(o, dval(i))
    ELSE
      pushregs
      usedesc(o)
      i := coerce(i, #sindex)
      popregs
      setmode(o, MX)
      setindex(o, dreg(i))
    FI
    freedesc(i)
    r := o
  END dispda

  dispba PROCEDURE (o PDESC, i PDESC) RETURNS (r PDESC)
  LOCAL
    b PDESC
  ENTRY
    IF dmode(i)
    CASE MIMM THEN
      addval(o, dval(i))
    CASE MREG THEN
      setmode(o, MBX)
      setindex(o, dreg(i))
    ELSE
      IF isfreer(dbase(o)) = 1 THEN
        b := basereg(o)
        gen2(IADD, idxsize, b, i)
        freedesc(b)
      ELSE
        pushregs
        usedesc(o)
        i := coerce(i, #sindex)
        popregs
        setmode(o, MBX)
        setindex(o, dreg(i))
      FI
    FI
    freedesc(i)
    r := o
  END dispba

  dispx PROCEDURE (o PDESC, i PDESC) RETURNS (r PDESC)
  LOCAL
    x PDESC
  ENTRY
    IF dmode(i)
    CASE MIMM THEN
      addval(o, dval(i))
    CASE MREG THEN
      x := indexreg(o)
      gen2(IADD, idxsize, i, x)
      freedesc(x)
      IF dtag(o) = TFRAME ANDIF dindex(o) = regfpo THEN addval(o, depth) FI
      setindex(o, dreg(i))
    ELSE
      IF isfreer(dindex(o)) = 1 THEN
        x := indexreg(o)
        gen2(IADD, idxsize, x, i)
        freedesc(x)
      ELSE
        pushregs
        usedesc(o)
        i := coerce(i, #sindex)
        popregs
        x := indexreg(o)
        gen2(IADD, idxsize, i, x)
        freedesc(x)
        IF dtag(o) = TFRAME ANDIF dindex(o) = regfpo THEN addval(o, depth) FI
        setindex(o, dreg(i))
      FI
    FI
    freedesc(i)
    r := o
  END dispx

  dispir PROCEDURE (o PDESC, i PDESC) RETURNS (r PDESC)
  LOCAL
    b PDESC
  ENTRY
    IF dmode(i)
    CASE MIMM THEN
      setmode(o, MBA)
      setval(o, dval(i))
    CASE MREG THEN
      IF isfreer(dbase(o)) = 1 THEN
        b := basereg(o)
        gen2(IADD, idxsize, b, i)
        freedesc(b)
      ELSE
        setmode(o, MBX)
        setindex(o, dreg(i))
      FI
    ELSE
      IF isfreer(dbase(o)) = 1 THEN
        b := basereg(o)
        gen2(IADD, idxsize, b, i)
        freedesc(b)
      ELSE
        pushregs
        usedesc(o)
        i := coerce(i, #sindex)
        popregs
        setmode(o, MBX)
        setindex(o, dreg(i))
      FI
    FI
    freedesc(i)
    r := o
  END dispir

  dispbx PROCEDURE (o PDESC, i PDESC) RETURNS (r PDESC)
  LOCAL
    x PDESC
  ENTRY
    IF dmode(i)
    CASE MIMM THEN
      addval(o, dval(i))
    CASE MREG THEN
      IF isfreer(dindex(o)) = 1 THEN
        x := indexreg(o)
        gen2(IADD, idxsize, x, i)
        freedesc(x)
      ELSE
        x := indexreg(o)
        gen2(IADD, idxsize, i, x)
        freedesc(x)
        setindex(o, dreg(i))
      FI
    ELSE
      IF isfreer(dindex(o)) = 1 THEN
        x := indexreg(o)
        gen2(IADD, idxsize, x, i)
        freedesc(x)
      ELSE
        pushregs
        usedesc(o)
        i := coerce(i, #sindex)
        popregs
        x := indexreg(o)
        gen2(IADD, idxsize, i, x)
        freedesc(x)
        setindex(o, dreg(i))
      FI
    FI
    freedesc(i)
    r := o
  END dispbx

GLOBAL

  displace PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    s2 PSPEC
    s3 PSPEC
    s4 PSPEC
    o1 PDESC
    o2 PDESC
    a PDESC
    i PDESC
  ENTRY
    s3 := newspec(WADR, adrsize, SNONE, 0, 1)
    s4 := newspec(WSRC, idxsize, SNONE, 0, 1)
    s1, s2 := orderspc2(p, s3, s4)
    pushregs
    o1 := eval(son(p, 0), s1)
    popregs
    pushregs
    usedesc(o1)
    o2 := eval(son(p, 1), s2)
    popregs
    a, i := orderdesc(p, o1, o2)
    pushregs
    usedesc(i)
    a := coerce(a, s3)
    popregs
    pushregs
    usedesc(a)
    i := coerce(i, s4)
    popregs
    IF dmode(a)
    CASE MDA THEN
      r := dispda(a, i)
    CASE MBA THEN
      r := dispba(a, i)
    CASE MIR THEN
      r := dispir(a, i)
    CASE MX THEN
      r := dispx(a, i)
    CASE MBX THEN
      r := dispbx(a, i)
    FI
    freespec(s1)
    freespec(s2)
  END displace

  ! BX has no constant part: it goes into the index. !
  fixbx PROCEDURE (o PDESC)
  LOCAL
    x PDESC
    c PDESC
    d WORD
  ENTRY
    IF o <> NIL ANDIF dmode(o) = MBX THEN
      IF dtag(o) = TFRAME ANDIF dbase(o) = regfp THEN
        d := depth
      ELSE
        d := 0
      FI
      IF dval(o) + doff(o) + d <> 0 THEN
        c := newdesc(MIMM, idxsize)
        setval(c, dval(o) + d)
        settag(c, dtag(o), doff(o))
        setatag(o, TNONE)
        settag(o, TNONE, 0)
        IF isfreer(dindex(o)) = 1 THEN
          x := indexreg(o)
          gen2(IADD, idxsize, x, c)
          freedesc(x)
        ELSE
          pushregs
          usedesc(o)
          c := coerce(c, #sindex)
          popregs
          x := indexreg(o)
          gen2(IADD, idxsize, c, x)
          freedesc(x)
          setindex(o, dreg(c))
        FI
        freedesc(c)
      FI
    FI
  END fixbx

END displace
