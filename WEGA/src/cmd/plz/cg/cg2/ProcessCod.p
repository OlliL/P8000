! ProcessCod.p: /usr/lib/plzcg2 0xd820..0xd96e (PLZ/SYS), its data 0x9ae2..0x9b1e: the second pass: tree by tree from
  the Z code to the temporary file !

processcod MODULE

CONSTANT
  LUTTY := 2
  SVOID := %FF

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  putch PROCEDURE (BYTE BYTE)
  resetmem PROCEDURE
  checkesc PROCEDURE
  putend PROCEDURE
  putstart PROCEDURE
  initconst PROCEDURE
  initdesc PROCEDURE
  dumptree PROCEDURE (PNODE)
  eval PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  clearops PROCEDURE
  readtree PROCEDURE RETURNS (PNODE BYTE BYTE)
  setshort PROCEDURE
  outparams PROCEDURE (PNODE) RETURNS (WORD WORD)
  retype PROCEDURE (PNODE BYTE)
  expand PROCEDURE (PNODE) RETURNS (PNODE)
  optimize PROCEDURE (PNODE) RETURNS (PNODE)
  order PROCEDURE (PNODE) RETURNS (BYTE)
  pushregs PROCEDURE
  popregs PROCEDURE
  initregs PROCEDURE
  initnotes PROCEDURE
  initspec PROCEDURE
  initdepth PROCEDURE
  putstmt PROCEDURE (WORD)
  initstmt PROCEDURE
  initzc PROCEDURE
  zcpos PROCEDURE RETURNS (WORD)
  opttree BYTE
  optverb BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ProcessCod.p%T1.1 11/05/81 12:17:07 - 87wega3.2c.%00'

GLOBAL
  outlen WORD
  nout WORD
  newcall BYTE

GLOBAL

  pass2 PROCEDURE
  LOCAL
    p PNODE
    q PNODE
    cost BYTE
    o PDESC
    parms BYTE
    last BYTE
  ENTRY
    clearops
    initzc
    putstart
    initdepth
    initregs
    initnotes
    initspec
    initdesc
    initconst
    initstmt
    parms := 0
    last := 0
    setshort
    DO
      checkesc
      IF parms = 0 THEN putstmt(zcpos) FI
      p, parms, last := readtree
      IF last = 1 THEN EXIT FI
      IF parms <> 1 THEN
        IF opttree = 1 THEN dumptree(p) FI
        q := expand(p)
        IF q <> NIL THEN p := q FI
        IF opttree = 1 THEN dumptree(p) FI
        retype(p, SVOID)
        IF opttree = 1 THEN dumptree(p) FI
        p := optimize(p)
        IF opttree = 1 THEN dumptree(p) FI
        cost := order(p)
        IF opttree = 1 THEN dumptree(p) FI
        newcall := 1
        outlen, nout := outparams(p)
        pushregs
        o := eval(p, NIL)
        popregs
        IF optverb = 1 THEN putch(LUTTY, '+') FI
        resetmem
      FI
    OD
    putend
  END pass2

END processcod
