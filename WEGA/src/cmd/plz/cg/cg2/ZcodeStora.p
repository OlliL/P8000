! ZcodeStora.p: /usr/lib/plzcg2 0xf4d2..0xfbbc (PLZ/SYS), its data 0xa2a6..0xa2dc: the nodes of the trees !

zcodestora MODULE

TYPE
  PB ^BYTE
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]
  TMPL ARRAY [7 BYTE]

EXTERNAL
  alloc PROCEDURE (WORD BYTE) RETURNS (PNODE)
  link PROCEDURE (PNODE)
  templates ARRAY [80 TMPL]
  zleft BYTE
  zcount WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ZcodeStora.p%T1.1 11/05/81 12:35:43 - 87wega3.2c.%00'

GLOBAL

  initzc PROCEDURE
  ENTRY
    zcount := 0
    zleft := 0
  END initzc

  zcpos PROCEDURE RETURNS (r WORD)
  ENTRY
    r := zcount
  END zcpos

  ! From element k of templates; its sons come from the stack. !
  newnode PROCEDURE (k BYTE, val WORD, val2 WORD) RETURNS (p PNODE)
  ENTRY
    p := alloc(0, 7)
    p^.op := templates[k][5]
    p^.sub := templates[k][6]
    p^.size := templates[k][2]
    p^.tag := templates[k][3]
    p^.sign := templates[k][4]
    p^.first := %FF
    p^.val := val
    p^.val2 := val2
    p^.nsons := 0
    p^.off := %FFFF
    p^.flags := 0
    p^.parent := NIL
    link(p)
    p := alloc(WORD p^.nsons * 2 + %16, 0)
  END newnode

  ! The sons stand backwards. !
  addson PROCEDURE (p PNODE, son PNODE)
  ENTRY
    p^.sons[p^.nsons] := son
    son^.parent := p
    p^.nsons += 1
  END addson

  nodeop PROCEDURE (p PNODE) RETURNS (r BYTE)
  ENTRY
    r := p^.op
  END nodeop

  nodesub PROCEDURE (p PNODE) RETURNS (r BYTE)
  ENTRY
    r := p^.sub
  END nodesub

  nodesize PROCEDURE (p PNODE) RETURNS (r BYTE)
  ENTRY
    r := p^.size
  END nodesize

  nodetag PROCEDURE (p PNODE) RETURNS (r BYTE)
  ENTRY
    r := p^.tag
  END nodetag

  nodesign PROCEDURE (p PNODE) RETURNS (r BYTE)
  ENTRY
    r := p^.sign
  END nodesign

  nodefirst PROCEDURE (p PNODE) RETURNS (r BYTE)
  ENTRY
    r := p^.first
  END nodefirst

  nodeval PROCEDURE (p PNODE) RETURNS (r WORD)
  ENTRY
    r := p^.val
  END nodeval

  nodeval2 PROCEDURE (p PNODE) RETURNS (r WORD)
  ENTRY
    r := p^.val2
  END nodeval2

  ! From 0, in the order of the Z code. !
  son PROCEDURE (p PNODE, k BYTE) RETURNS (r PNODE)
  ENTRY
    k := p^.nsons - k - 1
    IF SHORT_INTEGER k < 0 THEN
      r := NIL
    ELSE
      r := p^.sons[k]
    FI
  END son

  nodereg PROCEDURE (p PNODE) RETURNS (r WORD)
  ENTRY
    r := p^.reg
  END nodereg

  nodeoff PROCEDURE (p PNODE) RETURNS (r WORD)
  ENTRY
    r := p^.off
  END nodeoff

  nodedepth PROCEDURE (p PNODE) RETURNS (r BYTE)
  ENTRY
    r := p^.depth
  END nodedepth

  nodelen PROCEDURE (p PNODE) RETURNS (r WORD)
  ENTRY
    r := p^.len
  END nodelen

  nodesons PROCEDURE (p PNODE) RETURNS (r BYTE)
  ENTRY
    r := p^.nsons
  END nodesons

  nodeflags PROCEDURE (p PNODE) RETURNS (r BYTE)
  ENTRY
    r := p^.flags
  END nodeflags

  parent PROCEDURE (p PNODE) RETURNS (r PNODE)
  ENTRY
    r := p^.parent
  END parent

INTERNAL

  setop PROCEDURE (p PB, op BYTE)
  ENTRY
    p^ := op
  END setop

GLOBAL

  setsub PROCEDURE (p PNODE, op BYTE)
  ENTRY
    p^.sub := op
  END setsub

  setnsize PROCEDURE (p PNODE, size BYTE)
  ENTRY
    p^.size := size
  END setnsize

INTERNAL

  setntag PROCEDURE (p PNODE, tag BYTE)
  ENTRY
    p^.tag := tag
  END setntag

  setsign PROCEDURE (p PNODE, sign BYTE)
  ENTRY
    p^.sign := sign
  END setsign

GLOBAL

  setfirst PROCEDURE (p PNODE, first BYTE)
  ENTRY
    p^.first := first
  END setfirst

  setnval PROCEDURE (p PNODE, val WORD)
  ENTRY
    p^.val := val
  END setnval

  setnval2 PROCEDURE (p PNODE, val WORD)
  ENTRY
    p^.val2 := val
  END setnval2

  setson PROCEDURE (p PNODE, k BYTE, q PNODE)
  ENTRY
    k := p^.nsons - k - 1
    IF SHORT_INTEGER k >= 0 THEN p^.sons[k] := q FI
  END setson

  setnreg PROCEDURE (p PNODE, reg WORD)
  ENTRY
    p^.reg := reg
  END setnreg

  setnoff PROCEDURE (p PNODE, off WORD)
  ENTRY
    p^.off := off
  END setnoff

  setndepth PROCEDURE (p PNODE, depth BYTE)
  ENTRY
    p^.depth := depth
  END setndepth

  setnlen PROCEDURE (p PNODE, len WORD)
  ENTRY
    p^.len := len
  END setnlen

  addflag PROCEDURE (p PNODE, flag BYTE)
  ENTRY
    p^.flags := p^.flags OR flag
  END addflag

END zcodestora
