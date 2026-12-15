! InParm.p: /usr/lib/plzcg2 0xb182..0xb604 (PLZ/SYS), its data 0x8e7c..0x8ed4: the parameters of a call !

inparm MODULE

CONSTANT
  SBYTE := 1
  SWORD := 3
  SLONG := 7
  SQUAD := %0F
  SLCALL := %33
  SVOID := %FF

TYPE
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]
  TMPL ARRAY [7 BYTE]

EXTERNAL
  puttb PROCEDURE (BYTE)
  puttw PROCEDURE (WORD)
  initstkoff PROCEDURE
  takeparm PROCEDURE (WORD BYTE) RETURNS (WORD WORD)
  initparms PROCEDURE
  nodesize PROCEDURE (PNODE) RETURNS (BYTE)
  nodeval PROCEDURE (PNODE) RETURNS (WORD)
  nodeval2 PROCEDURE (PNODE) RETURNS (WORD)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  nodeoff PROCEDURE (PNODE) RETURNS (WORD)
  nodelen PROCEDURE (PNODE) RETURNS (WORD)
  setnreg PROCEDURE (PNODE WORD)
  setnoff PROCEDURE (PNODE WORD)
  setndepth PROCEDURE (PNODE BYTE)
  setnlen PROCEDURE (PNODE WORD)
  segment BYTE
  templates ARRAY [80 TMPL]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]InParm.p%T1.3 04/22/82 11:30:32 - 87wega3.2c.%00'

GLOBAL

  ! The size of an address in three templates: Z8001. !
  setshort PROCEDURE
  ENTRY
    IF segment = 1 THEN
      templates[%23][2] := 7
      templates[%24][2] := 7
      templates[%25][2] := 7
    FI
  END setshort

  ! ADD or SUB of the stack pointer. !
  movesp PROCEDURE (n WORD)
  LOCAL
    op BYTE
  ENTRY
    IF n <> 0 THEN
      IF INTEGER n > 0 THEN op := %23 FI
      IF INTEGER n < 0 THEN
        op := 0
        n := -n
      FI
      puttb(%FF)
      puttb(op)
      puttb(3)
      puttb(2)
      puttb(%0F)
      puttb(1)
      puttb(0)
      puttb(1)
      puttw(n)
    FI
  END movesp

  resreg PROCEDURE (size WORD) RETURNS (reg WORD, len WORD)
  ENTRY
    IF size
    CASE 1 THEN
      reg := 9
      len := 0
    CASE 2 THEN
      reg := %0A
      len := 0
    CASE 4 THEN
      reg := %0C
      len := 0
    CASE 8 THEN
      reg := %0108
      len := 0
    ELSE
      reg := %FFFF
      len := size
      len += len AND 1
    FI
  END resreg

  height PROCEDURE (p PNODE) RETURNS (r BYTE)
  LOCAL
    h BYTE
    h2 BYTE
    k BYTE
    q PNODE
  ENTRY
    h := 0
    k := 0
    DO
      q := son(p, k)
      IF q = NIL THEN EXIT FI
      h2 := height(q)
      IF h2 > h THEN h := h2 FI
      k += 1
    OD
    r := h + 1
  END height

INTERNAL

  placeparm PROCEDURE (p PNODE, k BYTE)
  LOCAL
    reg WORD
    off WORD
    d BYTE
    size WORD
    q PNODE
  ENTRY
    IF k = 0 THEN
      initparms
      initstkoff
    FI
    IF nodesize(p) = SVOID THEN
      setnreg(p, %FFFF)
      setnoff(p, %FFFF)
      setndepth(p, 0)
      setnlen(p, 0)
    ELSE
      IF nodesize(p)
      CASE SBYTE THEN
        size := 1
      CASE SWORD THEN
        size := 2
      CASE SLONG THEN
        size := 4
      CASE SLCALL THEN
        size := 4
      CASE SQUAD THEN
        size := 8
      ELSE
        size := nodeval(p)
      FI
      q := son(p, 0)
      IF q <> NIL ANDIF nodesize(q) = SVOID THEN size := nodeval2(q) FI
      reg, off := takeparm(size, 0)
      setnreg(p, reg)
      setnoff(p, off)
      setnlen(p, size)
      d := height(p)
      setndepth(p, d)
    FI
  END placeparm

  ! By the height of their trees: the deepest first. !
  sortparms PROCEDURE (p PNODE)
  LOCAL
    k BYTE
    j BYTE
    n BYTE
    q PNODE
    q1 PNODE
  ENTRY
    q1 := son(p, 0)
    IF nodesize(q1) = SVOID THEN
      n := p^.nsons - 1
    ELSE
      n := p^.nsons
    FI
    k := 1
    DO
      IF k >= n THEN EXIT FI
      j := k
      DO
        IF j = 0 ORIF p^.sons[j]^.depth >= p^.sons[j - 1]^.depth THEN EXIT FI
        q := p^.sons[j]
        p^.sons[j] := p^.sons[j - 1]
        p^.sons[j - 1] := q
        j -= 1
      OD
      k += 1
    OD
  END sortparms

GLOBAL

  placeparms PROCEDURE (p PNODE) RETURNS (len WORD)
  LOCAL
    k BYTE
    q PNODE
    off WORD
    size WORD
  ENTRY
    k := 0
    off := %FFFF
    DO
      q := son(p, k)
      IF q = NIL THEN EXIT FI
      placeparm(q, k)
      off := nodeoff(q)
      size := nodelen(q)
      k += 1
    OD
    sortparms(p)
    IF off = %FFFF THEN
      len := 0
    ELSE
      len := off + size
      len += len AND 1
    FI
  END placeparms

END inparm
