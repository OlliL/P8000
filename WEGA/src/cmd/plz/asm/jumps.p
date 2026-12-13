! jumps.p: /bin/as 0x3212..0x47b0 (PLZ/SYS), the second module of the overlay of pass 1, with its data 0x5bae..0x5c8a:
  the jump optimizer of pass 1. A jump to a label of the same section is short (jr, djnz) when the distance allows it;
  jumpopt sizes every jump of a section (relax, recheck, growall), fill adds up what the long ones grow by, fixsyms
  moves the labels behind them; jump, jmpdir, jmpcond and jmpop are what the parser calls for JPR and CALLR (JP or JR, CALL or CALR).
  Names are ours (3.1b), the data: DATA.md. !

jumps MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0
  UNIX := 1
  MA := 4
  MB := 8
  MC := 1

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]
  PQ ^Q
  Q RECORD [link PQ cnt BYTE]
  PW ^WORD
  QTAB ARRAY [1 Q]
  PQT ^QTAB
  JREC RECORD [dist INTEGER grow WORD between PQ]
  JTAB ARRAY [1 JREC]
  PJ ^JTAB
  WTAB ARRAY [1 WORD]
  PWT ^WTAB

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  inrange PROCEDURE (INTEGER BYTE) RETURNS (BYTE)
  advpc PROCEDURE (WORD)
  outcw PROCEDURE (BYTE WORD)
  out2 PROCEDURE (BYTE BYTE)
  PUTSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  newsym PROCEDURE RETURNS (WORD)
  ladd PROCEDURE (PW PW PW)
  outb PROCEDURE (BYTE)
  alloc PROCEDURE (WORD) RETURNS (PWT WORD)
  sects ARRAY [15 SECT]
  tflag BYTE
  segmode BYTE
  jlongsz ARRAY [4 BYTE]
  jshortsz ARRAY [4 BYTE]
  condcode BYTE
  curpc WORD
  absmode BYTE
  symtop WORD
  tkind BYTE
  tval WORD
  dummyins PROCEDURE
  advance PROCEDURE
  flush PROCEDURE
  operand3 PROCEDURE RETURNS (BYTE WORD WORD WORD)
  nsects BYTE
  jflag BYTE
  alignpc PROCEDURE (WORD WORD) RETURNS (WORD)
  ovfdone BYTE
  setsect PROCEDURE (BYTE)
  error PROCEDURE (BYTE)
  addpc PROCEDURE (WORD)
  symovf PROCEDURE
  wtab ARRAY [2 WORD]
  cursect BYTE

GLOBAL
  jmemlen WORD
  jtab PJ
  jlabels BYTE
  growtab PWT
  jchanged BYTE
  qmiss WORD
  qtab PQT
  qn WORD
  jmem PWT
  lastjlab ARRAY [15 WORD] := [%FFFF ...]
  njumps BYTE
  jtabsz WORD

INTERNAL
  msglong ARRAY [* BYTE] := ' !=== long jump ===! '
  msgshort ARRAY [* BYTE] := ' !=== short jump ===! '
  trc BYTE
  tcnt WORD
  msgnosp ARRAY [* BYTE] := '!=== Jump opt: no space, all set long ===!%R'
  msgcall ARRAY [* BYTE] := '%R!=== Jump opt called ===!%R'

