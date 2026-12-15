! Binop.p: /usr/lib/plzcg2 0x3472..0x3bf6 (PLZ/SYS), its data 0x62e6..0x6362: operators with two operands, ABS, NEG,
  NOT !

binop MODULE

CONSTANT
  IADD := 0
  SNONE := 0
  WREG := 0
  IAND := 1
  SBYTE := 1
  IBIT := 2
  MREG := 2
  WSRC := 2
  SWORD := 3
  ICOM := 5
  SLONG := 7
  IJR := %0D
  ILD := %0E
  RLOW := %10
  INEG := %15
  IOR := %17
  ISUB := %23
  IXOR := %25
  RHIHALF := %30
  ZADD := %30
  ZSUB := %31
  ZAND := %35
  ZIOR := %36
  ZXOR := %37
  ZABS := %38
  ZNEG := %39
  ZNOT := %3A
  RLOHALF := %40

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
  coerce PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  dreg PROCEDURE (PDESC) RETURNS (WORD)
  setreg PROCEDURE (PDESC WORD)
  newdesc PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  freedesc PROCEDURE (PDESC)
  eval PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  order4 PROCEDURE (PNODE PDESC PSPEC PDESC PSPEC) RETURNS (PDESC PSPEC PDESC PSPEC)
  orderspec PROCEDURE (PNODE PSPEC PSPEC) RETURNS (PSPEC PSPEC)
  pushregs PROCEDURE
  popregs PROCEDURE
  related PROCEDURE (WORD BYTE) RETURNS (WORD)
  newspec PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  freespec PROCEDURE (PSPEC)
  smin PROCEDURE (PSPEC) RETURNS (BYTE)
  sbyter PROCEDURE (PSPEC) RETURNS (BYTE)
  snot0 PROCEDURE (PSPEC) RETURNS (BYTE)
  nodesub PROCEDURE (PNODE) RETURNS (BYTE)
  nodesize PROCEDURE (PNODE) RETURNS (BYTE)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  adrsize BYTE
  dimm1 DESC
  dimm4 DESC
  dimm7 DESC
  dimm15 DESC
  dcceq DESC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Binop.p%T1.1 11/05/81 12:05:35 - 87wega3.2c.%00'

INTERNAL

  binopinst PROCEDURE (op BYTE) RETURNS (r BYTE)
  ENTRY
    IF op
    CASE ZADD THEN
      r := IADD
    CASE ZSUB THEN
      r := ISUB
    CASE ZAND THEN
      r := IAND
    CASE ZIOR THEN
      r := IOR
    CASE ZXOR THEN
      r := IXOR
    ELSE
      fatal(35)
    FI
  END binopinst

  ! AND, OR, XOR of LONG: in two halves. !
  islogl PROCEDURE (p PNODE) RETURNS (yes BYTE)
  ENTRY
    yes := 0
    IF nodesize(p) = SLONG THEN
      IF nodesub(p)
      CASE ZAND ZIOR ZXOR THEN
        yes := 1
      FI
    FI
  END islogl

  twice PROCEDURE (op BYTE, o1 PDESC, o2 PDESC)
  LOCAL
    p1 PDESC
    p2 PDESC
  ENTRY
    p1 := newdesc(MREG, SWORD)
    p2 := newdesc(MREG, SWORD)
    setreg(p1, related(dreg(o1), RLOHALF))
    setreg(p2, related(dreg(o2), RLOHALF))
    gen2(op, SWORD, p1, p2)
    setreg(p1, related(dreg(o1), RHIHALF))
    setreg(p2, related(dreg(o2), RHIHALF))
    gen2(op, SWORD, p1, p2)
    freedesc(p1)
    freedesc(p2)
  END twice

  binspecs PROCEDURE (p PNODE, s PSPEC) RETURNS (s1 PSPEC, s2 PSPEC)
  ENTRY
    s1 := newspec(WREG, nodesize(p), smin(s), sbyter(s), snot0(s))
    IF islogl(p) = 1 THEN
      s2 := newspec(WREG, nodesize(p), SNONE, 0, 0)
    ELSE
      s2 := newspec(WSRC, nodesize(p), SNONE, 0, 0)
    FI
    s1, s2 := orderspec(p, s1, s2)
  END binspecs

