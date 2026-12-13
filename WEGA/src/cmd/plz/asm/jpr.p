! jpr.p: /bin/as 0x31a4..0x47b0 (PLZ/SYS), module jpr of the overlay of pass 1 (u8as: e.jpr.o), with its data
  0x5bae..0x5c8a: the jump optimizer: a dummy instruction, the range of a jump, the jumps and their labels, the
  relaxation of JR/JP and DJNZ, the jump directives !

jpr MODULE

CONSTANT
  CR := %0D
  TRUE := %FF
  FALSE := 0
  UNIX := 1
  MA := 4
  MB := 8
  MC := 1

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  PW ^WORD
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]
  PQ ^Q
  Q RECORD [link PQ RET_BYTE BYTE]
  QTAB ARRAY [1 Q]
  PQT ^QTAB
  JREC RECORD [dist INTEGER grow WORD between PQ]
  JTAB ARRAY [1 JREC]
  PJ ^JTAB
  WTAB ARRAY [1 WORD]
  PWT ^WTAB

EXTERNAL
  iputbyte PROCEDURE (BYTE)
  PUTSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  RET_BYTE WORD
  nextpos WORD
  sectab ARRAY [15 SECT]
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  error PROCEDURE (BYTE)
  advance PROCEDURE
  advpc PROCEDURE (WORD)
  outcw PROCEDURE (BYTE WORD)
  wtab ARRAY [2 WORD]
  iputbyteval PROCEDURE (BYTE BYTE)
  newsymbol PROCEDURE RETURNS (WORD)
  ladd PROCEDURE (PW PW PW)
  borrowsym PROCEDURE (WORD) RETURNS (PWT WORD)
  trace BYTE
  segmode BYTE
  longtable ARRAY [4 BYTE]
  shorttable ARRAY [4 BYTE]
  condcode BYTE
  lc WORD
  locmode BYTE
  tok BYTE
  slocation WORD
  iputopr PROCEDURE
  operand3 PROCEDURE RETURNS (BYTE WORD WORD WORD)
  nextsect BYTE
  jflag BYTE
  alignpc PROCEDURE (WORD WORD) RETURNS (WORD)
  ovfdone BYTE
  intupdatelc PROCEDURE (BYTE)
  addtolc PROCEDURE (WORD)
  symovf PROCEDURE
  sc BYTE
  sum PROCEDURE RETURNS (BYTE)

