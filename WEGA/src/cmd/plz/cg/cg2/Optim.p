! Optim.p: /usr/lib/plzcg2 0xcf7a..0xd43c (PLZ/SYS), its data 0x99de..0x9a2a: multiplication and division by powers of
  2 !

optim MODULE

CONSTANT
  ZBIN := %0F
  ZMUL := %32
  ZDIV := %33
  ZMOD := %34

TYPE
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  clearops PROCEDURE
  pushval PROCEDURE (PNODE)
  isconst PROCEDURE (PNODE) RETURNS (BYTE)
  iszero PROCEDURE (PNODE) RETURNS (BYTE)
  isone PROCEDURE (PNODE) RETURNS (BYTE)
  newnode PROCEDURE (BYTE WORD WORD) RETURNS (PNODE)
  nodeop PROCEDURE (PNODE) RETURNS (BYTE)
  nodesub PROCEDURE (PNODE) RETURNS (BYTE)
  nodesize PROCEDURE (PNODE) RETURNS (BYTE)
  nodesign PROCEDURE (PNODE) RETURNS (BYTE)
  nodeval PROCEDURE (PNODE) RETURNS (WORD)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  setsub PROCEDURE (PNODE BYTE)
  setnsize PROCEDURE (PNODE BYTE)
  setnval PROCEDURE (PNODE WORD)
  setson PROCEDURE (PNODE BYTE PNODE)
  revcmp2 ARRAY [10 BYTE]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Optim.p%T1.1 11/05/81 12:15:46 - 87wega3.2c.%00'

GLOBAL
  revcmp1 ARRAY [* BYTE] := '$&%%(%Q)+*-,'

INTERNAL

  istwo PROCEDURE (p PNODE) RETURNS (yes BYTE)
  ENTRY
    IF isconst(p) = 1 ANDIF nodeval(p) = 2 THEN
      yes := 1
    ELSE
      yes := 0
    FI
  END istwo

  ispower PROCEDURE (p PNODE) RETURNS (yes BYTE, n BYTE)
  LOCAL
    v WORD
  ENTRY
    yes := 0
    IF isconst(p) <> 0 ANDIF nodeval(p) >= 2 THEN
      v := nodeval(p)
      n := 0
      DO
        IF v AND 1 <> 0 THEN
          IF v / 2 <> 0 THEN EXIT FI
          yes := 1
          EXIT
        FI
        n += 1
        v := v / 2
      OD
    FI
  END ispower

  power PROCEDURE (n BYTE) RETURNS (r WORD)
  ENTRY
    r := 1
    DO
      IF n = 0 THEN EXIT FI
      r += r
      n -= 1
    OD
  END power

  optmul PROCEDURE (p PNODE) RETURNS (r PNODE)
  LOCAL
    q PNODE
    yes BYTE
    n BYTE
    k BYTE
  ENTRY
    q := son(p, 1)
    IF iszero(q) = 1 THEN
      r := q
    ELSE
      IF isone(q) = 1 THEN
        r := son(p, 0)
      ELSE
        yes, n := ispower(q)
        IF yes = 1 THEN
          pushval(son(p, 0))
          IF nodesign(p) = 1 THEN
            k := %99
          ELSE
            k := %9B
          FI
          r := newnode(k, WORD n, 0)
          clearops
          setnsize(r, nodesize(p))
        ELSE
          r := p
        FI
      FI
    FI
  END optmul

  optdiv PROCEDURE (p PNODE) RETURNS (r PNODE)
  LOCAL
    q PNODE
    yes BYTE
    n BYTE
    k BYTE
  ENTRY
    q := son(p, 1)
    IF isone(q) = 1 THEN
      r := son(p, 0)
    ELSE
      yes, n := ispower(q)
      IF yes = 1 THEN
        pushval(son(p, 0))
        IF nodesign(p) = 1 THEN
          k := %9A
        ELSE
          k := %9C
        FI
        r := newnode(k, WORD n, 0)
        clearops
        setnsize(r, nodesize(p))
      ELSE
        r := p
      FI
    FI
  END optdiv

  optmod PROCEDURE (p PNODE) RETURNS (r PNODE)
  LOCAL
    q PNODE
    yes BYTE
    n BYTE
  ENTRY
    q := son(p, 1)
    yes, n := ispower(q)
    IF yes = 1 THEN
      pushval(son(p, 0))
      pushval(son(p, 1))
      setnval(son(p, 1), power(n) - 1)
      r := newnode(%6C, 0, 0)
      clearops
      setnsize(r, nodesize(p))
    ELSE
      r := p
    FI
  END optmod

GLOBAL

  optimize PROCEDURE (p PNODE) RETURNS (r PNODE)
  LOCAL
    k BYTE
  ENTRY
    k := 0
    DO
      IF son(p, k) = NIL THEN EXIT FI
      setson(p, k, optimize(son(p, k)))
      k += 1
    OD
    r := p
    IF nodeop(p)
    CASE ZBIN THEN
      IF nodesub(p)
      CASE ZMUL THEN
        r := optmul(p)
      CASE ZDIV THEN
        r := optdiv(p)
      CASE ZMOD THEN
        IF nodesign(p) = 0 THEN r := optmod(p) FI
      ELSE
      FI
    FI
  END optimize

  revcomp PROCEDURE (p PNODE)
  LOCAL
    op BYTE
  ENTRY
    op := nodesub(p)
    op := revcmp2[op - %24]
    setsub(p, op)
  END revcomp

  swapsons PROCEDURE (p PNODE)
  LOCAL
    q PNODE
  ENTRY
    q := son(p, 0)
    setson(p, 0, son(p, 1))
    setson(p, 1, q)
  END swapsons

END optim