GLOBAL

  binary PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    s2 PSPEC
    o2 PDESC
  ENTRY
    s1, s2 := binspecs(p, s)
    pushregs
    r := eval(son(p, 0), s1)
    popregs
    pushregs
    usedesc(r)
    o2 := eval(son(p, 1), s2)
    popregs
    r, s1, o2, s2 := order4(p, r, s1, o2, s2)
    pushregs
    usedesc(o2)
    r := coerce(r, s1)
    popregs
    pushregs
    usedesc(r)
    o2 := coerce(o2, s2)
    popregs
    IF islogl(p) = 1 THEN
      twice(binopinst(nodesub(p)), r, o2)
    ELSE
      gen2(binopinst(nodesub(p)), nodesize(p), r, o2)
    FI
    freespec(s1)
    freespec(s2)
    freedesc(o2)
  END binary

  ! ZKCUF. !
  uneg PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    reg WORD
  ENTRY
    s1 := newspec(WREG, adrsize, smin(s), 1, snot0(s))
    pushregs
    r := eval(son(p, 0), s1)
    popregs
    r := coerce(r, s1)
    reg := dreg(r)
    reg := related(reg, RHIHALF)
    reg := related(reg, RLOHALF)
    clearreg(reg)
    freespec(s1)
  END uneg

INTERNAL

  uopinst PROCEDURE (op BYTE) RETURNS (r BYTE)
  ENTRY
    IF op
    CASE ZNEG THEN
      r := INEG
    CASE ZNOT THEN
      r := ICOM
    ELSE
      fatal(36)
    FI
  END uopinst

GLOBAL

  unary PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    o2 PDESC
    size BYTE
    op BYTE
  ENTRY
    size := nodesize(p)
    s1 := newspec(WREG, size, smin(s), sbyter(s), snot0(s))
    pushregs
    r := eval(son(p, 0), s1)
    popregs
    r := coerce(r, s1)
    IF size = SLONG THEN
      o2 := newdesc(MREG, SWORD)
      setreg(o2, related(dreg(r), RHIHALF))
    ELSE
      o2 := r
    FI
    op := nodesub(p)
    IF op = ZABS THEN
      IF size
      CASE SBYTE THEN
        gen2(IBIT, SBYTE, o2, #dimm7)
      CASE SWORD SLONG THEN
        gen2(IBIT, SWORD, o2, #dimm15)
      FI
      IF size = SLONG THEN
        gen2(IJR, SNONE, #dcceq, #dimm4)
      ELSE
        gen2(IJR, SNONE, #dcceq, #dimm1)
        op := ZNEG
      FI
    FI
    IF size
    CASE SBYTE SWORD THEN
      gen2(uopinst(op), size, o2, NIL)
    CASE SLONG THEN
      IF op
      CASE ZNOT THEN
        gen2(ICOM, SWORD, o2, NIL)
        setreg(o2, related(dreg(o2), RLOW))
        gen2(ICOM, SWORD, o2, NIL)
        freedesc(o2)
      CASE ZNEG THEN
        pushregs
        usedesc(r)
        freedesc(o2)
        o2 := regdesc(s1)
        clearreg(dreg(o2))
        gen2(ISUB, SLONG, o2, r)
        popregs
        freedesc(r)
        r := o2
      CASE ZABS THEN
        pushregs
        usedesc(r)
        freedesc(o2)
        o2 := regdesc(s1)
        clearreg(dreg(o2))
        gen2(ISUB, SLONG, o2, r)
        gen2(ILD, SLONG, r, o2)
        popregs
        freedesc(o2)
      ELSE
      FI
    FI
    freespec(s1)
  END unary

END binop
