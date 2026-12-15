! P.PARP1.p: /usr/bin/plzsys 0xa630..0xad3a (PLZ/SYS), its data 0x8422..0x84dc: the procedures: heading, locals, body
  !

parp1 MODULE

CONSTANT
  U80 := 0
  IDENT := 1
  OEXTERN := 2
  OTYPE := 3
  OPARM := 4
  OLOCAL := 6
  ORESULT := 7
  LPAR := 9
  RPAR := %0A
  KEND := %3A
  KENTRY := %60
  KLOCAL := %61
  KRETURNS := %7A

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  overflow PROCEDURE (WORD WORD) RETURNS (BYTE)
  msbfirst PROCEDURE (WORD) RETURNS (WORD)
  newstmt PROCEDURE (WORD)
  dbgsym PROCEDURE (POBJ)
  initgen PROCEDURE
  endgen PROCEDURE
  setlabel PROCEDURE (WORD)
  putparm PROCEDURE (BYTE BYTE WORD WORD)
  putparmcnt PROCEDURE (BYTE BYTE)
  endproc PROCEDURE (WORD)
  beginproc PROCEDURE (WORD)
  clearlongs PROCEDURE RETURNS (BYTE)
  error PROCEDURE (BYTE)
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  newobj PROCEDURE (PB BYTE) RETURNS (POBJ)
  lookup PROCEDURE RETURNS (POBJ)
  declare PROCEDURE RETURNS (POBJ BYTE)
  put PROCEDURE (BYTE PB WORD)
  basetype PROCEDURE (POBJ) RETURNS (BYTE)
  typesize PROCEDURE (POBJ) RETURNS (BYTE)
  beginproc1 PROCEDURE
  beginlocal PROCEDURE
  endscope PROCEDURE
  noparms PROCEDURE (POBJ)
  chkfree PROCEDURE
  same PROCEDURE (PB PB BYTE) RETURNS (BYTE)
  next PROCEDURE
  trace PROCEDURE (BYTE)
  skipdecl PROCEDURE
  skipto PROCEDURE (BYTE)
  padding PROCEDURE (WORD BYTE) RETURNS (WORD)
  allocate PROCEDURE (POBJ BYTE) RETURNS (BYTE)
  gettype PROCEDURE (BYTE) RETURNS (POBJ)
  addid PROCEDURE (POBJ)
  takeid PROCEDURE RETURNS (POBJ)
  clearids PROCEDURE
  statement PROCEDURE
  stmt_num WORD
  pc WORD
  nerrors WORD
  machine BYTE
  evenalign BYTE
  bytelow BYTE
  noext BYTE
  luz BYTE
  codesize WORD
  tproc POBJ
  tok BYTE
  ident PB
  declclass BYTE
  idcount BYTE
  retjumps WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARP1.p%T1.1 11/05/81 11:30:21 - 87wega3.2c.%00'

GLOBAL
  localsize WORD  ! the frame: the offsets of the locals; the parameters are below them !

INTERNAL
  parmsize WORD
  parmlast POBJ
  tabrec BYTE := 'A'
  tabrec2 BYTE := '!'
  nin BYTE
  nout BYTE
  procadr ARRAY [61 WORD]  ! from 1: the start of the procedures, then (putproctab) the distance from the table !
  nprocs ARRAY [2 BYTE]  ! a word !

GLOBAL
  proctabsize WORD