GLOBAL
  ! A dummy instruction of 4 bytes (record %16 0) after an error. !
  dummyins PROCEDURE
  ENTRY
    advpc(4)
    outcw(%16, 0)
  END dummyins

  ! Whether the distance d fits the short form: -254..256 for JPR (%DA, JR), -4092..4098 for CALLR (CALR). !
  inrange PROCEDURE (d INTEGER, op BYTE) RETURNS (r BYTE)
  ENTRY
    r := FALSE
    IF op = %DA THEN
      IF d >= -254 ANDIF d <= 256 THEN r := TRUE FI
    ELSE
      IF d >= -4092 ANDIF d <= 4098 THEN r := TRUE FI
    FI
  END inrange
  jmemlen WORD
  jtab PJ
  jprflag BYTE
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
      IF p^.vhi <> WORD sc ORIF f AND MC <> x THEN k := 2 FI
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
    IF b <> 0 THEN iputbyteval(%20, condcode) FI
  END emit

  ! The long form of JPR (%DA: JP, opcode %B5 with a condition, %B8 without) or CALLR (CALL, %27): 4 bytes (6
    segmented); with -t the message. !
  longjmp PROCEDURE (c BYTE, op BYTE)
  LOCAL
    opc WORD
    n WORD
  ENTRY
    IF trace <> 0 THEN tcnt, trc := PUTSEQ(2, #msglong[0], 21) FI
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
    IF trace <> 0 THEN tcnt, trc := PUTSEQ(2, #msgshort[0], 22) FI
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
    jprflag := TRUE
    r := newsymbol
    b := newsymbol
    c := newsymbol
    p := symaddr(c)
    p^.kind := %81
    p^.vhi := %FF
    p^.vlo := %FF
    p^.attr := 0
    p := symaddr(b)
    p^.kind := %80
    p^.vhi := c
    p^.vlo := lc
    IF UNIX = 0 THEN
      p^.grp := 0
    ELSE
      IF segmode = TRUE THEN p^.grp := 2 ELSE p^.grp := 1 FI
    FI
    p^.attr := 0
    p := symaddr(r)
    p^.kind := %7F
    p^.grp := sectab[sc].g
    p^.attr := locmode OR %40
    p^.vhi := b
    p^.vlo := %FF
    IF sectab[sc].i = %FF THEN
      sectab[sc].i := r
    ELSE
      p := symaddr(lastjlab[sc])
      p^.vlo := r
    FI
    sectab[sc].g += 1
    lastjlab[sc] := r
  END newlabel

  ! jprflag: whether the current section has open jumps. !
  haslabels PROCEDURE
  ENTRY
    IF sectab[sc].g > 0 THEN jprflag := TRUE ELSE jprflag := FALSE FI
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
    p := symaddr(sectab[sc].i)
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
          q^.RET_BYTE := n
          total += WORD (longtable[p^.grp] - shorttable[p^.grp])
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
    nx := sectab[sc].i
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
    p := symaddr(sectab[sc].i)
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
    delta := longtable[p^.grp] - shorttable[p^.grp]
    DO
      q := jtab^[n].between
      DO
        IF q = NIL THEN EXIT FI
        IF q^.RET_BYTE = c THEN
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
    p := symaddr(sectab[sc].i)
    r := TRUE
    IF jmemlen = 0 THEN
      jmem, jmemlen := borrowsym(WORD njumps * 2)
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
        sum += WORD (longtable[p^.grp] - shorttable[p^.grp])
      FI
      growtab^[n] := sum
      IF nx = %FF THEN EXIT FI
      n += 1
      p := symaddr(nx)
    OD
    iputbyte(%2B)
    iputbyte(sc)
    sectab[sc].i := %FF
    sectab[sc].g := 0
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
    cur := sectab[sc].i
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
        cur := sectab[sc].i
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
    cur := sectab[sc].i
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
      IF cur >= nextpos THEN EXIT FI
      p := symaddr(cur)
      IF p^.kind
      CASE %6B THEN
        IF p^.attr AND (locmode OR MA) <> 0 ANDIF p^.vhi = WORD sc ANDIF p^.grp <> 0 THEN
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
    IF trace <> 0 THEN tcnt, trc := PUTSEQ(2, #msgnosp[0], 43) FI
    p := symaddr(sectab[sc].i)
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
    old := sc
    intupdatelc(s)
    IF sectab[sc].i = %FF THEN
      intupdatelc(old)
      RETURN
    FI
    IF trace <> 0 THEN tcnt, trc := PUTSEQ(2, #msgcall[0], 27) FI
    njumps := sectab[sc].g
    jchanged := 0
    jtabsz := WORD njumps * 6
    jmem, jmemlen := borrowsym(jtabsz)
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
        jmem, jmemlen := borrowsym((qmiss + qn) * 4 + jtabsz)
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
      IF tok <> %7D THEN symovf FI
    ELSE
      addtolc(growtab^[njumps - 1])
      IF sc = old THEN
        advpc(0)
        jprflag := 0
      FI
      IF jchanged = TRUE THEN
        fixsyms
        jchanged := 0
      FI
    FI
    intupdatelc(old)
  END jumpopt

  ! jumpopt for every section (at the end of pass 1). !
  jumpall PROCEDURE
  LOCAL
    n BYTE
  ENTRY
    n := 0
    DO
      jumpopt(n)
      sectab[n].i := 0
      n += 1
      IF n = nextsect THEN EXIT FI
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
    k := kindof(t, locmode AND 1)
    IF k = 3 THEN
      p := basetype(t)
      d := INTEGER (p^.vlo + a4 - lc)
      e := (INTEGER p^.grp - INTEGER sectab[sc].g) * w + d
      k := jumpsize(d, e, c3)
    FI
    IF k
    CASE 1 THEN shortjmp(c2, c3)
    CASE 2 THEN longjmp(c2, c3)
    ELSE
      IF jflag = 0 THEN
        IF sectab[sc].g = %FF THEN jumpopt(sc) FI
      ELSE
        longjmp(c2, c3)
        RETURN
      FI
      lab := newlabel
      p := symaddr(lab)
      r := p^.vhi
      p := symaddr(r)
      p^.attr := c3
      sz := WORD shorttable[p^.grp]
      p := symaddr(p^.vhi)
      p^.vhi := t
      lc := alignpc(lc, %74)
      advpc(sz)
      outcw(%27, lab)
      IF c2 = TRUE THEN
        iputbyte(2)
        iputbyteval(%20, condcode)
      ELSE
        iputbyte(1)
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
        lab := newsymbol
        p := symaddr(lab)
        p^.kind := %82
        p^.attr := 0
        p^.vhi := 0
        p^.vlo := a4
        p := symaddr(symaddr(r)^.vhi)
        p^.vlo := lab
      FI
      iputopr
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
    IF tok = %58 THEN
      IF op = %DB THEN
        dummyins
        error(%5C)
        RETURN
      FI
      condcode := BYTE slocation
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
END jpr
