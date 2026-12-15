! Shift.p: /usr/lib/plzcg2 0xeb92..0xed52 (PLZ/SYS), its data 0x9e60..0x9ea0: shifts; a value that is in a register
  already !

shift MODULE

CONSTANT
  WREG := 0
  MREG := 2
  ISLA := %1C
  ISLL := %1D
  ISRA := %1E
  ISRL := %1F
  ZSLA := %4F
  ZSRA := %50
  ZSLL := %51
  ZSRL := %52

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]
  PRN ^RN
  RN RECORD [reg WORD tag BYTE off WORD next PRN]

EXTERNAL
  gen2 PROCEDURE (BYTE BYTE PDESC PDESC)
  coerce PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  dsize PROCEDURE (PDESC) RETURNS (BYTE)
  dtag PROCEDURE (PDESC) RETURNS (BYTE)
  doff PROCEDURE (PDESC) RETURNS (WORD)
  setsize PROCEDURE (PDESC BYTE)
  setreg PROCEDURE (PDESC WORD)
  setval PROCEDURE (PDESC WORD)
  newdesc PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  freedesc PROCEDURE (PDESC)
  eval PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  pushregs PROCEDURE
  popregs PROCEDURE
  isvar PROCEDURE (PDESC) RETURNS (BYTE)
  newspec PROCEDURE (BYTE BYTE BYTE BYTE BYTE) RETURNS (PSPEC)
  freespec PROCEDURE (PSPEC)
  smin PROCEDURE (PSPEC) RETURNS (BYTE)
  sbyter PROCEDURE (PSPEC) RETURNS (BYTE)
  snot0 PROCEDURE (PSPEC) RETURNS (BYTE)
  nodesub PROCEDURE (PNODE) RETURNS (BYTE)
  nodesize PROCEDURE (PNODE) RETURNS (BYTE)
  nodeval PROCEDURE (PNODE) RETURNS (WORD)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  dconst DESC
  notes RN

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Shift.p%T1.1 11/05/81 12:19:17 - 87wega3.2c.%00'

GLOBAL

  notedreg PROCEDURE (o PDESC) RETURNS (r PDESC)
  LOCAL
    n PRN
  ENTRY
    r := o
    IF isvar(o) <> 0 THEN
      n := notes.next
      DO
        IF n = NIL THEN EXIT FI
        IF dtag(o) = n^.tag ANDIF doff(o) = n^.off THEN
          r := newdesc(MREG, dsize(o))
          setreg(r, n^.reg)
          freedesc(o)
          EXIT
        FI
        n := n^.next
      OD
    FI
  END notedreg

  shift PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    size BYTE
    op BYTE
  ENTRY
    size := nodesize(p)
    s1 := newspec(WREG, size, smin(s), sbyter(s), snot0(s))
    pushregs
    r := eval(son(p, 0), s1)
    popregs
    r := coerce(r, s1)
    setsize(#dconst, size)
    setval(#dconst, nodeval(p))
    IF nodesub(p)
    CASE ZSLA THEN
      op := ISLA
    CASE ZSRA THEN
      op := ISRA
    CASE ZSLL THEN
      op := ISLL
    CASE ZSRL THEN
      op := ISRL
    FI
    gen2(op, size, r, #dconst)
    freespec(s1)
  END shift

END shift
