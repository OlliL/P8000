! Procs.p: /usr/lib/plzcg2 0xd96e..0xdfac (PLZ/SYS), its data 0x9b1e..0x9c50: entry, end and call of a procedure !

procs MODULE

CONSTANT
  IADD := 0
  SNONE := 0
  ICALL := 3
  SWORD := 3
  MDA := 4
  MSTK := 8
  IINC := %0B
  ZLDM := %22
  ISUB := %23
  SVOID := %FF

TYPE
  PB ^BYTE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]
  PSPEC ^SPEC
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  puttb PROCEDURE (BYTE)
  puttw PROCEDURE (WORD)
  gen2 PROCEDURE (BYTE BYTE PDESC PDESC)
  saveregs PROCEDURE
  restregs PROCEDURE (PSPEC PDESC) RETURNS (PDESC)
  coerce PROCEDURE (PDESC PSPEC) RETURNS (PDESC)
  saveframe PROCEDURE (BYTE)
  setmem PROCEDURE (PDESC BYTE)
  settag PROCEDURE (PDESC BYTE WORD)
  setbase PROCEDURE (PDESC WORD)
  setval PROCEDURE (PDESC WORD)
  newdesc PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  freedesc PROCEDURE (PDESC)
  eval PROCEDURE (PNODE PSPEC) RETURNS (PDESC)
  pushparms PROCEDURE
  loadress PROCEDURE
  movesp PROCEDURE (WORD)
  callparms PROCEDURE (PNODE WORD) RETURNS (INTEGER)
  callresult PROCEDURE (PNODE PDESC) RETURNS (PDESC)
  resdesc PROCEDURE (PNODE PDESC) RETURNS (PDESC)
  pushregs PROCEDURE
  popregs PROCEDURE
  forgetall PROCEDURE
  setsreg PROCEDURE (PSPEC WORD)
  setsoff PROCEDURE (PSPEC WORD)
  setslen PROCEDURE (PSPEC WORD)
  setsbase PROCEDURE (PSPEC WORD)
  addouter PROCEDURE (WORD)
  pushdepth PROCEDURE
  popdepth PROCEDURE
  nodeop PROCEDURE (PNODE) RETURNS (BYTE)
  nodesize PROCEDURE (PNODE) RETURNS (BYTE)
  nodetag PROCEDURE (PNODE) RETURNS (BYTE)
  nodeval PROCEDURE (PNODE) RETURNS (WORD)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  nodereg PROCEDURE (PNODE) RETURNS (WORD)
  nodeoff PROCEDURE (PNODE) RETURNS (WORD)
  nodedepth PROCEDURE (PNODE) RETURNS (BYTE)
  nodelen PROCEDURE (PNODE) RETURNS (WORD)
  nodesons PROCEDURE (PNODE) RETURNS (BYTE)
  segment BYTE
  regsp WORD
  regsused ARRAY [256 BYTE]
  procno BYTE
  dresult DESC
  dconst DESC
  outlen WORD
  spush SPEC
  sregparm SPEC
  sstkparm SPEC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]/plz/cg/cg2/Procs.p%T1.2 02/07/82 11:12:52 - 87wega3.2c.%00'

GLOBAL
  loclen WORD

INTERNAL
  y9B5C ARRAY [19 BYTE] := [%FE 8 %0D 6 %19 7 3 %0E 2 %0C %FD 6 %19 7 3 %0E 2 %0C %FD]
  ! the code of the entry and of the end; %FE: here comes the length of the frame, %FD: the end !
  entryseg ARRAY [59 BYTE] := [6 %19 7 3 %0E 2 %0C 6 %0E 7 2 %0C 2 %0E %FE 8 %0F %FD 9 %0B 3 2 %0F 1 0 1 0 4 %FE %0B
      %0D 7 %1B 0 %0C 0 1 0 8 %FD 9 %0B 3 2 %0F 1 0 1 0 4 7 %1B 0 %0C 0 1 0 8 %FD]
  exitseg ARRAY [70 BYTE] := [6 %0E 7 2 %0E 2 %0C 6 %18 7 2 %0C 3 %0E 7 %1B 0 %0C 0 1 0 8 %FD 6 %18 3 2 0 3 %0F %FE 8
      %0F 6 %19 3 3 %0F 2 0 6 %19 3 3 %0F 2 %0E 6 %0E 3 2 %0E 2 %0F %FD 6 %19 3 3 %0F 2 %0E 6 %0E 3 2 %0E 2 %0F %FD]
  entryns ARRAY [62 BYTE] := [6 %19 3 3 %0F 2 %0E 6 %0E 3 2 %0E 2 %0F %FE 8 %0F %FD 6 %18 3 2 %0E 3 %0F 6 %18 3 2 1 3
      %0F %FE %0B %0F 9 %0C 0 %0C 0 1 0 8 3 1 %FD 6 %18 3 2 %0E 3 %0F 7 %1B 0 %0C 0 1 0 8 %FD]
  exitns ARRAY [24 BYTE] := [6 %0E 3 2 %0F 2 %0E 6 %18 3 2 %0E 3 %0F 7 %1B 0 %0C 0 1 0 8 %FD 0]

