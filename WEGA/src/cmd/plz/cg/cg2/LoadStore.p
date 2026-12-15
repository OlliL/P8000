! LoadStore.p: /usr/lib/plzcg2 0x7b9c..0x87f6 (PLZ/SYS), its data 0x84a4..0x853e: variables, constants, jumps,
  assignments !

loadstore MODULE

CONSTANT
  SNONE := 0
  TNONE := 0
  WREG := 0
  MIMM := 1
  SBYTE := 1
  MREG := 2
  TDATA := 2
  WSRC := 2
  MIR := 3
  SWORD := 3
  TEXT := 3
  MDA := 4
  TFRAME := 4
  MX := 5
  WADR := 5
  ICP := 6
  MBA := 6
  ICPI := 7
  MBX := 7
  SLONG := 7
  WSRCI := 7
  MSTK := 8
  IJP := %0C
  ILD := %0E
  IPOP := %18
  IST := %20
  ISTI := %21
  ILABEL := %29
  RHIHALF := %30
  RLOHALF := %40
  SVOID := %FF

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  fatal PROCEDURE (BYTE)
  gen2 PROCEDURE (BYTE BYTE PDESC PDESC)
  usedesc PROCEDURE (PDESC)
  clearreg PROCEDURE (WORD)
  regdesc PROCEDURE (PSPEC) RETURNS (PDESC)
  load PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  pop PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  overlaps PROCEDURE (PDESC PDESC) RETURNS (BYTE)
  coerce PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  dmode PROCEDURE (PDESC) RETURNS (BYTE)
  dsize PROCEDURE (PDESC) RETURNS (BYTE)
  dreg PROCEDURE (PDESC) RETURNS (WORD)
  setmode PROCEDURE (PDESC BYTE)
  setsize PROCEDURE (PDESC BYTE)
  setmem PROCEDURE (PDESC BYTE)
  settag PROCEDURE (PDESC BYTE WORD)
  setreg PROCEDURE (PDESC WORD)
  setbase PROCEDURE (PDESC WORD)
  setindex PROCEDURE (PDESC WORD)
  setatag PROCEDURE (PDESC BYTE)
  setval PROCEDURE (PDESC WORD)
  addval PROCEDURE (PDESC WORD)
  newdesc PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  freedesc PROCEDURE (PDESC)
  eval PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  varoff PROCEDURE (WORD) RETURNS (WORD WORD)
  ccof PROCEDURE (BYTE) RETURNS (BYTE)
  movesp PROCEDURE (WORD)
  height PROCEDURE (PNODE) RETURNS (BYTE)
  nextout PROCEDURE (PDESC) RETURNS (PDESC WORD WORD)
  nextsize PROCEDURE RETURNS (WORD)
  order4 PROCEDURE (PNODE PDESC PSPEC PDESC PSPEC) RETURNS (PDESC PSPEC PDESC PSPEC)
  orderspec PROCEDURE (PNODE PSPEC PSPEC) RETURNS (PSPEC PSPEC)
  orderdesc PROCEDURE (PNODE PDESC PDESC) RETURNS (PDESC PDESC)
  pushregs PROCEDURE
  popregs PROCEDURE
  related PROCEDURE (WORD BYTE) RETURNS (WORD)
  newspec PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  freespec PROCEDURE (PSPEC)
  swant PROCEDURE (PSPEC) RETURNS (BYTE)
  adddepth PROCEDURE (INTEGER)
  nodesub PROCEDURE (PNODE) RETURNS (BYTE)
  nodesize PROCEDURE (PNODE) RETURNS (BYTE)
  nodetag PROCEDURE (PNODE) RETURNS (BYTE)
  nodefirst PROCEDURE (PNODE) RETURNS (BYTE)
  nodeval PROCEDURE (PNODE) RETURNS (WORD)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  addflag PROCEDURE (PNODE BYTE)
  segment BYTE
  adrsize BYTE
  regfp WORD
  regfpo WORD
  optshare BYTE
  dcc DESC
  dlabel DESC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]/plz/cg/cg2/LoadStore.p%T1.2 02/07/82 11:11:33 - 87wega3.2c.%00'
  wantadr ARRAY [8 BYTE] := [5 0 5 ...]