GLOBAL

  ! The symbol behind t, its aliases followed (the kinds %6C %6D %6E %6F %70 %71 %72). !
  basetype PROCEDURE (t WORD) RETURNS (r PSYM)
  ENTRY
    r := symaddr(t)
    IF r^.kind
      CASE %6E %6D %70 %72 %6F %71 %6C THEN r := basetype(r^.vlo)
    FI
  END basetype

  ! What a jump to t can be: 3 a label of the current section with the same mode (absolute or not, x), so its size
    is open; 2 a label of another section or mode (long); 0 anything else. !
  kindof PROCEDURE (t WORD, x BYTE) RETURNS (k BYTE)
  LOCAL
    f BYTE
    p PSYM
  ENTRY
    p := basetype(t)
    f := p^.attr AND (MA OR MB OR MC)
    k := 0
    IF (MA OR MB) AND f = MA THEN
      k := 3
      IF p^.vhi <> WORD cursect ORIF f AND MC <> x THEN k := 2 FI
    FI
  END kindof

  ! The size of a jump of distance a (b with the worst growth of the jumps in between) for the opcode op: 1 short
    (both in range), 3 short now but open, 2 long. !
  jumpsize PROCEDURE (a INTEGER, b INTEGER, op BYTE) RETURNS (k BYTE)
  ENTRY
    k := 2
    IF inrange(a, op) <> 0 THEN
      k := 1
      IF inrange(b, op) = 0 THEN k := 3 FI
    FI
  END jumpsize

  ! Writes a jump of n bytes: the address record, record %16 with the opcode c, and %20 and the condition code
    when it has one (b). !
  emit PROCEDURE (a WORD, b BYTE, c WORD)
  ENTRY
    advpc(a)
    outcw(%16, c)
    IF b <> 0 THEN out2(%20, condcode) FI
  END emit

  ! The long form of JPR (%DA: JP, opcode %B5 with a condition, %B8 without) or CALLR (CALL, %27): 4 bytes (6
    segmented); with -t the message. !
  longjmp PROCEDURE (c BYTE, op BYTE)
  LOCAL
    opc WORD
    n WORD
  ENTRY
    IF tflag <> 0 THEN tcnt, trc := PUTSEQ(2, #msglong[0], 21) FI
    opc := %27
    IF op = %DA THEN
      IF c <> 0 THEN opc := %B5 ELSE opc := %B8 FI
    FI
    IF UNIX = 0 THEN
      n := 3
    ELSE
      IF segmode <> 0 THEN n := 6 ELSE n := 4 FI
    FI
    emit(n, c, opc)
  END longjmp

  ! The short form of JPR (%DA: JR, opcode %BA with a condition, %BB without) or CALLR (CALR, %29): 2 bytes; with
    -t the message. !
  shortjmp PROCEDURE (c BYTE, op BYTE)
  LOCAL
    opc WORD
    n WORD
  ENTRY
    IF tflag <> 0 THEN tcnt, trc := PUTSEQ(2, #msgshort[0], 22) FI
    opc := %29
    IF op = %DA THEN
      IF c <> 0 THEN opc := %BA ELSE opc := %BB FI
    FI
    emit(2, c, opc)
  END shortjmp

  ! A jump label of the assembler for a jump whose size is open: three symbols (the label, kind %7F, in the list
    of the section, linked by vlo; its place %80 with the address; its target %81) and one more open jump in the
    section (g). !
  newlabel PROCEDURE RETURNS (r WORD)
  LOCAL
    x WORD
    b WORD
    c WORD
    p PSYM
  ENTRY
    jlabels := TRUE
    r := newsym
    b := newsym
    c := newsym
    p := symaddr(c)
    p^.kind := %81
    p^.vhi := %FF
    p^.vlo := %FF
    p^.attr := 0
    p := symaddr(b)
    p^.kind := %80
    p^.vhi := c
    p^.vlo := curpc
    IF UNIX = 0 THEN
      p^.grp := 0
    ELSE
      IF segmode = TRUE THEN p^.grp := 2 ELSE p^.grp := 1 FI
    FI
    p^.attr := 0
    p := symaddr(r)
    p^.kind := %7F
    p^.grp := sects[cursect].g
    p^.attr := absmode OR %40
    p^.vhi := b
    p^.vlo := %FF
    IF sects[cursect].i = %FF THEN
      sects[cursect].i := r
    ELSE
      p := symaddr(lastjlab[cursect])
      p^.vlo := r
    FI
    sects[cursect].g += 1
    lastjlab[cursect] := r
  END newlabel

  ! jlabels: whether the current section has open jumps. !
  haslabels PROCEDURE
  ENTRY
    IF sects[cursect].g > 0 THEN jlabels := TRUE ELSE jlabels := FALSE FI
  END haslabels

  ! An entry of the queue of the jumps in between (qtab); TRUE when the memory is full (counted in qmiss). !
  allocq PROCEDURE RETURNS (a PQ, f BYTE)
  ENTRY
    a := #qtab^[qn]
    IF (qn + 1) * 4 + jtabsz > jmemlen THEN
      f := TRUE
      qmiss += 1
    ELSE
      f := FALSE
      qn += 1
    FI
  END allocq

  ! The address of the target of the jump label x plus y: ok 0 when it overflows a word. !
  fits PROCEDURE (x WORD, y WORD) RETURNS (ok BYTE, v WORD)
  LOCAL
    t WORD
    u WORD
    q PW
    w PW
    p PSYM
  ENTRY
    ok := 1
    q := #t
    u := y
    t := 0
    p := symaddr(x)
    IF p^.vlo <> %FF THEN
      p := symaddr(p^.vlo)
      w := #p^.vhi
      ladd(w, q, q)
      IF q^ <> 0 THEN
        ok := 0
        RETURN
      FI
    FI
    v := u
  END fits

  ! The open jumps that lie between lo and hi (the queue of their numbers, built with allocq) and the most they
    can grow together. ok FALSE when the queue ran out of memory. !
  chain PROCEDURE (lo WORD, hi WORD) RETURNS (first PQ, total WORD, ok BYTE)
  LOCAL
    n f BYTE
    m BYTE
    nx WORD
    v WORD
    p PSYM
    q PQ
  ENTRY
    ok := TRUE
    n := 0
    total := 0
    first := NIL
    p := symaddr(sects[cursect].i)
    m := FALSE
    DO
      nx := p^.vlo
      p := symaddr(p^.vhi)
      v := p^.vlo
      IF v <> lo THEN
        IF v < lo ANDIF v >= hi ORIF v > lo ANDIF v < hi THEN
          m := TRUE
          IF first = NIL THEN
            first, f := allocq
            q := first
          ELSE
            q^.link, f := allocq
            q := q^.link
          FI
          IF f = TRUE THEN ok := FALSE FI
          q^.cnt := n
          total += WORD (jlongsz[p^.grp] - jshortsz[p^.grp])
        ELSE
          IF m = TRUE THEN
            q^.link := NIL
            EXIT
          FI
        FI
      FI
      IF nx = %FF THEN
        IF first <> NIL THEN q^.link := NIL FI
        EXIT
      FI
      p := symaddr(nx)
      n += 1
    OD
  END chain

  ! First pass over the open jumps of the section: each gets its distance (dist) or is marked long (grow %FFFF);
    for the short ones the jumps in between are chained. FALSE when the memory for the chains was not enough. !
  relax PROCEDURE RETURNS (r BYTE)
  LOCAL
    n BYTE
    f BYTE
    ok BYTE
    d INTEGER
    w INTEGER
    delta INTEGER
    e INTEGER
    p PSYM
    v WORD
    base WORD
    cur WORD
    nx WORD
    t WORD
    ty WORD
    s WORD
  ENTRY
    r := TRUE
    n := 0
    nx := sects[cursect].i
    w := 2
    IF segmode <> 0 THEN w := 4 FI
    qmiss := 0
    qn := 0
    DO
      cur := nx
      IF cur = %FF THEN EXIT FI
      p := symaddr(cur)
      d := - INTEGER p^.grp
      nx := p^.vlo
      f := p^.attr AND 1
      p := symaddr(p^.vhi)
      base := p^.vlo
      t := p^.vhi
      ty := symaddr(t)^.vhi
      p := basetype(ty)
      s := p^.vlo
      d += INTEGER p^.grp
      IF kindof(ty, f) <> 3 THEN
        jtab^[n].grow := %FFFF
      ELSE
        ok, v := fits(t, s)
        IF ok = 0 THEN
          jtab^[n].grow := %FFFF
        ELSE
          delta := INTEGER (v - base)
          e := d * w + delta
          p := symaddr(symaddr(cur)^.vhi)
          IF jumpsize(delta, e, p^.attr)
          CASE 2 THEN jtab^[n].grow := %FFFF
          CASE 1 THEN jtab^[n].dist := 0
          CASE 3 THEN jtab^[n].dist := delta
          FI
        FI
      FI
      n += 1
    OD
    n := 0
    p := symaddr(sects[cursect].i)
    DO
      nx := p^.vlo
      p := symaddr(p^.vhi)
      base := p^.vlo
      p := symaddr(p^.vhi)
      p := basetype(p^.vhi)
      IF jtab^[n].grow <> %FFFF ANDIF jtab^[n].dist <> 0 THEN
        v := p^.vlo
        jtab^[n].between, jtab^[n].grow, r := chain(base, v)
      FI
      IF nx = %FF THEN EXIT FI
      p := symaddr(nx)
      n += 1
    OD
  END relax

  ! Makes the open jump c (label j) long (attr: %40 off, %80 on) and adds its growth to the distance of every jump
    that has it in between. !
  setlong PROCEDURE (c BYTE, j WORD)
  LOCAL
    delta BYTE
    n BYTE
    p PSYM
    q PQ
  ENTRY
    n := 0
    p := symaddr(j)
    p^.attr := p^.attr XOR %40 OR %80
    p := symaddr(p^.vhi)
    delta := jlongsz[p^.grp] - jshortsz[p^.grp]
    DO
      q := jtab^[n].between
      DO
        IF q = NIL THEN EXIT FI
        IF q^.cnt = c THEN
          IF jtab^[n].dist < 0 THEN
            jtab^[n].dist -= INTEGER delta
          ELSE
            jtab^[n].dist += INTEGER delta
          FI
          EXIT
        FI
        q := q^.link
      OD
      IF n = njumps - 1 THEN EXIT FI
      n += 1
    OD
  END setlong

  ! The growth of the section behind each open jump (growtab, cumulative), record %2B and the section to the
    intermediate file; the section has no open jumps any more. !
  fill PROCEDURE RETURNS (r BYTE)
  LOCAL
    p PSYM
    n BYTE
    sum WORD
    nx WORD
  ENTRY
    sum := 0
    n := 0
    p := symaddr(sects[cursect].i)
    r := TRUE
    IF jmemlen = 0 THEN
      jmem, jmemlen := alloc(WORD njumps * 2)
      IF jmemlen = 0 THEN
        r := FALSE
        RETURN
      FI
      growtab := jmem
    ELSE
      growtab := PWT (jtab)
    FI
    DO
      nx := p^.vlo
      IF p^.attr AND %80 <> 0 THEN
        p := symaddr(p^.vhi)
        sum += WORD (jlongsz[p^.grp] - jshortsz[p^.grp])
      FI
      growtab^[n] := sum
      IF nx = %FF THEN EXIT FI
      n += 1
      p := symaddr(nx)
    OD
    outb(%2B)
    outb(cursect)
    sects[cursect].i := %FF
    sects[cursect].g := 0
  END fill

  ! Makes every open jump long whose distance (with the growth so far) is out of range, until nothing changes. !
  growall PROCEDURE
  LOCAL
    n BYTE
    chg BYTE
    nx WORD
    cur WORD
    p PSYM
  ENTRY
    n := 0
    chg := 0
    cur := sects[cursect].i
    p := symaddr(cur)
    DO
      nx := p^.vlo
      IF p^.attr AND %80 = 0 THEN
        IF inrange(jtab^[n].dist, symaddr(p^.vhi)^.attr) = 0 THEN
          chg := TRUE
          setlong(n, cur)
          jchanged := TRUE
        FI
      FI
      IF nx = %FF THEN
        IF chg = 0 THEN EXIT FI
        chg := 0
        n := 0
        cur := sects[cursect].i
        p := symaddr(cur)
      ELSE
        p := symaddr(nx)
        cur := nx
        n += 1
      FI
    OD
  END growall

  ! Second pass: a jump that was short with the worst case but is out of range now, or was marked long, is set
    long. !
  recheck PROCEDURE
  LOCAL
    n BYTE
    ok BYTE
    p PSYM
    nx WORD
    base WORD
    v WORD
    cur WORD
    t WORD
    u WORD
    f BYTE
  ENTRY
    n := 0
    cur := sects[cursect].i
    p := symaddr(cur)
    DO
      nx := p^.vlo
      u := p^.vhi
      p := symaddr(u)
      base := p^.vlo
      t := p^.vhi
      f := p^.attr
      p := symaddr(t)
      p := basetype(p^.vhi)
      IF jtab^[n].grow <> %FFFF THEN
        v := p^.vlo
        IF base >= v THEN
          ok, v := fits(t, v)
          base += jtab^[n].grow
        ELSE
          ok, v := fits(t, jtab^[n].grow + v)
        FI
        IF inrange(jtab^[n].dist, f) = 0 ANDIF inrange(INTEGER (v - base), f) = TRUE THEN
          setlong(n, cur)
          jchanged := TRUE
        FI
      ELSE
        setlong(n, cur)
        jchanged := TRUE
      FI
      IF nx = %FF THEN EXIT FI
      cur := nx
      p := symaddr(nx)
      n += 1
    OD
  END recheck

  ! Moves the labels of the section that lie behind open jumps (grp) by the growth of those jumps (growtab). !
  fixsyms PROCEDURE
  LOCAL
    cur WORD
    w PW
    p PSYM
  ENTRY
    w := #wtab[0]
    cur := w^
    DO
      IF cur >= symtop THEN EXIT FI
      p := symaddr(cur)
      IF p^.kind
      CASE %6B THEN
        IF p^.attr AND (absmode OR MA) <> 0 ANDIF p^.vhi = WORD cursect ANDIF p^.grp <> 0 THEN
          p^.vlo += growtab^[p^.grp - 1]
          p^.grp := 0
        FI
      FI
      cur += (WORD (p^.len AND %7F) + 8 + 1) / 2
    OD
  END fixsyms

  ! No memory for the optimisation: every open jump of the section is long. !
  alllong PROCEDURE
  LOCAL
    p PSYM
    nx WORD
  ENTRY
    IF tflag <> 0 THEN tcnt, trc := PUTSEQ(2, #msgnosp[0], 43) FI
    p := symaddr(sects[cursect].i)
    DO
      nx := p^.vlo
      p^.attr := p^.attr XOR %40 OR %80
      IF nx = %FF THEN EXIT FI
      p := symaddr(nx)
    OD
    jchanged := TRUE
  END alllong

  ! Clears the table of the open jumps (jtab). !
  clrtab PROCEDURE
  LOCAL
    n BYTE
  ENTRY
    n := 0
    DO
      jtab^[n].dist := 0
      jtab^[n].grow := 0
      jtab^[n].between := NIL
      IF n = njumps - 1 THEN EXIT FI
      n += 1
    OD
  END clrtab

  ! Decides the size of every open jump of section s (relax, recheck, growall; all long without memory), writes
    the result (fill) and moves the labels (fixsyms). Called when a section is left or a symbol difference crosses
    open jumps. !
  jumpopt PROCEDURE (s BYTE)
  LOCAL
    old BYTE
    r BYTE
  ENTRY
    IF ovfdone <> 0 THEN RETURN FI
    old := cursect
    setsect(s)
    IF sects[cursect].i = %FF THEN
      setsect(old)
      RETURN
    FI
    IF tflag <> 0 THEN tcnt, trc := PUTSEQ(2, #msgcall[0], 27) FI
    njumps := sects[cursect].g
    jchanged := 0
    jtabsz := WORD njumps * 6
    jmem, jmemlen := alloc(jtabsz)
    DO
      IF jmemlen = 0 THEN
        alllong
        EXIT
      FI
      jtab := PJ (jmem)
      clrtab
      qtab := PQT (#jtab^[njumps])
      r := relax
      IF r = 0 THEN
        jmem, jmemlen := alloc((qmiss + qn) * 4 + jtabsz)
        IF jmemlen = 0 THEN
          alllong
          EXIT
        FI
        jtab := PJ (jmem)
        clrtab
        qtab := PQT (#jtab^[njumps])
        r := relax
      FI
      recheck
      growall
      EXIT
    OD
    r := fill
    IF r = 0 THEN
      error(%E7)
      IF tkind <> %7D THEN symovf FI
    ELSE
      addpc(growtab^[njumps - 1])
      IF cursect = old THEN
        advpc(0)
        jlabels := 0
      FI
      IF jchanged = TRUE THEN
        fixsyms
        jchanged := 0
      FI
    FI
    setsect(old)
  END jumpopt

  ! jumpopt for every section (at the end of pass 1). !
  jumpall PROCEDURE
  LOCAL
    n BYTE
  ENTRY
    n := 0
    DO
      jumpopt(n)
      sects[n].i := 0
      n += 1
      IF n = nsects THEN EXIT FI
    OD
  END jumpall

  ! A jump to t with the condition c2 (condcode) and the opcode c3: short or long when that is known, else (and
    not -j) a new open jump label and record %27; returns the place symbol of the label (0 when none). a4: an
    offset added to the target. !
  jump PROCEDURE (t WORD, c2 BYTE, c3 BYTE, a4 WORD) RETURNS (r WORD)
  LOCAL
    lab WORD
    sz WORD
    p PSYM
    k BYTE
    e INTEGER
    d INTEGER
    w INTEGER
  ENTRY
    w := 2
    IF segmode <> 0 THEN w := 4 FI
    r := 0
    k := kindof(t, absmode AND 1)
    IF k = 3 THEN
      p := basetype(t)
      d := INTEGER (p^.vlo + a4 - curpc)
      e := (INTEGER p^.grp - INTEGER sects[cursect].g) * w + d
      k := jumpsize(d, e, c3)
    FI
    IF k
    CASE 1 THEN shortjmp(c2, c3)
    CASE 2 THEN longjmp(c2, c3)
    ELSE
      IF jflag = 0 THEN
        IF sects[cursect].g = %FF THEN jumpopt(cursect) FI
      ELSE
        longjmp(c2, c3)
        RETURN
      FI
      lab := newlabel
      p := symaddr(lab)
      r := p^.vhi
      p := symaddr(r)
      p^.attr := c3
      sz := WORD jshortsz[p^.grp]
      p := symaddr(p^.vhi)
      p^.vhi := t
      curpc := alignpc(curpc, %74)
      advpc(sz)
      outcw(%27, lab)
      IF c2 = TRUE THEN
        outb(2)
        out2(%20, condcode)
      ELSE
        outb(1)
      FI
    FI
  END jump

  ! An unconditional JPR to t (the jumps of DO, EXIT, REPEAT, IF) and record %23 of the target. !
  jmpdir PROCEDURE (t WORD, c BYTE)
  LOCAL
    x WORD
  ENTRY
    x := jump(t, c, %DA, 0)
    outcw(%23, t)
  END jmpdir

  ! A jump with condition and offset a4; with an offset the place records a symbol of kind %82 for it. !
  jmpcond PROCEDURE (t WORD, c2 BYTE, c3 BYTE, a4 WORD)
  LOCAL
    r WORD
    lab WORD
    p PSYM
  ENTRY
    r := jump(t, c2, c3, a4)
    IF a4 <> 0 THEN
      IF r <> 0 THEN
        lab := newsym
        p := symaddr(lab)
        p^.kind := %82
        p^.attr := 0
        p^.vhi := 0
        p^.vlo := a4
        p := symaddr(symaddr(r)^.vhi)
        p^.vlo := lab
      FI
      flush
    ELSE
      outcw(%23, t)
    FI
  END jmpcond

  ! JPR and CALLR (op %DA, %DB), the instructions whose size the assembler chooses: an optional condition code
    (not for CALLR), then the target; error %5C (and a dummy instruction) for a wrong operand. !
  jmpop PROCEDURE (op BYTE)
  LOCAL
    f BYTE
    ok BYTE
    b WORD
    c WORD
    a WORD
  ENTRY
    f := 0
    advance
    IF tkind = %58 THEN
      IF op = %DB THEN
        dummyins
        error(%5C)
        RETURN
      FI
      condcode := BYTE tval
      advance
      f := TRUE
    FI
    ok, a, b, c := operand3
    IF ok <> TRUE THEN
      dummyins
      error(%5C)
    ELSE
      jmpcond(a, f, op, c)
    FI
  END jmpop
END jumps
