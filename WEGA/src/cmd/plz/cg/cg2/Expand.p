! Expand.p: /usr/lib/plzcg2 0xc22a..0xcece (PLZ/SYS), its data 0x97bc..0x99a8: operators without code of their own as
  others !

expand MODULE

CONSTANT
  SBYTE := 1
  TDATA := 2
  SWORD := 3
  TEXT := 3
  ZLDFLD := 3
  TFRAME := 4
  ZLDX := 4
  ZST := 5
  SLONG := 7
  ZSTFLD := 7
  ZSTX := 8
  ZIXA := %0A
  ZCLRM := %0B
  ZINCM := %0C
  ZDECM := %0D
  ZINC := %11
  ZJM := %1F
  ZJMV := %20
  ZMOV := %21
  ZLDM := %22
  ZSTM := %23
  ZEQ := %24
  ZNE := %29
  ZDEC := %3B

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  clearops PROCEDURE
  pushval PROCEDURE (PNODE)
  newnode PROCEDURE (BYTE WORD WORD) RETURNS (PNODE)
  nodeop PROCEDURE (PNODE) RETURNS (BYTE)
  nodesub PROCEDURE (PNODE) RETURNS (BYTE)
  nodesize PROCEDURE (PNODE) RETURNS (BYTE)
  nodetag PROCEDURE (PNODE) RETURNS (BYTE)
  nodefirst PROCEDURE (PNODE) RETURNS (BYTE)
  nodeval PROCEDURE (PNODE) RETURNS (WORD)
  nodeval2 PROCEDURE (PNODE) RETURNS (WORD)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  setsub PROCEDURE (PNODE BYTE)
  setson PROCEDURE (PNODE BYTE PNODE)
  revcmp1 ARRAY [10 BYTE]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Expand.p%T1.1 11/05/81 12:10:56 - 87wega3.2c.%00'

