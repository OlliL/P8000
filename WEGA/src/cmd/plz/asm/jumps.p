! jumps.p: /bin/as 0x3212..0x47b0 (PLZ/SYS), the second module of the overlay of pass 1, with its data 0x5bae..0x5c8a:
  the jump optimizer of pass 1. A jump to a label of the same section is short (jr, djnz) when the distance allows it;
  jumpopt sizes every jump of a section (relax, recheck, growall), fill adds up what the long ones grow by, fixsyms
  moves the labels behind them; jump, jmpdir, jmpcond and jmpop are what the parser calls for JP, JR, DJNZ, CALL.
  Names are guesses; names of variables of other modules are placeholders (xADDR). !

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
  JREC RECORD [f0 INTEGER f2 WORD f4 PQ]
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
  x57e6 ARRAY [4 BYTE]
  x58ca ARRAY [4 BYTE]
  x5a18 BYTE
  curpc WORD
  absmode BYTE
  symtop WORD
  tkind BYTE
  tval WORD
  p31a4 PROCEDURE
  advance PROCEDURE
  flush PROCEDURE
  operand3 PROCEDURE RETURNS (BYTE WORD WORD WORD)
  nsects BYTE
  jflag BYTE
  p312a PROCEDURE (WORD WORD) RETURNS (WORD)
  ovfdone BYTE
  setsect PROCEDURE (BYTE)
  error PROCEDURE (BYTE)
  addpc PROCEDURE (WORD)
  symovf PROCEDURE
  wtab ARRAY [2 WORD]
  cursect BYTE

GLOBAL
  x5bae WORD
  x5bb0 PJ
  jlabels BYTE
  x5bb4 PWT
  x5bb6 BYTE
  x5bb8 WORD
  x5bba PQT
  x5bbc WORD
  x5bbe PWT
  x5bc0 ARRAY [15 WORD] := [%FFFF ...]
  x5bde BYTE
  x5be0 WORD

INTERNAL
  msglong ARRAY [* BYTE] := ' !=== long jump ===! '
  msgshort ARRAY [* BYTE] := ' !=== short jump ===! '
  x5c0d BYTE
  x5c0e WORD
  msgnosp ARRAY [* BYTE] := '!=== Jump opt: no space, all set long ===!%R'
  msgcall ARRAY [* BYTE] := '%R!=== Jump opt called ===!%R'

