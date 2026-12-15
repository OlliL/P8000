! Mimic.p: /usr/lib/plzcg2 0x88c0..0x8e68 (PLZ/SYS), its data 0x8572..0x86aa: the stack of the Z code machine, from
  which the trees grow !

mimic MODULE

CONSTANT
  IADD := 0
  SNONE := 0
  WREG := 0
  SBYTE := 1
  WSRC := 2
  SWORD := 3
  WDEST := 3
  SLONG := 7
  IDEC := 8
  IINC := %0B
  ILD := %0E
  ZIAS := %0E
  SMULT := %10
  IST := %20
  ISUB := %23

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]
  STK RECORD [p PNODE kind BYTE len WORD]
  SB RECORD [nsons BYTE act BYTE]

EXTERNAL
  fatal PROCEDURE (BYTE)
  gen2 PROCEDURE (BYTE BYTE PDESC PDESC)
  usedesc PROCEDURE (PDESC)
  regdesc PROCEDURE (PSPEC) RETURNS (PDESC)
  coerce PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  dsize PROCEDURE (PDESC) RETURNS (BYTE)
  freedesc PROCEDURE (PDESC)
  eval PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  setorder PROCEDURE (PNODE)
  isstep PROCEDURE (PDESC) RETURNS (BYTE)
  addmem PROCEDURE (BYTE PDESC PDESC) RETURNS (BYTE)
  order4 PROCEDURE (PNODE PDESC PSPEC PDESC PSPEC) RETURNS (PDESC PSPEC PDESC PSPEC)
  orderspec PROCEDURE (PNODE PSPEC PSPEC) RETURNS (PSPEC PSPEC)
  pushregs PROCEDURE
  popregs PROCEDURE
  newspec PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  freespec PROCEDURE (PSPEC)
  addson PROCEDURE (PNODE PNODE)
  nodeop PROCEDURE (PNODE) RETURNS (BYTE)
  nodesub PROCEDURE (PNODE) RETURNS (BYTE)
  nodesize PROCEDURE (PNODE) RETURNS (BYTE)
  nodeval PROCEDURE (PNODE) RETURNS (WORD)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  adrsize BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Mimic.p%T1.1 11/05/81 12:13:58 - 87wega3.2c.%00'
  opstack ARRAY [21 STK]  ! the trees not used yet: 1 value, 2 with len words behind it, 3 start of a call !
  nopstack WORD
  ! by the operator: the sons it takes (%FF: up to the start of the call), what it puts on the stack !
  arity ARRAY [36 SB] := [[0 1] [0 1] [1 ...] [1 ...] [2 1] [1 4] [2 4] [2 4] [3 4] [0 1] [2 1] [0 ...] [0 ...] [0
      ...] [2 0] [2 1] [1 ...] [1 ...] [1 ...] [2 0] [0 ...] [1 0] [%FF 2] [0 3] [0 ...] [0 ...] [0 5] [1 ...] [0
      ...] [0 ...] [1 ...] [2 0] [2 0] [2 0] [1 ...] [2 4]]

INTERNAL

  addto PROCEDURE (op BYTE, o1 PDESC, o2 PDESC)
  LOCAL
    o PDESC
    s1 PSPEC
    size BYTE
    inst BYTE
  ENTRY
    size := dsize(o2)
    s1 := newspec(WREG, size, SNONE, 0, 0)
    pushregs
    usedesc(o2)
    usedesc(o1)
    o := regdesc(s1)
    popregs
    gen2(ILD, size, o, o1)
    IF op = ZIAS THEN
      inst := IADD
    ELSE
      inst := ISUB
    FI
    gen2(inst, size, o, o2)
    gen2(IST, size, o1, o)
    freedesc(o)
    freespec(s1)
  END addto

GLOBAL

  addassign PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    s2 PSPEC
    o2 PDESC
    inst BYTE
  ENTRY
    setorder(p)
    s1 := newspec(WDEST, adrsize, SNONE, 0, 0)
    s2 := newspec(WSRC, nodesize(p), SNONE, 0, 0)
    s1, s2 := orderspec(p, s1, s2)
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
    IF isstep(o2) = 1 THEN
      IF nodesub(p) = ZIAS THEN
        inst := IINC
      ELSE
        inst := IDEC
      FI
      gen2(inst, dsize(o2), r, o2)
    ELSE
      IF addmem(nodesub(p), r, o2) <> 1 THEN addto(nodesub(p), r, o2) FI
    FI
    freespec(s1)
    freespec(s2)
    freedesc(o2)
    freedesc(r)
    r := NIL
  END addassign

INTERNAL

  popops PROCEDURE (p PNODE, n WORD) RETURNS (len WORD)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      IF nopstack = 0 THEN fatal(26) FI
      addson(p, opstack[nopstack].p)
      IF opstack[nopstack].kind
      CASE 2 THEN
        len := opstack[nopstack].len
      CASE 3 THEN
        fatal(27)
      ELSE
        len := 0
      FI
      nopstack -= 1
      n -= 1
    OD
  END popops

  popcall PROCEDURE (p PNODE) RETURNS (len WORD)
  LOCAL
    k WORD
  ENTRY
    DO
      IF nopstack = 0 THEN
        len := 0
        EXIT
      FI
      k := nopstack
      nopstack -= 1
      addson(p, opstack[k].p)
      IF opstack[k].kind
      CASE 3 THEN
        len := opstack[k].len
        EXIT
      FI
    OD
  END popcall

  pushop PROCEDURE (p PNODE, kind BYTE, len WORD)
  ENTRY
    nopstack += 1
    IF nopstack > %14 THEN fatal(25) FI
    opstack[nopstack].kind := kind
    opstack[nopstack].p := p
    IF kind
    CASE 2 3 THEN
      opstack[nopstack].len := len
    FI
  END pushop

GLOBAL

  isempty PROCEDURE RETURNS (yes BYTE)
  ENTRY
    IF nopstack = 0 THEN
      yes := 1
    ELSE
      yes := 0
    FI
  END isempty

  clearops PROCEDURE
  ENTRY
    nopstack := 0
  END clearops

  pushval PROCEDURE (p PNODE)
  ENTRY
    pushop(p, 1, 0)
  END pushval

  ! The sons of p from the stack, p onto it. !
  link PROCEDURE (p PNODE)
  LOCAL
    len WORD
    n WORD
    l WORD
  ENTRY
    n := WORD arity[nodeop(p)].nsons
    IF n = %FF THEN
      len := popcall(p)
    ELSE
      len := popops(p, n)
    FI
    IF arity[nodeop(p)].act
    CASE 1 THEN
      pushop(p, 1, 0)
    CASE 5 THEN
    CASE 0 THEN
      IF isempty = 0 THEN fatal(28) FI
    CASE 3 THEN
      pushop(p, 3, nodeval(p))
    CASE 4 THEN
      IF nodesize(p)
      CASE SBYTE THEN
        l := 2
      CASE SWORD THEN
        l := 2
      CASE SLONG THEN
        l := 4
      CASE SMULT THEN
        l := (nodeval(p) + 1) AND %FFFE
      FI
      IF len > l THEN pushop(p, 2, len - l) FI
    CASE 2 THEN
      IF len > 0 THEN pushop(p, 2, len) FI
    FI
  END link

END mimic