INTERNAL

  expand1 PROCEDURE (p PNODE) RETURNS (r PNODE)
  LOCAL
    k BYTE
    q PNODE
  ENTRY
    IF nodeop(p)
    CASE ZIXA THEN
      pushval(son(p, 0))
      pushval(son(p, 1))
      q := newnode(0, nodeval(p), 0)
      q := newnode(%60, 0, 0)
      r := newnode(%98, 0, 0)
    CASE ZLDFLD THEN
      pushval(son(p, 0))
      q := newnode(0, nodeval(p), 0)
      q := newnode(%98, 0, 0)
      IF nodesize(p)
      CASE SWORD THEN
        k := %0C
      CASE SBYTE THEN
        k := %0D
      FI
      r := newnode(k, 0, 0)
    CASE ZSTFLD THEN
      pushval(son(p, 0))
      pushval(son(p, 1))
      q := newnode(0, nodeval(p), 0)
      q := newnode(%98, 0, 0)
      IF nodesize(p)
      CASE SWORD THEN
        k := %1C
      CASE SBYTE THEN
        k := %1D
      FI
      r := newnode(k, 0, 0)
    CASE ZLDX THEN
      pushval(son(p, 0))
      pushval(son(p, 1))
      IF nodesize(p) = SWORD THEN q := newnode(%99, 1, 0) FI
      q := newnode(%98, 0, 0)
      IF nodesize(p)
      CASE SWORD THEN
        k := %0C
      CASE SBYTE THEN
        k := %0D
      FI
      r := newnode(k, 0, 0)
    CASE ZSTX THEN
      pushval(son(p, 0))
      pushval(son(p, 1))
      pushval(son(p, 2))
      IF nodesize(p) = SWORD THEN q := newnode(%99, 1, 0) FI
      q := newnode(%98, 0, 0)
      IF nodesize(p)
      CASE SWORD THEN
        k := %1C
      CASE SBYTE THEN
        k := %1D
      FI
      r := newnode(k, 0, 0)
    CASE ZST THEN
      pushval(son(p, 0))
      IF nodetag(p)
      CASE TDATA THEN
        k := %23
      CASE TEXT THEN
        k := %24
      CASE TFRAME THEN
        k := %25
      FI
      q := newnode(k, nodeval(p), 0)
      IF nodesize(p)
      CASE SWORD THEN
        k := %1C
      CASE SBYTE THEN
        k := %1D
      CASE SLONG THEN
        k := %1E
      FI
      r := newnode(k, 0, 0)
    CASE ZINC THEN
      pushval(son(p, 0))
      IF nodesub(p)
      CASE ZINC THEN
        q := newnode(0, nodeval(p) + 0, 0)
      CASE ZDEC THEN
        q := newnode(0, 0 - nodeval(p), 0)
      FI
      r := newnode(%A8, 0, 0)
    FI
    clearops
  END expand1

  expand2 PROCEDURE (p PNODE) RETURNS (r PNODE)
  LOCAL
    k BYTE
    q PNODE
  ENTRY
    IF nodeop(p)
    CASE ZINCM THEN
      q := newnode(0, 1, 0)
      IF nodetag(p)
      CASE TDATA THEN
        k := %23
      CASE TEXT THEN
        k := %24
      CASE TFRAME THEN
        k := %25
      FI
      q := newnode(k, nodeval(p), 0)
      IF nodesize(p)
      CASE SWORD THEN
        k := %39
      CASE SBYTE THEN
        k := %3A
      FI
      r := newnode(k, 0, 0)
    CASE ZDECM THEN
      q := newnode(0, 1, 0)
      IF nodetag(p)
      CASE TDATA THEN
        k := %23
      CASE TEXT THEN
        k := %24
      CASE TFRAME THEN
        k := %25
      FI
      q := newnode(k, nodeval(p), 0)
      IF nodesize(p)
      CASE SWORD THEN
        k := %3B
      CASE SBYTE THEN
        k := %3C
      FI
      r := newnode(k, 0, 0)
    CASE ZCLRM THEN
      q := newnode(0, 0, 0)
      IF nodetag(p)
      CASE TDATA THEN
        k := %23
      CASE TEXT THEN
        k := %24
      CASE TFRAME THEN
        k := %25
      FI
      q := newnode(k, nodeval(p), 0)
      IF nodesize(p)
      CASE SWORD THEN
        k := %1C
      CASE SBYTE THEN
        k := %1D
      FI
      r := newnode(k, 0, 0)
    FI
    clearops
  END expand2

  ! ZLDM, ZSTM, ZMOV of 1, 2 or 4 bytes: simple loads and stores. !
  expand3 PROCEDURE (p PNODE) RETURNS (r PNODE)
  LOCAL
    k BYTE
    q PNODE
  ENTRY
    IF nodeop(p)
    CASE ZLDM THEN
      pushval(son(p, 0))
      IF nodeval(p)
      CASE 1 THEN
        k := %0D
      CASE 2 THEN
        k := %0C
      CASE 4 THEN
        k := %0E
      FI
      r := newnode(k, 0, 0)
    CASE ZSTM THEN
      pushval(son(p, 0))
      pushval(son(p, 1))
      IF nodeval(p)
      CASE 1 THEN
        k := %1D
      CASE 2 THEN
        k := %1C
      CASE 4 THEN
        k := %1E
      FI
      r := newnode(k, 0, 0)
    CASE ZMOV THEN
      pushval(son(p, 0))
      IF nodeval(p)
      CASE 1 THEN
        k := %0D
      CASE 2 THEN
        k := %0C
      CASE 4 THEN
        k := %0E
      FI
      q := newnode(k, 0, 0)
      pushval(son(p, 1))
      IF nodeval(p)
      CASE 1 THEN
        k := %1D
      CASE 2 THEN
        k := %1C
      CASE 4 THEN
        k := %1E
      FI
      r := newnode(k, 0, 0)
    FI
    clearops
  END expand3

  expand4 PROCEDURE (p PNODE) RETURNS (r PNODE)
  LOCAL
    k BYTE
    q PNODE
  ENTRY
    IF nodeop(p)
    CASE ZJMV THEN
      pushval(son(p, 0))
      pushval(son(p, 1))
      IF nodesub(p)
      CASE ZEQ THEN
        IF nodeval2(p)
        CASE 1 THEN
          k := %9D
        CASE 2 THEN
          k := %9E
        CASE 4 THEN
          k := %9F
        FI
      CASE ZNE THEN
        IF nodeval2(p)
        CASE 1 THEN
          k := %A0
        CASE 2 THEN
          k := %A1
        CASE 4 THEN
          k := %A2
        ELSE
        FI
      FI
      r := newnode(k, nodeval(p), 0)
    CASE ZJM THEN
      pushval(son(p, 0))
      IF nodeval2(p)
      CASE 1 THEN
        k := %0D
      CASE 2 THEN
        k := %0C
      CASE 4 THEN
        k := %0E
      FI
      q := newnode(k, 0, 0)
      pushval(son(p, 1))
      q := newnode(k, 0, 0)
      IF nodesub(p)
      CASE ZEQ THEN
        IF nodeval2(p)
        CASE 1 THEN
          k := %9D
        CASE 2 THEN
          k := %9E
        CASE 4 THEN
          k := %9F
        FI
      CASE ZNE THEN
        IF nodeval2(p)
        CASE 1 THEN
          k := %A0
        CASE 2 THEN
          k := %A1
        CASE 4 THEN
          k := %A2
        ELSE
        FI
      FI
      r := newnode(k, nodeval(p), 0)
    FI
    clearops
  END expand4

