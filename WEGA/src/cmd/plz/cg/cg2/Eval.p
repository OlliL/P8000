! Eval.p: /usr/lib/plzcg2 0x6ec8..0x71d8 (PLZ/SYS), its data 0x6eb6..0x6f4e: the code of a tree !

eval MODULE

CONSTANT
  ZLDC := 0
  ZLD := 1
  ZLDI := 2
  ZSTI := 6
  ZLDA := 9
  ZIAS := %0E
  ZBIN := %0F
  ZUOP := %10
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
  ZMUL := %32
  ZDIV := %33
  ZMOD := %34
  ZKCUF := %4E

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  fatal PROCEDURE (BYTE)
  binary PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  uneg PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  unary PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  casetab PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  casejump PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  displace PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  dumpnode PROCEDURE (PNODE BYTE)
  condjump PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  jump PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  label PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  literal PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  variable PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  indirect PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  address PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  assign PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  addassign PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  cmpstack PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  cmpblock PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  moveblock PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  pushblock PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  popblock PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  multiply PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  divide PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  convert PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  enter PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  leave PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  call PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  marker PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  shift PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  nodeop PROCEDURE (PNODE) RETURNS (BYTE)
  nodesub PROCEDURE (PNODE) RETURNS (BYTE)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Eval.p%T1.1 11/05/81 12:10:39 - 87wega3.2c.%00'

INTERNAL

  dumpsons PROCEDURE (p PNODE, n BYTE)
  LOCAL
    k BYTE
    q PNODE
  ENTRY
    dumpnode(p, n)
    k := 0
    DO
      q := son(p, k)
      IF q = NIL THEN EXIT FI
      dumpsons(q, n + 1)
      k += 1
    OD
  END dumpsons

GLOBAL

  dumptree PROCEDURE (p PNODE)
  ENTRY
    dumpsons(p, 0)
  END dumptree

  ! The code of the tree p; s: how its value is wanted. !
  eval PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  ENTRY
    IF nodeop(p)
    CASE ZLDC THEN
      r := literal(p, s)
    CASE ZLD THEN
      r := variable(p, s)
    CASE ZLDI THEN
      r := indirect(p, s)
    CASE ZLDA THEN
      r := address(p, s)
    CASE ZSTI THEN
      r := assign(p, s)
    CASE ZSHIFT THEN
      r := shift(p, s)
    CASE ZBIN THEN
      IF nodesub(p)
      CASE ZMUL THEN
        r := multiply(p, s)
      CASE ZDIV ZMOD THEN
        r := divide(p, s)
      CASE ZDISP THEN
        r := displace(p, s)
      ELSE
        r := binary(p, s)
      FI
    CASE ZUOP THEN
      IF nodesub(p)
      CASE ZKCUF THEN
        r := uneg(p, s)
      ELSE
        r := unary(p, s)
      FI
    CASE ZCNV THEN
      r := convert(p, s)
    CASE ZCJP THEN
      r := condjump(p, s)
    CASE ZJMP THEN
      r := jump(p, s)
    CASE ZCALL THEN
      r := call(p, s)
    CASE ZMST THEN
      r := marker(p, s)
    CASE ZENT THEN
      r := enter(p, s)
    CASE ZRET THEN
      r := leave(p, s)
    CASE ZLABEL THEN
      r := label(p, s)
    CASE ZNOP THEN
    CASE ZRTNTYP THEN
      r := eval(son(p, 0), s)
    CASE ZSJP THEN
      r := casejump(p, s)
    CASE ZCASE THEN
      r := casetab(p, s)
    CASE ZIAS THEN
      r := addassign(p, s)
    CASE ZJM THEN
      r := cmpblock(p, s)
    CASE ZJMV THEN
      r := cmpstack(p, s)
    CASE ZMOV THEN
      r := moveblock(p, s)
    CASE ZLDM THEN
      r := pushblock(p, s)
    CASE ZSTM THEN
      r := popblock(p, s)
    ELSE
      fatal(85)
    FI
  END eval

END eval
