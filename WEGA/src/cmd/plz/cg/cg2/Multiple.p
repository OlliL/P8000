! Multiple.p: /usr/lib/plzcg2 0x8e68..0x9922 (PLZ/SYS), its data 0x86aa..0x86e8: values of any size: comparison,
  assignment, pushing !

multiple MODULE

CONSTANT
  IADD := 0
  SNONE := 0
  WREG := 0
  SBYTE := 1
  SWORD := 3
  WADR := 5
  WPUSH := 6
  IJP := %0C
  ILD := %0E
  SMULT := %10
  ISUB := %23
  ZEQ := %24
  ZNE := %29
  ILDIR := %2B
  ICPSIR := %2C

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
  gen4 PROCEDURE (BYTE BYTE PDESC PDESC PDESC PDESC)
  usedesc PROCEDURE (PDESC)
  regdesc PROCEDURE (PSPEC) RETURNS (PDESC)
  toind PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  coerce PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  dreg PROCEDURE (PDESC) RETURNS (WORD)
  setreg PROCEDURE (PDESC WORD)
  setval PROCEDURE (PDESC WORD)
  freedesc PROCEDURE (PDESC)
  eval PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  nextout PROCEDURE (PDESC) RETURNS (PDESC WORD WORD)
  nextsize PROCEDURE RETURNS (WORD)
  orderdesc PROCEDURE (PNODE PDESC PDESC) RETURNS (PDESC PDESC)
  orderspc2 PROCEDURE (PNODE PSPEC PSPEC) RETURNS (PSPEC PSPEC)
  pushregs PROCEDURE
  popregs PROCEDURE
  newspec PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  freespec PROCEDURE (PSPEC)
  adddepth PROCEDURE (INTEGER)
  nodesub PROCEDURE (PNODE) RETURNS (BYTE)
  nodeval PROCEDURE (PNODE) RETURNS (WORD)
  nodeval2 PROCEDURE (PNODE) RETURNS (WORD)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  nodeoff PROCEDURE (PNODE) RETURNS (WORD)
  segment BYTE
  adrsize BYTE
  idxsize BYTE
  dspoff DESC
  dsp DESC
  dresult DESC
  dconst DESC
  dccne DESC
  dcc DESC
  dlabel DESC
  sword SPEC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Multiple.p%T1.1 11/05/81 12:14:18 - 87wega3.2c.%00'

INTERNAL

  eqcc PROCEDURE (op BYTE) RETURNS (cc BYTE)
  ENTRY
    IF op
    CASE ZEQ THEN
      cc := %0E
    CASE ZNE THEN
      cc := 6
    ELSE
      fatal(115)
    FI
  END eqcc