GLOBAL
  basetype PROCEDURE (t WORD) RETURNS (r PSYM)
  ENTRY
    r := symaddr(t)
    IF r^.kind
      CASE %6E %6D %70 %72 %6F %71 %6C THEN r := basetype(r^.vlo)
    FI
  END basetype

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

  jumpsize PROCEDURE (a INTEGER, b INTEGER, op BYTE) RETURNS (k BYTE)
  ENTRY
    k := 2
    IF inrange(a, op) <> 0 THEN
      k := 1
      IF inrange(b, op) = 0 THEN k := 3 FI
    FI
  END jumpsize

  emit PROCEDURE (a WORD, b BYTE, c WORD)
  ENTRY
    advpc(a)
    outcw(%16, c)
    IF b <> 0 THEN out2(%20, x5a18) FI
  END emit

  longjmp PROCEDURE (c BYTE, op BYTE)
  LOCAL
    opc WORD
    n WORD
  ENTRY
    IF tflag <> 0 THEN x5c0e, x5c0d := PUTSEQ(2, #msglong[0], 21) FI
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

  shortjmp PROCEDURE (c BYTE, op BYTE)
  LOCAL
    opc WORD
    n WORD
  ENTRY
    IF tflag <> 0 THEN x5c0e, x5c0d := PUTSEQ(2, #msgshort[0], 22) FI
    opc := %29
    IF op = %DA THEN
      IF c <> 0 THEN opc := %BA ELSE opc := %BB FI
    FI
    emit(2, c, opc)
  END shortjmp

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
      p := symaddr(x5bc0[cursect])
      p^.vlo := r
    FI
    sects[cursect].g += 1
    x5bc0[cursect] := r
  END newlabel

  haslabels PROCEDURE
  ENTRY
    IF sects[cursect].g > 0 THEN jlabels := TRUE ELSE jlabels := FALSE FI
  END haslabels

  allocq PROCEDURE RETURNS (a PQ, f BYTE)
  ENTRY
    a := #x5bba^[x5bbc]
    IF (x5bbc + 1) * 4 + x5be0 > x5bae THEN
      f := TRUE
      x5bb8 += 1
    ELSE
      f := FALSE
      x5bbc += 1
    FI
  END allocq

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
          total += WORD (x57e6[p^.grp] - x58ca[p^.grp])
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
    x5bb8 := 0
    x5bbc := 0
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
        x5bb0^[n].f2 := %FFFF
      ELSE
        ok, v := fits(t, s)
        IF ok = 0 THEN
          x5bb0^[n].f2 := %FFFF
        ELSE
          delta := INTEGER (v - base)
          e := d * w + delta
          p := symaddr(symaddr(cur)^.vhi)
          IF jumpsize(delta, e, p^.attr)
          CASE 2 THEN x5bb0^[n].f2 := %FFFF
          CASE 1 THEN x5bb0^[n].f0 := 0
          CASE 3 THEN x5bb0^[n].f0 := delta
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
      IF x5bb0^[n].f2 <> %FFFF ANDIF x5bb0^[n].f0 <> 0 THEN
        v := p^.vlo
        x5bb0^[n].f4, x5bb0^[n].f2, r := chain(base, v)
      FI
      IF nx = %FF THEN EXIT FI
      p := symaddr(nx)
      n += 1
    OD
  END relax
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
    delta := x57e6[p^.grp] - x58ca[p^.grp]
    DO
      q := x5bb0^[n].f4
      DO
        IF q = NIL THEN EXIT FI
        IF q^.cnt = c THEN
          IF x5bb0^[n].f0 < 0 THEN
            x5bb0^[n].f0 -= INTEGER delta
          ELSE
            x5bb0^[n].f0 += INTEGER delta
          FI
          EXIT
        FI
        q := q^.link
      OD
      IF n = x5bde - 1 THEN EXIT FI
      n += 1
    OD
  END setlong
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
    IF x5bae = 0 THEN
      x5bbe, x5bae := alloc(WORD x5bde * 2)
      IF x5bae = 0 THEN
        r := FALSE
        RETURN
      FI
      x5bb4 := x5bbe
    ELSE
      x5bb4 := PWT (x5bb0)
    FI
    DO
      nx := p^.vlo
      IF p^.attr AND %80 <> 0 THEN
        p := symaddr(p^.vhi)
        sum += WORD (x57e6[p^.grp] - x58ca[p^.grp])
      FI
      x5bb4^[n] := sum
      IF nx = %FF THEN EXIT FI
      n += 1
      p := symaddr(nx)
    OD
    outb(%2B)
    outb(cursect)
    sects[cursect].i := %FF
    sects[cursect].g := 0
  END fill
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
        IF inrange(x5bb0^[n].f0, symaddr(p^.vhi)^.attr) = 0 THEN
          chg := TRUE
          setlong(n, cur)
          x5bb6 := TRUE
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
      IF x5bb0^[n].f2 <> %FFFF THEN
        v := p^.vlo
        IF base >= v THEN
          ok, v := fits(t, v)
          base += x5bb0^[n].f2
        ELSE
          ok, v := fits(t, x5bb0^[n].f2 + v)
        FI
        IF inrange(x5bb0^[n].f0, f) = 0 ANDIF inrange(INTEGER (v - base), f) = TRUE THEN
          setlong(n, cur)
          x5bb6 := TRUE
        FI
      ELSE
        setlong(n, cur)
        x5bb6 := TRUE
      FI
      IF nx = %FF THEN EXIT FI
      cur := nx
      p := symaddr(nx)
      n += 1
    OD
  END recheck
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
          p^.vlo += x5bb4^[p^.grp - 1]
          p^.grp := 0
        FI
      FI
      cur += (WORD (p^.len AND %7F) + 8 + 1) / 2
    OD
  END fixsyms

  alllong PROCEDURE
  LOCAL
    p PSYM
    nx WORD
  ENTRY
    IF tflag <> 0 THEN x5c0e, x5c0d := PUTSEQ(2, #msgnosp[0], 43) FI
    p := symaddr(sects[cursect].i)
    DO
      nx := p^.vlo
      p^.attr := p^.attr XOR %40 OR %80
      IF nx = %FF THEN EXIT FI
      p := symaddr(nx)
    OD
    x5bb6 := TRUE
  END alllong

  clrtab PROCEDURE
  LOCAL
    n BYTE
  ENTRY
    n := 0
    DO
      x5bb0^[n].f0 := 0
      x5bb0^[n].f2 := 0
      x5bb0^[n].f4 := NIL
      IF n = x5bde - 1 THEN EXIT FI
      n += 1
    OD
  END clrtab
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
    IF tflag <> 0 THEN x5c0e, x5c0d := PUTSEQ(2, #msgcall[0], 27) FI
    x5bde := sects[cursect].g
    x5bb6 := 0
    x5be0 := WORD x5bde * 6
    x5bbe, x5bae := alloc(x5be0)
    DO
      IF x5bae = 0 THEN
        alllong
        EXIT
      FI
      x5bb0 := PJ (x5bbe)
      clrtab
      x5bba := PQT (#x5bb0^[x5bde])
      r := relax
      IF r = 0 THEN
        x5bbe, x5bae := alloc((x5bb8 + x5bbc) * 4 + x5be0)
        IF x5bae = 0 THEN
          alllong
          EXIT
        FI
        x5bb0 := PJ (x5bbe)
        clrtab
        x5bba := PQT (#x5bb0^[x5bde])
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
      addpc(x5bb4^[x5bde - 1])
      IF cursect = old THEN
        advpc(0)
        jlabels := 0
      FI
      IF x5bb6 = TRUE THEN
        fixsyms
        x5bb6 := 0
      FI
    FI
    setsect(old)
  END jumpopt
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
      sz := WORD x58ca[p^.grp]
      p := symaddr(p^.vhi)
      p^.vhi := t
      curpc := p312a(curpc, %74)
      advpc(sz)
      outcw(%27, lab)
      IF c2 = TRUE THEN
        outb(2)
        out2(%20, x5a18)
      ELSE
        outb(1)
      FI
    FI
  END jump
  jmpdir PROCEDURE (t WORD, c BYTE)
  LOCAL
    x WORD
  ENTRY
    x := jump(t, c, %DA, 0)
    outcw(%23, t)
  END jmpdir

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
        p31a4
        error(%5C)
        RETURN
      FI
      x5a18 := BYTE tval
      advance
      f := TRUE
    FI
    ok, a, b, c := operand3
    IF ok <> TRUE THEN
      p31a4
      error(%5C)
    ELSE
      jmpcond(a, f, op, c)
    FI
  END jmpop
END jumps
