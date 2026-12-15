! Multiply.p: /usr/lib/plzcg2 0x9922..0xa476 (PLZ/SYS), its data 0x86e8..0x8728: MULT and DIV !

multiply MODULE

CONSTANT
  IADD := 0
  SNONE := 0
  WREG := 0
  ZLDC := 0
  SBYTE := 1
  MREG := 2
  WSRC := 2
  SWORD := 3
  ICP := 6
  SLONG := 7
  IDIV := 9
  IJR := %0D
  ILD := %0E
  RLOW := %10
  IMULT := %14
  RWHOLE := %20
  ISUB := %23
  ITEST := %24
  RHIHALF := %30
  ZDIV := %33
  ZMOD := %34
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
  clearreg PROCEDURE (WORD)
  signext PROCEDURE (WORD)
  coerce PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  dmode PROCEDURE (PDESC) RETURNS (BYTE)
  dsize PROCEDURE (PDESC) RETURNS (BYTE)
  dreg PROCEDURE (PDESC) RETURNS (WORD)
  setsize PROCEDURE (PDESC BYTE)
  setreg PROCEDURE (PDESC WORD)
  newdesc PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  freedesc PROCEDURE (PDESC)
  eval PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  order4 PROCEDURE (PNODE PDESC PSPEC PDESC PSPEC) RETURNS (PDESC PSPEC PDESC PSPEC)
  orderspec PROCEDURE (PNODE PSPEC PSPEC) RETURNS (PSPEC PSPEC)
  pushregs PROCEDURE
  popregs PROCEDURE
  usereg PROCEDURE (WORD BYTE)
  related PROCEDURE (WORD BYTE) RETURNS (WORD)
  regsize PROCEDURE (WORD) RETURNS (BYTE)
  larger PROCEDURE (BYTE BYTE) RETURNS (BYTE)
  doubled PROCEDURE (BYTE) RETURNS (BYTE)
  newspec PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  freespec PROCEDURE (PSPEC)
  smin PROCEDURE (PSPEC) RETURNS (BYTE)
  sbyter PROCEDURE (PSPEC) RETURNS (BYTE)
  snot0 PROCEDURE (PSPEC) RETURNS (BYTE)
  nodeop PROCEDURE (PNODE) RETURNS (BYTE)
  nodesub PROCEDURE (PNODE) RETURNS (BYTE)
  nodesize PROCEDURE (PNODE) RETURNS (BYTE)
  nodesign PROCEDURE (PNODE) RETURNS (BYTE)
  nodefirst PROCEDURE (PNODE) RETURNS (BYTE)
  nodeval PROCEDURE (PNODE) RETURNS (WORD)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  dimm1 DESC
  dimm2 DESC
  dimm4 DESC
  dimm6 DESC
  dcctrue DESC
  dccult DESC
  dccmi DESC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Multiply.p%T1.1 11/05/81 12:14:47 - 87wega3.2c.%00'

INTERNAL

  mulspecs PROCEDURE (p PNODE, s PSPEC) RETURNS (s1 PSPEC, s2 PSPEC)
  LOCAL
    size BYTE
    dsize BYTE
    byter BYTE
  ENTRY
    size := nodesize(p)
    IF size = SBYTE THEN
      byter := 1
      dsize := SLONG
    ELSE
      byter := sbyter(s)
      dsize := doubled(size)
    FI
    s1 := newspec(WREG, size, larger(dsize, smin(s)), byter, snot0(s))
    IF size = SBYTE THEN
      s2 := newspec(WREG, size, SWORD, 1, 0)
    ELSE
      s2 := newspec(WSRC, size, SNONE, 0, 0)
    FI
    s1, s2 := orderspec(p, s1, s2)
  END mulspecs

  mulopnd PROCEDURE (o PDESC, s PSPEC, p PNODE) RETURNS (r PDESC)
  LOCAL
    reg WORD
  ENTRY
    r := coerce(o, s)
    IF dsize(r) = SBYTE THEN
      reg := dreg(r)
      reg := related(reg, RWHOLE)
      IF nodesign(p) = 1 THEN
        signext(reg)
      ELSE
        clearreg(related(reg, RHIHALF))
      FI
      setreg(r, reg)
      setsize(r, SWORD)
    FI
  END mulopnd

  mulres PROCEDURE (o PDESC, p PNODE)
  LOCAL
    reg WORD
  ENTRY
    reg := dreg(o)
    reg := related(reg, RLOHALF)
    IF nodesize(p) = SBYTE THEN reg := related(reg, RLOHALF) FI
    setreg(o, reg)
    setsize(o, regsize(reg))
  END mulres

  usehigh PROCEDURE (o PDESC)
  LOCAL
    reg WORD
  ENTRY
    IF dmode(o) = MREG THEN
      reg := dreg(o)
      IF regsize(reg) = SBYTE THEN reg := related(reg, RWHOLE) FI
      IF related(reg, RLOW) <> 0 THEN RETURN FI
    FI
    usedesc(o)
  END usehigh

  whole PROCEDURE (o PDESC)
  LOCAL
    reg WORD
  ENTRY
    reg := dreg(o)
    reg := related(reg, RWHOLE)
    setreg(o, reg)
    setsize(o, regsize(reg))
  END whole