GLOBAL

  cmpstack PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    u1 ARRAY [4 BYTE]
    s1 PSPEC
    o1 PDESC
    o2 PDESC
    a1 PDESC
    a2 PDESC
    cnt PDESC
    len INTEGER
  ENTRY
    s := newspec(WPUSH, SMULT, SNONE, 0, 0)
    pushregs
    o1 := eval(son(p, 0), s)
    popregs
    pushregs
    o2 := eval(son(p, 1), s)
    popregs
    cnt := regdesc(#sword)
    setval(#dconst, nodeval2(p))
    gen2(ILD, SWORD, cnt, #dconst)
    s1 := newspec(WREG, adrsize, SNONE, 0, 1)
    a1 := regdesc(s1)
    a2 := regdesc(s1)
    IF nodeval2(p) AND 1 = 1 THEN
      len := INTEGER (nodeval2(p) + 1)
    ELSE
      len := INTEGER nodeval2(p)
    FI
    setval(#dconst, WORD len)
    gen2(ILD, adrsize, a1, #dsp)
    gen2(IADD, idxsize, #dspoff, #dconst)
    gen2(ILD, adrsize, a2, #dsp)
    gen2(IADD, idxsize, #dspoff, #dconst)
    a1 := toind(a1, NIL)
    a2 := toind(a2, NIL)
    gen4(ICPSIR, SBYTE, a1, a2, cnt, #dccne)
    setval(#dcc, WORD eqcc(nodesub(p)))
    setval(#dlabel, nodeval(p))
    gen2(IJP, SNONE, #dcc, #dlabel)
    adddepth((-len) * 2)
    freespec(s1)
    freedesc(o1)
    freedesc(o2)
    freedesc(a1)
    freedesc(a2)
    freedesc(cnt)
    r := NIL
  END cmpstack

  cmpblock PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    s2 PSPEC
    o1 PDESC
    o2 PDESC
    cnt PDESC
  ENTRY
    s1 := newspec(WREG, adrsize, SNONE, 0, 1)
    s2 := newspec(WADR, adrsize, SNONE, 0, 1)
    pushregs
    o1 := eval(son(p, 0), s1)
    popregs
    pushregs
    usedesc(o1)
    o2 := eval(son(p, 1), s1)
    popregs
    pushregs
    usedesc(o2)
    o1 := coerce(o1, s1)
    o1 := coerce(o1, s2)
    popregs
    pushregs
    usedesc(o1)
    o2 := coerce(o2, s1)
    o2 := coerce(o2, s2)
    popregs
    pushregs
    usedesc(o1)
    usedesc(o2)
    cnt := regdesc(#sword)
    setval(#dconst, nodeval2(p))
    gen2(ILD, SWORD, cnt, #dconst)
    popregs
    gen4(ICPSIR, SBYTE, o1, o2, cnt, #dccne)
    setval(#dcc, WORD eqcc(nodesub(p)))
    setval(#dlabel, nodeval(p))
    gen2(IJP, SNONE, #dcc, #dlabel)
    freespec(s1)
    freespec(s2)
    freedesc(o1)
    freedesc(o2)
    freedesc(cnt)
    r := NIL
  END cmpblock

  moveblock PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    s2 PSPEC
    u1 WORD
    o1 PDESC
    o2 PDESC
    dst PDESC
    src PDESC
    cnt PDESC
  ENTRY
    s1 := newspec(WREG, adrsize, SNONE, 0, 1)
    s2 := newspec(WADR, adrsize, SNONE, 0, 1)
    pushregs
    o1 := eval(son(p, 0), s1)
    popregs
    pushregs
    usedesc(o1)
    o2 := eval(son(p, 1), s1)
    popregs
    pushregs
    usedesc(o2)
    o1 := coerce(o1, s1)
    o1 := coerce(o1, s2)
    popregs
    pushregs
    usedesc(o1)
    o2 := coerce(o2, s1)
    o2 := coerce(o2, s2)
    popregs
    dst, src := orderdesc(p, o1, o2)
    pushregs
    usedesc(src)
    usedesc(dst)
    cnt := regdesc(#sword)
    setval(#dconst, nodeval(p))
    gen2(ILD, SWORD, cnt, #dconst)
    popregs
    gen4(ILDIR, SBYTE, dst, src, cnt, NIL)
    freespec(s1)
    freespec(s2)
    freedesc(dst)
    freedesc(src)
    freedesc(cnt)
    r := NIL
  END moveblock

  pushblock PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    s2 PSPEC
    src PDESC
    dst PDESC
    cnt PDESC
    len WORD
    isparm BYTE
  ENTRY
    isparm := 0
    IF nodeoff(p) <> %FFFF THEN isparm := 1 FI
    s1 := newspec(WREG, adrsize, SNONE, 0, 1)
    s2 := newspec(WADR, adrsize, SNONE, 0, 1)
    pushregs
    src := eval(son(p, 0), s1)
    popregs
    pushregs
    src := coerce(src, s1)
    src := coerce(src, s2)
    popregs
    pushregs
    usedesc(src)
    cnt := regdesc(#sword)
    setval(#dconst, nodeval(p))
    gen2(ILD, SWORD, cnt, #dconst)
    IF nodeval(p) AND 1 = 1 THEN
      len := nodeval(p) + 1
    ELSE
      len := nodeval(p)
    FI
    IF isparm = 0 THEN
      setval(#dconst, len)
      gen2(ISUB, SWORD, #dspoff, #dconst)
    FI
    dst := regdesc(s1)
    gen2(ILD, adrsize, dst, #dsp)
    IF isparm = 1 THEN
      setval(#dconst, nodeoff(p))
      IF segment = 1 THEN setreg(dst, dreg(dst) + 2) FI
      gen2(IADD, SWORD, dst, #dconst)
      IF segment = 1 THEN setreg(dst, dreg(dst) - 2) FI
    FI
    dst := toind(dst, NIL)
    popregs
    gen4(ILDIR, SBYTE, dst, src, cnt, NIL)
    IF isparm = 0 THEN adddepth(INTEGER len) FI
    freespec(s1)
    freespec(s2)
    freedesc(src)
    freedesc(dst)
    freedesc(cnt)
    IF isparm = 1 THEN
      r := NIL
    ELSE
      r := #dresult
    FI
  END pushblock

  popblock PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    s2 PSPEC
    s3 PSPEC
    s4 PSPEC
    s5 PSPEC
    o1 PDESC
    o2 PDESC
    src PDESC
    dst PDESC
    cnt PDESC
    len WORD
    size WORD
    off WORD
    iscall BYTE
    n WORD
    next WORD
  ENTRY
    iscall := 0
    s3 := newspec(WREG, adrsize, SNONE, 0, 1)
    s4 := newspec(WADR, adrsize, SNONE, 0, 1)
    s5 := newspec(WPUSH, SMULT, SNONE, 0, 0)
    s1, s2 := orderspc2(p, s3, s5)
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
    dst := coerce(dst, s3)
    dst := coerce(dst, s4)
    popregs
    pushregs
    usedesc(dst)
    cnt := regdesc(#sword)
    setval(#dconst, nodeval(p))
    gen2(ILD, SWORD, cnt, #dconst)
    src := regdesc(s3)
    gen2(ILD, adrsize, src, #dsp)
    src := toind(src, NIL)
    popregs
    IF nodeval(p) AND 1 = 1 THEN
      len := nodeval(p) + 1
    ELSE
      len := nodeval(p)
    FI
    next := nextsize
    IF iscall = 1 ANDIF size AND 1 = 1 ANDIF next = 1 THEN
      n := len - 2
      setval(#dconst, n)
    ELSE
      n := len
      setval(#dconst, len)
    FI
    gen2(IADD, SWORD, #dspoff, #dconst)
    gen4(ILDIR, SBYTE, dst, src, cnt, NIL)
    adddepth(INTEGER (-n))
    freespec(s3)
    freespec(s4)
    freespec(s5)
    freedesc(src)
    freedesc(dst)
    freedesc(cnt)
    r := NIL
  END popblock

END multiple