GLOBAL

  expand PROCEDURE (p PNODE) RETURNS (r PNODE)
  LOCAL
    k BYTE
    u1 WORD
  ENTRY
    k := 0
    DO
      IF son(p, k) = NIL THEN EXIT FI
      setson(p, k, expand(son(p, k)))
      k += 1
    OD
    IF nodeop(p)
    CASE ZLDFLD ZLDX ZST ZSTFLD ZSTX ZIXA ZINC THEN
      r := expand1(p)
    CASE ZCLRM ZINCM ZDECM THEN
      r := expand2(p)
    CASE ZLDM ZSTM ZMOV THEN
      IF nodeval(p)
      CASE 1 2 4 THEN
        r := expand3(p)
      ELSE
        r := p
      FI
    CASE ZJM ZJMV THEN
      IF nodeval2(p)
      CASE 1 2 4 THEN
        r := expand4(p)
      ELSE
        r := p
      FI
    ELSE
      r := p
    FI
  END expand

  order4 PROCEDURE (p PNODE, o1 PDESC, s1 PSPEC, o2 PDESC, s2 PSPEC) RETURNS (r1 PDESC, t1 PSPEC, r2 PDESC, t2 PSPEC)
  ENTRY
    IF nodefirst(p) = 1 THEN
      r1 := o1
      r2 := o2
      t1 := s1
      t2 := s2
    ELSE
      r1 := o2
      r2 := o1
      t1 := s2
      t2 := s1
    FI
  END order4

  orderspec PROCEDURE (p PNODE, s1 PSPEC, s2 PSPEC) RETURNS (t1 PSPEC, t2 PSPEC)
  ENTRY
    IF nodefirst(p) = 1 THEN
      t1 := s1
      t2 := s2
    ELSE
      t1 := s2
      t2 := s1
    FI
  END orderspec

  orderdesc PROCEDURE (p PNODE, o1 PDESC, o2 PDESC) RETURNS (r1 PDESC, r2 PDESC)
  ENTRY
    IF nodefirst(p) = 1 THEN
      r1 := o1
      r2 := o2
    ELSE
      r1 := o2
      r2 := o1
    FI
  END orderdesc

  orderspc2 PROCEDURE (p PNODE, s1 PSPEC, s2 PSPEC) RETURNS (t1 PSPEC, t2 PSPEC)
  ENTRY
    IF nodefirst(p) = 1 THEN
      t1 := s1
      t2 := s2
    ELSE
      t1 := s2
      t2 := s1
    FI
  END orderspc2

INTERNAL

  revcomp1 PROCEDURE (p PNODE)
  LOCAL
    op BYTE
  ENTRY
    op := nodesub(p)
    op := revcmp1[op - %24]
    setsub(p, op)
  END revcomp1

  swapson1 PROCEDURE (p PNODE)
  LOCAL
    q PNODE
  ENTRY
    q := son(p, 0)
    setson(p, 0, son(p, 1))
    setson(p, 1, q)
  END swapson1

END expand
