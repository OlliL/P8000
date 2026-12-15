! Order.p: /usr/lib/plzcg2 0xd43c..0xd820 (PLZ/SYS), its data 0x9a2a..0x9ae2: the side that comes first !

order MODULE

CONSTANT
  ZLDC := 0
  ZLD := 1
  ZLDI := 2
  ZSTI := 6
  ZLDA := 9
  ZIAS := %0E
  ZBIN := %0F
  ZUOP := %10
  ZINC := %11
  ZCNV := %12
  ZCJP := %13
  ZJMP := %14
  ZSJP := %15
  ZCALL := %16
  ZMST := %17
  ZENT := %18
  ZRET := %19
  ZNOP := %1A
  ZSHIFT := %1B
  ZLABEL := %1C
  ZCASE := %1D
  ZRTNTYP := %1E
  ZJM := %1F
  ZJMV := %20
  ZMOV := %21
  ZLDM := %22
  ZSTM := %23
  ZDISP := %2E
  ZSUB := %31
  ZDIV := %33
  ZMOD := %34
  ZKCUF := %4E

TYPE
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  revcomp PROCEDURE (PNODE)
  swapsons PROCEDURE (PNODE)
  nodeop PROCEDURE (PNODE) RETURNS (BYTE)
  nodesub PROCEDURE (PNODE) RETURNS (BYTE)
  nodefirst PROCEDURE (PNODE) RETURNS (BYTE)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  setfirst PROCEDURE (PNODE BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Order.p%T1.1 11/05/81 12:16:01 - 87wega3.2c.%00'

GLOBAL
  revcmp2 ARRAY [* BYTE] := '$&%%(%Q)+*-,'  ! the comparison with its sides exchanged !

GLOBAL

  ! cost: 0 constant, 1 variable, 2 operator, 3 call; the dearer side first. !
  order PROCEDURE (p PNODE) RETURNS (cost BYTE)
  LOCAL
    k BYTE
    q PNODE
    c1 BYTE
    c2 BYTE
    swapped BYTE
  ENTRY
    IF nodeop(p)
    CASE ZLDC ZLDA THEN
      cost := 0
    CASE ZLD THEN
      cost := 1
    CASE ZUOP ZINC ZCNV ZSHIFT ZSJP ZKCUF THEN
      cost := order(son(p, 0))
      IF cost <> 3 THEN cost := 2 FI
    CASE ZBIN THEN
      c1 := order(son(p, 0))
      c2 := order(son(p, 1))
      IF c2 = 3 ORIF c1 < c2 THEN
        swapped := 1
        cost := c2
        c2 := c1
        c1 := cost
        swapsons(p)
      ELSE
        swapped := 0
        cost := c1
      FI
      IF cost <> 3 THEN cost := 2 FI
      IF nodesub(p)
      CASE ZSUB ZDIV ZMOD ZDISP THEN
        IF swapped = 1 THEN
          setfirst(p, 0)
        ELSE
          setfirst(p, 1)
        FI
      ELSE
        IF c2 = 3 THEN
          setfirst(p, 0)
        ELSE
          setfirst(p, 1)
        FI
      FI
    CASE ZCJP THEN
      c1 := order(son(p, 0))
      c2 := order(son(p, 1))
      IF c1 < c2 THEN
        cost := c2
        c2 := c1
        c1 := cost
        swapsons(p)
        revcomp(p)
      ELSE
        cost := c1
      FI
      IF c2 = 3 THEN
        setfirst(p, 0)
        revcomp(p)
      ELSE
        setfirst(p, 1)
      FI
      cost := %FF
    CASE ZLDI ZLDM THEN
      cost := order(son(p, 0))
      IF cost
      CASE 0 THEN
        cost := 1
      CASE 1 THEN
        cost := 2
      FI
    CASE ZSTI ZIAS THEN
      c1 := order(son(p, 0))
      c2 := order(son(p, 1))
      IF c1 < c2 THEN
        swapsons(p)
        IF nodefirst(p)
        CASE 1 THEN
          setfirst(p, 0)
        CASE 0 %FF THEN
          setfirst(p, 1)
        FI
      ELSE
        IF nodefirst(p) = %FF THEN setfirst(p, 0) FI
      FI
      cost := 3
    CASE ZCALL ZRTNTYP THEN
      k := 0
      DO
        q := son(p, k)
        IF q = NIL THEN EXIT FI
        cost := order(q)
        k += 1
      OD
      cost := 3
    CASE ZJMP ZMST ZENT ZRET ZNOP ZLABEL ZCASE THEN
      cost := %FF
    CASE ZJMV ZJM THEN
      c1 := order(son(p, 0))
      c2 := order(son(p, 1))
      IF c1 < c2 THEN swapsons(p) FI
      cost := %FF
    CASE ZMOV THEN
      c1 := order(son(p, 0))
      c2 := order(son(p, 1))
      IF c1 < c2 THEN
        swapsons(p)
        setfirst(p, 1)
      ELSE
        setfirst(p, 0)
      FI
      cost := %FF
    CASE ZSTM THEN
      c1 := order(son(p, 0))
      c2 := order(son(p, 1))
      IF c1 < c2 THEN
        swapsons(p)
        setfirst(p, 1)
      ELSE
        setfirst(p, 0)
      FI
      cost := %FF
    FI
  END order

END order