GLOBAL

  condjump PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    s2 PSPEC
    o2 PDESC
    o3 PDESC
    size BYTE
    op BYTE
    p1 PNODE
    p2 PNODE
  ENTRY
    p1 := son(p, 0)
    p2 := son(p, 1)
    size := nodesize(p)
    s1 := newspec(WSRC, size, SNONE, 0, 0)
    pushregs
    r := eval(p1, s1)
    IF dmode(r) = MREG ANDIF nodesize(son(p1, 0)) = SVOID ANDIF nodesize(son(p2, 0)) = SVOID THEN
      usedesc(r)
      s2 := newspec(WREG, size, SNONE, 1, 1)
      o3 := regdesc(s2)
      gen2(ILD, size, o3, r)
      freedesc(r)
      r := o3
      freespec(s2)
    FI
    popregs
    pushregs
    usedesc(r)
    o2 := eval(p2, s1)
    popregs
    r, s1, o2, s1 := order4(p, r, s1, o2, s1)
    IF dmode(o2) = MIMM ANDIF dmode(r) <> MIMM ANDIF size <> SLONG THEN
      r := coerce(r, s1)
      IF dmode(r) = MREG THEN
        op := ICP
      ELSE
        op := ICPI
      FI
      gen2(op, size, r, o2)
    ELSE
      s2 := newspec(WREG, size, SNONE, 0, 0)
      pushregs
      usedesc(o2)
      r := coerce(r, s2)
      popregs
      pushregs
      usedesc(r)
      o2 := coerce(o2, s1)
      popregs
      gen2(ICP, size, r, o2)
      freespec(s2)
    FI
    setval(#dcc, WORD ccof(nodesub(p)))
    setval(#dlabel, nodeval(p))
    gen2(IJP, SNONE, #dcc, #dlabel)
    freespec(s1)
    freedesc(o2)
    freedesc(r)
    r := NIL
  END condjump

  jump PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  ENTRY
    setval(#dcc, 8)
    setval(#dlabel, nodeval(p))
    gen2(IJP, SNONE, #dcc, #dlabel)
    r := NIL
  END jump

  label PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  ENTRY
    setval(#dlabel, nodeval(p))
    gen2(ILABEL, SNONE, #dlabel, NIL)
  END label

INTERNAL

  wantind PROCEDURE (want BYTE) RETURNS (r BYTE)
  ENTRY
    r := wantadr[want]
  END wantind

GLOBAL

  literal PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    v WORD
  ENTRY
    v := nodeval(p)
    IF nodesize(p) = SBYTE THEN v := WORD (BYTE v) FI
    r := newdesc(MIMM, nodesize(p))
    setval(r, v)
  END literal

  variable PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    reg WORD
    off WORD
  ENTRY
    IF nodetag(p)
    CASE TDATA TEXT THEN
      r := newdesc(MDA, nodesize(p))
      settag(r, nodetag(p), nodeval(p))
      setmem(r, 1)
    CASE TFRAME THEN
      reg, off := varoff(nodeval(p))
      IF optshare AND segment = 1 THEN
        r := newdesc(MBA, nodesize(p))
        settag(r, TFRAME, off)
        setbase(r, regfp)
        setatag(r, TNONE)
      ELSE
        r := newdesc(MX, nodesize(p))
        settag(r, TFRAME, off)
        setreg(r, regfpo)
        setatag(r, TNONE)
      FI
      setmem(r, 1)
    ELSE
      fatal(104)
    FI
  END variable

  indirect PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
  ENTRY
    s1 := newspec(wantind(swant(s)), adrsize, SNONE, 0, 1)
    pushregs
    r := eval(son(p, 0), s1)
    popregs
    r := coerce(r, s1)
    setmem(r, 1)
    setsize(r, nodesize(p))
    freespec(s1)
  END indirect

  address PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    reg WORD
    off WORD
  ENTRY
    IF nodetag(p)
    CASE TDATA TEXT THEN
      r := newdesc(MDA, nodesize(p))
      settag(r, nodetag(p), nodeval(p))
    CASE TFRAME THEN
      reg, off := varoff(nodeval(p))
      IF optshare AND segment = 1 THEN
        r := newdesc(MBA, nodesize(p))
        settag(r, TFRAME, off)
        setbase(r, regfp)
        setatag(r, TNONE)
      ELSE
        r := newdesc(MX, nodesize(p))
        settag(r, TFRAME, off)
        setindex(r, regfpo)
        setatag(r, TNONE)
      FI
    ELSE
      fatal(100)
    FI
  END address

INTERNAL

  dispof PROCEDURE (o PDESC, val WORD) RETURNS (r PDESC)
  ENTRY
    IF dmode(o)
    CASE MDA MX MBA THEN
      addval(o, val)
      r := o
    CASE MIR THEN
      setmode(o, MBA)
      settag(o, TNONE, 0)
      setval(o, val)
      r := o
    CASE MBX THEN
      addval(o, val)
      r := o
    ELSE
      fatal(103)
    FI
  END dispof

  longconst PROCEDURE (o PDESC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    o2 PDESC
    reg WORD
  ENTRY
    s1 := newspec(WREG, SLONG, SNONE, 0, 0)
    r := regdesc(s1)
    reg := dreg(r)
    clearreg(related(reg, RHIHALF))
    o2 := newdesc(MREG, SWORD)
    setreg(o2, related(reg, RLOHALF))
    gen2(ILD, SWORD, o2, o)
    freespec(s1)
    freedesc(o2)
  END longconst

GLOBAL

  ! Which side of an assignment comes first: for the results of calls. !
  setorder PROCEDURE (p PNODE)
  LOCAL
    first BYTE
    p1 PNODE
    p2 PNODE
  ENTRY
    first := nodefirst(p)
    p1 := son(p, 0)
    p2 := son(p, 1)
    IF first = 0 THEN
      addflag(p2, %10)
      IF height(p2) > 1 THEN addflag(p1, %10) FI
    ELSE
      IF first = 1 THEN
        addflag(p1, %10)
        IF height(p1) > 1 THEN addflag(p2, %10) FI
      FI
    FI
  END setorder

  assign PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    s2 PSPEC
    s3 PSPEC
    s4 PSPEC
    s5 PSPEC
    o1 PDESC
    o2 PDESC
    dst PDESC
    src PDESC
    o6 PDESC
    u1 WORD
    size WORD
    off WORD
    iscall BYTE
    next WORD
  ENTRY
    setorder(p)
    iscall := 0
    s3 := newspec(WADR, adrsize, SNONE, 0, 1)
    s4 := newspec(WSRCI, nodesize(p), SNONE, 0, 0)
    s1, s2 := orderspec(p, s3, s4)
    pushregs
    o1 := eval(son(p, 0), s1)
    popregs
    pushregs
    usedesc(o1)
    o2 := eval(son(p, 1), s2)
    popregs
    dst, src := orderdesc(p, o1, o2)
    IF src = NIL THEN
      src, size, off := nextout(src)
      iscall := 1
    FI
    pushregs
    usedesc(src)
    dst := coerce(dst, s3)
    popregs
    pushregs
    usedesc(dst)
    IF dmode(dst)
    CASE MBA MBX THEN
      IF dmode(src)
      CASE MIMM MSTK THEN
        freespec(s4)
        s4 := newspec(WREG, nodesize(p), SNONE, 0, 0)
      ELSE
      FI
    FI
    IF (iscall <> 1 ORIF dmode(src) <> MSTK ORIF size <> 1) ANDIF (dmode(src) <> MREG ORIF dsize(src) <> SBYTE) THEN
      src := coerce(src, s4)
    FI
    popregs
    IF dmode(src) = MSTK THEN
      IF nodesize(p) = SLONG ANDIF overlaps(src, dst) = 1 THEN
        s5 := newspec(WREG, SLONG, SNONE, 0, 0)
        src := pop(src, s5)
        freespec(s5)
      FI
      IF nodesize(p) = SBYTE THEN
        next := nextsize
        IF iscall = 1 ANDIF size = 1 ANDIF off AND 1 = 0 THEN
          s5 := newspec(WREG, SBYTE, SNONE, 1, 0)
          src := load(src, s5)
          freespec(s5)
        ELSE
          s5 := newspec(WREG, SBYTE, SNONE, 0, 0)
          src := pop(src, s5)
          freespec(s5)
        FI
      FI
    FI
    IF dmode(src)
    CASE MIMM THEN
      IF dsize(src) = SLONG THEN
        pushregs
        usedesc(dst)
        o6 := longconst(src)
        popregs
        gen2(IST, SLONG, dst, o6)
        freedesc(o6)
      ELSE
        gen2(ISTI, dsize(src), dst, src)
      FI
    CASE MSTK THEN
      IF iscall = 1 ANDIF nodesize(p) = SBYTE THEN
        gen2(IST, SBYTE, dst, src)
        IF off AND 1 = 0 ANDIF next = 0 THEN movesp(%FFFE) FI
      ELSE
        gen2(IPOP, nodesize(p), dst, src)
        IF iscall = 0 THEN
          IF nodesize(p)
          CASE SWORD THEN
            adddepth(-2)
          CASE SLONG THEN
            adddepth(-4)
          FI
        FI
      FI
    ELSE
      gen2(IST, nodesize(p), dst, src)
    FI
    freespec(s3)
    freespec(s4)
    freedesc(dst)
    freedesc(src)
    r := NIL
  END assign

END loadstore