INTERNAL

  putframe PROCEDURE (op BYTE, reg BYTE, len WORD)
  ENTRY
    IF len > 0 THEN
      IF len > %10 THEN
        IF op = IINC THEN
          op := IADD
        ELSE
          op := ISUB
        FI
      FI
      puttb(op)
      puttb(3)
      puttb(2)
      puttb(reg)
      puttb(1)
      puttb(0)
      puttb(1)
      puttw(len)
    FI
  END putframe

  putcodes PROCEDURE (p PB, len WORD)
  LOCAL
    op BYTE
    reg BYTE
    n BYTE
  ENTRY
    DO
      IF p^
      CASE %FD THEN
        EXIT
      CASE %FE THEN
        puttb(%FF)
        p := INC p
        op := p^
        p := INC p
        reg := p^
        putframe(op, reg, len)
        p := INC p
      ELSE
        n := p^
        p := INC p
        puttb(%FF)
        DO
          IF n = 0 THEN EXIT FI
          puttb(p^)
          p := INC p
          n -= 1
        OD
      FI
    OD
  END putcodes

GLOBAL

  enter PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    c PB
    u1 ARRAY [6 BYTE]
  ENTRY
    regsused[procno] := 0
    loclen := nodeval(p)
    forgetall
    IF segment = 1 THEN
      c := #entryseg[0]
    ELSE
      c := #entryns[0]
    FI
    putcodes(c, loclen + %0C)
    saveframe(1)
    pushparms
    r := NIL
  END enter

  leave PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    c PB
  ENTRY
    loadress
    IF regsused[procno] = 1 THEN saveframe(0) FI
    IF segment = 1 THEN
      c := #exitseg[0]
    ELSE
      c := #exitns[0]
    FI
    putcodes(c, nodeval(p))
    puttb(%FC)
    r := NIL
    procno += 1
  END leave

  call PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    s1 PSPEC
    s2 PSPEC
    s3 PSPEC
    q PNODE
    k BYTE
    tot WORD
    n WORD
    size WORD
    o2 PDESC
    plen WORD
    ncalls BYTE
  ENTRY
    saveregs
    s1 := #spush
    pushdepth
    plen := WORD callparms(p, outlen)
    k := 0
    ncalls := 0
    DO
      q := son(p, k)
      IF q = NIL THEN EXIT FI
      IF nodesize(q) = SVOID ANDIF k = 0 THEN
        k += 1
      ELSE
        IF nodedepth(q) > 1 ANDIF (nodedepth(q) <> 2 ORIF nodeop(q) <> ZLDM) THEN ncalls += 1 FI
        IF ncalls > 1 THEN EXIT FI
        k += 1
      FI
    OD
    k := 0
    tot := 0
    s2 := #sregparm
    s3 := #sstkparm
    DO
      q := son(p, k)
      IF q = NIL THEN EXIT FI
      pushregs
      r := eval(q, s1)
      IF k = 0 ANDIF r = NIL ORIF r = NIL THEN
        k += 1
        popregs
      ELSE
        IF ncalls > 1 THEN
          IF nodereg(q) <> %FFFF THEN
            r := coerce(r, s1)
            n := nodelen(q)
            n += n AND 1
            tot += n
          ELSE
            setsoff(s3, nodeoff(q) + tot)
            setslen(s3, nodelen(q))
            r := coerce(r, s3)
          FI
        ELSE
          IF nodereg(q) <> %FFFF THEN
            setsreg(s2, nodereg(q))
            setslen(s2, nodelen(q))
            r := coerce(r, s2)
          ELSE
            setsoff(s3, nodeoff(q))
            setslen(s3, nodelen(q))
            r := coerce(r, s3)
          FI
        FI
        freedesc(r)
        popregs
        k += 1
      FI
    OD
    IF ncalls > 1 THEN
      k := nodesons(p) - 1
      size := tot
      DO
        IF SHORT_INTEGER k < 0 THEN EXIT FI
        q := son(p, k)
        IF nodesize(q) = SVOID ANDIF k = 0 THEN EXIT FI
        IF nodeop(q) = ZLDM THEN
          k -= 1
        ELSE
          r := newdesc(MSTK, SWORD)
          setmem(r, 1)
          setbase(r, regsp)
          IF nodereg(q) <> %FFFF THEN
            setsreg(s2, nodereg(q))
            setslen(s2, nodelen(q))
            setsbase(s2, size)
            o2 := coerce(r, s2)
            freedesc(o2)
          FI
          n := nodelen(q)
          n += n AND 1
          size -= n
          k -= 1
        FI
      OD
    FI
    r := newdesc(MDA, SNONE)
    settag(r, nodetag(p), nodeval(p))
    gen2(ICALL, SNONE, r, NIL)
    freedesc(r)
    movesp(-plen)
    addouter(-plen)
    r := #dresult
    r := callresult(p, r)
    popdepth
    r := resdesc(p, r)
    r := restregs(s, r)
  END call

  marker PROCEDURE (p PNODE, s PSPEC) RETURNS (r PDESC)
  LOCAL
    v WORD
    op BYTE
  ENTRY
    v := nodeval(p)
    setval(#dconst, v)
    IF v <= %10 THEN
      op := 8
    ELSE
      op := %23
    FI
    r := NIL
  END marker

END procs