GLOBAL

  ! Writes the table of the procedures. !
  putproctab PROCEDURE
  LOCAL
    i BYTE
  ENTRY
    i := 1
    DO
      IF i > nprocs[0] THEN EXIT FI
      procadr[i] := msbfirst(procadr[i] + WORD (nprocs[0] - i) * 2)
      i += 1
    OD
    IF nprocs[0] > 0 THEN
      IF machine <> U80 THEN
        put(luz, #tabrec, 1)
        put(luz, #nprocs[0], 1)
        put(luz, #tabrec2, 1)
      FI
      proctabsize := WORD nprocs[0] * 2
      put(luz, PB #procadr[1], proctabsize)
    FI
  END putproctab

  ! The names of a declaration into the list. !
  idlist PROCEDURE (loc BYTE)
  LOCAL
    o POBJ
    err BYTE
  ENTRY
    empty3
    trace(%25)
    clearids
    DO
      IF tok <> IDENT THEN EXIT FI
      o := lookup
      IF o <> NIL THEN
        IF o^.kind = OTYPE THEN EXIT FI
        o, err := declare
        IF err <> 255 THEN
          error(err)
          o := newobj(NIL, loc)
        FI
      ELSE
        o := newobj(ident, loc)
        err := 255
      FI
      addid(o)
      next
    OD
  END idlist

INTERNAL

  ! LOCAL declarations. !
  locals PROCEDURE
  LOCAL
    t POBJ
    star BYTE
  ENTRY
    trace(%35)
    empty3
    DO
      IF tok <> KLOCAL THEN EXIT FI
      next
      DO
        IF tok <> IDENT THEN EXIT FI
        idlist(1)
        t := gettype(OLOCAL)
        IF t <> NIL THEN
          star := allocate(t, OLOCAL)
        ELSE
          errorp(60)
          IF tok <> KLOCAL ANDIF tok <> KENTRY THEN next FI
        FI
      OD
    OD
  END locals

  ! The names of the list become parameters or results. !
  setparms PROCEDURE (t POBJ, kind BYTE) RETURNS (first POBJ, last POBJ)
  LOCAL
    o POBJ
    n WORD
  ENTRY
    trace(%37)
    empty3
    o := takeid
    first := o
    DO
      IF o = NIL THEN EXIT FI
      o^.typ := t
      o^.kind := kind
      last := o
      o := takeid
      last^.link := o
      IF kind = OPARM THEN
        n := t^.val
        parmsize += n AND 1 + n
      FI
    OD
  END setparms

  ! ( names type ... ): the parameters or results. !
  parmlist PROCEDURE (kind BYTE)
  LOCAL
    t POBJ
    u1 WORD
  ENTRY
    trace(%3A)
    empty3
    IF tok = LPAR THEN
      next
    ELSE
      error(41)
    FI
    DO
      IF tok = RPAR THEN
        next
        EXIT
      FI
      idlist(1)
      IF idcount = 0 THEN
        IF declclass = OEXTERN THEN
          t := newobj(NIL, 1)
          addid(t)
        ELSE
          errorp(73)
          skipto(RPAR)
          parmlast^.link := NIL
          REPEAT
        FI
      FI
      t := gettype(kind)
      IF t = NIL ORIF noext <> 0 ANDIF typesize(t) = 0 THEN
        errorp(74)
        skipto(RPAR)
        parmlast^.link := NIL
      ELSE
        parmlast^.link, t := setparms(t, kind)
        parmlast := t
      FI
    OD
  END parmlist

GLOBAL

  ! A procedure: the heading; unless it is EXTERNAL the locals, the statements, the records of its parameters. !
  procdecl PROCEDURE
  LOCAL
    o POBJ
    p POBJ
    offin WORD
    offout WORD
    n WORD
    nerr WORD
    base BYTE
    size WORD
    off WORD
  ENTRY
    trace(%3B)
    empty3
    IF idcount > 1 THEN errorp(70) FI
    IF idcount < 1 THEN
      errorp(250)
      skipdecl
    ELSE
      beginproc1
      next
      o := takeid
      o^.typ := tproc
      o^.kind := declclass
      parmlast := o
      parmsize := 0
      IF tok = LPAR THEN parmlist(OPARM) FI
      IF tok = KRETURNS THEN
        next
        parmlist(ORESULT)
      FI
      beginlocal
      IF declclass <> OEXTERN THEN
        initgen
        retjumps := 0
        localsize := 0
        stmt_num := 1
        nprocs[0] += 1
        o^.val := WORD nprocs[0]
        IF nprocs[0] > %3C THEN
          IF %3C + 1 = nprocs[0] THEN errorp(239) FI
        ELSE
          procadr[nprocs[0]] := codesize
        FI
        dbgsym(o)
        locals
        localsize += padding(localsize, evenalign)
        offout := parmsize + localsize
        offin := offout
        p := o
        nout := 0
        nin := 0
        DO
          p := p^.link
          IF p = NIL THEN EXIT FI
          n := p^.typ^.val
          n += n AND 1
          IF p^.kind = OPARM THEN
            offin -= n
            p^.val := offin
            nin += 1
          ELSE
            p^.val := offout
            offout += n
            nout += 1
          FI
          IF bytelow = 0 ANDIF typesize(p) = 1 THEN p^.val += 1 FI
          dbgsym(p)
        OD
        IF machine <> U80 THEN putparmcnt(nin, nout) FI
        p := o
        DO
          p := p^.link
          IF p = NIL THEN EXIT FI
          IF p^.kind = ORESULT THEN
            base := basetype(p)
            size := p^.typ^.val
            off := p^.val
            IF machine <> U80 THEN putparm(7, base, size, off) FI
          FI
        OD
        p := o
        DO
          p := p^.link
          IF p = NIL THEN EXIT FI
          IF p^.kind = OPARM THEN
            base := basetype(p)
            size := p^.typ^.val
            off := p^.val
            IF machine <> U80 THEN putparm(4, base, size, off) FI
          FI
        OD
        beginproc(localsize)
        IF tok <> KEND THEN
          IF tok = KENTRY THEN
            next
          ELSE
            error(71)
          FI
          DO
            IF tok = KEND THEN EXIT FI
            nerr := nerrors
            statement
            IF clearlongs = 0 ANDIF nerrors = nerr THEN errorp(246) FI
          OD
        FI
        setlabel(retjumps)
        newstmt(%8000)
        endproc(localsize + parmsize)
        endgen
        next
        IF tok = IDENT THEN
          IF same(ident, o^.id, 0) <> 1 THEN errorp(4) FI
          next
        ELSE
          errorp(72)
        FI
        IF overflow(codesize, pc) = 1 THEN errorp(238) FI
        codesize += pc
        chkfree
      FI
      endscope
      noparms(o)
    FI
  END procdecl

END parp1