GLOBAL

  multiply PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    s2 PSPEC
    o2 PDESC
  ENTRY
    s1, s2 := mulspecs(p, s)
    pushregs
    r := eval(son(p, 0), s1)
    popregs
    pushregs
    usedesc(r)
    o2 := eval(son(p, 1), s2)
    popregs
    r, s1, o2, s2 := order4(p, r, s1, o2, s2)
    pushregs
    usehigh(o2)
    r := mulopnd(r, s1, p)
    popregs
    usedesc(r)
    o2 := mulopnd(o2, s2, p)
    whole(r)
    gen2(IMULT, dsize(o2), r, o2)
    mulres(r, p)
    freespec(s1)
    freespec(s2)
    freedesc(o2)
  END multiply

INTERNAL

  divfirst PROCEDURE (o PDESC, s PSPEC, p PNODE) RETURNS (r PDESC)
  LOCAL
    reg WORD
  ENTRY
    IF nodefirst(p) = 1 ANDIF dmode(o) = MREG THEN
      r := coerce(o, s)
      reg := dreg(r)
      reg := related(reg, RWHOLE)
      IF nodesize(p) = SBYTE THEN reg := related(reg, RWHOLE) FI
      usereg(reg, 0)
    ELSE
      r := o
      usedesc(r)
    FI
  END divfirst

  dividend PROCEDURE (o PDESC, s PSPEC, p PNODE) RETURNS (r PDESC)
  LOCAL
    reg WORD
  ENTRY
    r := coerce(o, s)
    reg := dreg(r)
    reg := related(reg, RWHOLE)
    IF nodesign(p) = 1 THEN
      signext(reg)
    ELSE
      clearreg(related(reg, RHIHALF))
    FI
    IF nodesize(p) = SBYTE THEN
      reg := related(reg, RWHOLE)
      IF nodesign(p) = 1 THEN
        signext(reg)
      ELSE
        clearreg(related(reg, RHIHALF))
      FI
    FI
    setreg(r, reg)
    setsize(r, regsize(reg))
  END dividend

  divisor PROCEDURE (o PDESC, sign BYTE)
  LOCAL
    reg WORD
  ENTRY
    IF dsize(o) = SBYTE THEN
      reg := dreg(o)
      reg := related(reg, RWHOLE)
      IF sign = 1 THEN
        signext(reg)
      ELSE
        clearreg(related(reg, RHIHALF))
      FI
      setreg(o, reg)
      setsize(o, regsize(reg))
    FI
  END divisor

  ! The quotient in the low, the remainder in the high half. !
  divres PROCEDURE (o PDESC, p PNODE)
  LOCAL
    reg WORD
  ENTRY
    reg := dreg(o)
    IF nodesub(p) = ZMOD THEN
      reg := related(reg, RHIHALF)
    ELSE
      reg := related(reg, RLOHALF)
    FI
    IF nodesize(p) = SBYTE THEN reg := related(reg, RLOHALF) FI
    setreg(o, reg)
    setsize(o, regsize(reg))
  END divres

  ! An unsigned division by a number with its sign bit set. !
  udivide PROCEDURE (o1 PDESC, o2 PDESC, p PNODE)
  LOCAL
    lo PDESC
    hi PDESC
    size BYTE
  ENTRY
    size := dsize(o2)
    lo := newdesc(MREG, size)
    setreg(lo, related(dreg(o1), RLOHALF))
    hi := newdesc(MREG, size)
    setreg(hi, related(dreg(o1), RHIHALF))
    gen2(ITEST, size, o2, NIL)
    gen2(IJR, SNONE, #dccmi, #dimm2)
    gen2(IDIV, size, o1, o2)
    IF nodesub(p) = ZDIV THEN
      IF size = SLONG THEN
        gen2(IJR, SNONE, #dcctrue, #dimm6)
      ELSE
        gen2(IJR, SNONE, #dcctrue, #dimm4)
      FI
      gen2(ICP, size, lo, o2)
      IF size = SLONG THEN
        gen2(IJR, SNONE, #dccult, #dimm2)
      ELSE
        gen2(IJR, SNONE, #dccult, #dimm1)
      FI
      gen2(IADD, size, hi, #dimm1)
      gen2(ILD, size, lo, hi)
    ELSE
      gen2(IJR, SNONE, #dcctrue, #dimm4)
      gen2(ICP, size, lo, o2)
      gen2(IJR, SNONE, #dccult, #dimm1)
      gen2(ISUB, size, lo, o2)
      gen2(ILD, size, hi, lo)
    FI
    freedesc(lo)
    freedesc(hi)
  END udivide

  divspecs PROCEDURE (p PNODE, s PSPEC) RETURNS (s1 PSPEC, s2 PSPEC)
  LOCAL
    size BYTE
    dsize BYTE
    byter BYTE
  ENTRY
    size := nodesize(p)
    IF size = SBYTE THEN
      byter := 1
      dsize := SLONG
    ELSE
      byter := sbyter(s)
      dsize := doubled(size)
    FI
    s1 := newspec(WREG, size, larger(size, dsize), byter, snot0(s))
    IF size = SBYTE THEN
      s2 := newspec(WREG, SBYTE, SWORD, 1, 0)
    ELSE
      IF nodesign(p) = 0 THEN
        s2 := newspec(WREG, size, SNONE, 0, 0)
      ELSE
        s2 := newspec(WSRC, size, SNONE, 0, 0)
      FI
    FI
    s1, s2 := orderspec(p, s1, s2)
  END divspecs

  divnum PROCEDURE (p PNODE) RETURNS (r PNODE)
  ENTRY
    IF nodefirst(p) = 1 THEN
      r := son(p, 1)
    ELSE
      r := son(p, 0)
    FI
  END divnum

GLOBAL

  divide PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    s2 PSPEC
    o2 PDESC
    size BYTE
    v INTEGER
    q PNODE
  ENTRY
    s1, s2 := divspecs(p, s)
    pushregs
    r := eval(son(p, 0), s1)
    popregs
    pushregs
    r := divfirst(r, s1, p)
    o2 := eval(son(p, 1), s2)
    popregs
    r, s1, o2, s2 := order4(p, r, s1, o2, s2)
    pushregs
    usedesc(o2)
    r := dividend(r, s1, p)
    popregs
    usedesc(r)
    o2 := coerce(o2, s2)
    divisor(o2, nodesign(p))
    size := nodesize(p)
    IF nodesign(p) = 1 THEN
      IF size = SBYTE THEN size := SWORD FI
      gen2(IDIV, size, r, o2)
    ELSE
      q := divnum(p)
      IF nodeop(q) = ZLDC THEN
        IF nodesize(p)
        CASE SBYTE THEN
          v := 1
        CASE SWORD THEN
          v := INTEGER nodeval(q)
        CASE SLONG THEN
          v := 1
        FI
        IF v >= 0 THEN
          IF size = SBYTE THEN size := SWORD FI
          gen2(IDIV, size, r, o2)
        ELSE
          udivide(r, o2, p)
        FI
      ELSE
        udivide(r, o2, p)
      FI
    FI
    divres(r, p)
    freespec(s1)
    freespec(s2)
    freedesc(o2)
  END divide

END multiply
