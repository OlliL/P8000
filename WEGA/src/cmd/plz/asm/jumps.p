! jumps.p: /bin/as 0x3212..0x47b0 (PLZ/SYS), the second module of the overlay of pass 1, with its data 0x5bae..0x5c8a:
  the jump optimizer of pass 1. A jump to a label of the same section is short (jr, djnz) when the distance allows it;
  jumpopt sizes every jump of a section (relax, recheck, growall), fill adds up what the long ones grow by, fixsyms
  moves the labels behind them; jump, jmpdir, jmpcond and jmpop are what the parser calls for JP, JR, DJNZ, CALL.
  Names are guesses; names of variables of other modules are placeholders (xADDR), so are the procedures (pADDR). !

jumps MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0
  UNIX := 1
  MA := 4
  MB := 8
  MC := 1

TYPE
  SYM RECORD [kind f1 BYTE f2 f4 WORD f6 len BYTE]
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
  p658e PROCEDURE (WORD)
  p651e PROCEDURE (BYTE WORD)
  p64d6 PROCEDURE (BYTE BYTE)
  PUTSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  p57ba PROCEDURE RETURNS (WORD)
  ladd PROCEDURE (PW PW PW)
  p6468 PROCEDURE (BYTE)
  p52b0 PROCEDURE (WORD) RETURNS (PWT WORD)
  sects ARRAY [15 SECT]
  tflag BYTE
  x58c9 BYTE
  x57e6 ARRAY [4 BYTE]
  x58ca ARRAY [4 BYTE]
  x5a18 BYTE
  x5a4c WORD
  x5a52 BYTE
  x57ea WORD
  x58f6 BYTE
  x5a08 BYTE
  x5a0e WORD
  p31a4 PROCEDURE
  p50d2 PROCEDURE
  p668c PROCEDURE
  p79fe PROCEDURE RETURNS (BYTE WORD WORD WORD)
  x57ec BYTE
  jflag BYTE
  p312a PROCEDURE (WORD WORD) RETURNS (WORD)
  x5ca3 BYTE
  p9be2 PROCEDURE (BYTE)
  p6744 PROCEDURE (BYTE)
  p9b76 PROCEDURE (WORD)
  p47d8 PROCEDURE
  wtab ARRAY [2 WORD]
  x5a74 BYTE

GLOBAL
  x5bae WORD
  x5bb0 PJ
  x5bb2 BYTE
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
      CASE %6E %6D %70 %72 %6F %71 %6C THEN r := basetype(r^.f4)
    FI
  END basetype

  kindof PROCEDURE (t WORD, x BYTE) RETURNS (k BYTE)
  LOCAL
    f BYTE
    p PSYM
  ENTRY
    p := basetype(t)
    f := p^.f1 AND (MA OR MB OR MC)
    k := 0
    IF (MA OR MB) AND f = MA THEN
      k := 3
      IF p^.f2 <> WORD x5a74 ORIF f AND MC <> x THEN k := 2 FI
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
    p658e(a)
    p651e(%16, c)
    IF b <> 0 THEN p64d6(%20, x5a18) FI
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
      IF x58c9 <> 0 THEN n := 6 ELSE n := 4 FI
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
    x5bb2 := TRUE
    r := p57ba
    b := p57ba
    c := p57ba
    p := symaddr(c)
    p^.kind := %81
    p^.f2 := %FF
    p^.f4 := %FF
    p^.f1 := 0
    p := symaddr(b)
    p^.kind := %80
    p^.f2 := c
    p^.f4 := x5a4c
    IF UNIX = 0 THEN
      p^.f6 := 0
    ELSE
      IF x58c9 = TRUE THEN p^.f6 := 2 ELSE p^.f6 := 1 FI
    FI
    p^.f1 := 0
    p := symaddr(r)
    p^.kind := %7F
    p^.f6 := sects[x5a74].g
    p^.f1 := x5a52 OR %40
    p^.f2 := b
    p^.f4 := %FF
    IF sects[x5a74].i = %FF THEN
      sects[x5a74].i := r
    ELSE
      p := symaddr(x5bc0[x5a74])
      p^.f4 := r
    FI
    sects[x5a74].g += 1
    x5bc0[x5a74] := r
  END newlabel

  haslabels PROCEDURE
  ENTRY
    IF sects[x5a74].g > 0 THEN x5bb2 := TRUE ELSE x5bb2 := FALSE FI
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
    IF p^.f4 <> %FF THEN
      p := symaddr(p^.f4)
      w := #p^.f2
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
    p := symaddr(sects[x5a74].i)
    m := FALSE
    DO
      nx := p^.f4
      p := symaddr(p^.f2)
      v := p^.f4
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
          total += WORD (x57e6[p^.f6] - x58ca[p^.f6])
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
    nx := sects[x5a74].i
    w := 2
    IF x58c9 <> 0 THEN w := 4 FI
    x5bb8 := 0
    x5bbc := 0
    DO
      cur := nx
      IF cur = %FF THEN EXIT FI
      p := symaddr(cur)
      d := - INTEGER p^.f6
      nx := p^.f4
      f := p^.f1 AND 1
      p := symaddr(p^.f2)
      base := p^.f4
      t := p^.f2
      ty := symaddr(t)^.f2
      p := basetype(ty)
      s := p^.f4
      d += INTEGER p^.f6
      IF kindof(ty, f) <> 3 THEN
        x5bb0^[n].f2 := %FFFF
      ELSE
        ok, v := fits(t, s)
        IF ok = 0 THEN
          x5bb0^[n].f2 := %FFFF
        ELSE
          delta := INTEGER (v - base)
          e := d * w + delta
          p := symaddr(symaddr(cur)^.f2)
          IF jumpsize(delta, e, p^.f1)
          CASE 2 THEN x5bb0^[n].f2 := %FFFF
          CASE 1 THEN x5bb0^[n].f0 := 0
          CASE 3 THEN x5bb0^[n].f0 := delta
          FI
        FI
      FI
      n += 1
    OD
    n := 0
    p := symaddr(sects[x5a74].i)
    DO
      nx := p^.f4
      p := symaddr(p^.f2)
      base := p^.f4
      p := symaddr(p^.f2)
      p := basetype(p^.f2)
      IF x5bb0^[n].f2 <> %FFFF ANDIF x5bb0^[n].f0 <> 0 THEN
        v := p^.f4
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
    p^.f1 := p^.f1 XOR %40 OR %80
    p := symaddr(p^.f2)
    delta := x57e6[p^.f6] - x58ca[p^.f6]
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
    p := symaddr(sects[x5a74].i)
    r := TRUE
    IF x5bae = 0 THEN
      x5bbe, x5bae := p52b0(WORD x5bde * 2)
      IF x5bae = 0 THEN
        r := FALSE
        RETURN
      FI
      x5bb4 := x5bbe
    ELSE
      x5bb4 := PWT (x5bb0)
    FI
    DO
      nx := p^.f4
      IF p^.f1 AND %80 <> 0 THEN
        p := symaddr(p^.f2)
        sum += WORD (x57e6[p^.f6] - x58ca[p^.f6])
      FI
      x5bb4^[n] := sum
      IF nx = %FF THEN EXIT FI
      n += 1
      p := symaddr(nx)
    OD
    p6468(%2B)
    p6468(x5a74)
    sects[x5a74].i := %FF
    sects[x5a74].g := 0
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
    cur := sects[x5a74].i
    p := symaddr(cur)
    DO
      nx := p^.f4
      IF p^.f1 AND %80 = 0 THEN
        IF inrange(x5bb0^[n].f0, symaddr(p^.f2)^.f1) = 0 THEN
          chg := TRUE
          setlong(n, cur)
          x5bb6 := TRUE
        FI
      FI
      IF nx = %FF THEN
        IF chg = 0 THEN EXIT FI
        chg := 0
        n := 0
        cur := sects[x5a74].i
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
    cur := sects[x5a74].i
    p := symaddr(cur)
    DO
      nx := p^.f4
      u := p^.f2
      p := symaddr(u)
      base := p^.f4
      t := p^.f2
      f := p^.f1
      p := symaddr(t)
      p := basetype(p^.f2)
      IF x5bb0^[n].f2 <> %FFFF THEN
        v := p^.f4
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
      IF cur >= x57ea THEN EXIT FI
      p := symaddr(cur)
      IF p^.kind
      CASE %6B THEN
        IF p^.f1 AND (x5a52 OR MA) <> 0 ANDIF p^.f2 = WORD x5a74 ANDIF p^.f6 <> 0 THEN
          p^.f4 += x5bb4^[p^.f6 - 1]
          p^.f6 := 0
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
    IF x58f6 <> 0 THEN x5c0e, x5c0d := PUTSEQ(2, #msgnosp[0], 43) FI
    p := symaddr(sects[x5a74].i)
    DO
      nx := p^.f4
      p^.f1 := p^.f1 XOR %40 OR %80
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
    IF x5ca3 <> 0 THEN RETURN FI
    old := x5a74
    p9be2(s)
    IF sects[x5a74].i = %FF THEN
      p9be2(old)
      RETURN
    FI
    IF x58f6 <> 0 THEN x5c0e, x5c0d := PUTSEQ(2, #msgcall[0], 27) FI
    x5bde := sects[x5a74].g
    x5bb6 := 0
    x5be0 := WORD x5bde * 6
    x5bbe, x5bae := p52b0(x5be0)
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
        x5bbe, x5bae := p52b0((x5bb8 + x5bbc) * 4 + x5be0)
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
      p6744(%E7)
      IF x5a08 <> %7D THEN p47d8 FI
    ELSE
      p9b76(x5bb4^[x5bde - 1])
      IF x5a74 = old THEN
        p658e(0)
        x5bb2 := 0
      FI
      IF x5bb6 = TRUE THEN
        fixsyms
        x5bb6 := 0
      FI
    FI
    p9be2(old)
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
      IF n = x57ec THEN EXIT FI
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
    IF x58c9 <> 0 THEN w := 4 FI
    r := 0
    k := kindof(t, x5a52 AND 1)
    IF k = 3 THEN
      p := basetype(t)
      d := INTEGER (p^.f4 + a4 - x5a4c)
      e := (INTEGER p^.f6 - INTEGER sects[x5a74].g) * w + d
      k := jumpsize(d, e, c3)
    FI
    IF k
    CASE 1 THEN longjmp(c2, c3)
    CASE 2 THEN shortjmp(c2, c3)
    ELSE
      IF jflag = 0 THEN
        IF sects[x5a74].g = %FF THEN jumpopt(x5a74) FI
      ELSE
        shortjmp(c2, c3)
        RETURN
      FI
      lab := newlabel
      p := symaddr(lab)
      r := p^.f2
      p := symaddr(r)
      p^.f1 := c3
      sz := WORD x58ca[p^.f6]
      p := symaddr(p^.f2)
      p^.f2 := t
      x5a4c := p312a(x5a4c, %74)
      p658e(sz)
      p651e(%27, lab)
      IF c2 = TRUE THEN
        p6468(2)
        p64d6(%20, x5a18)
      ELSE
        p6468(1)
      FI
    FI
  END jump
  jmpdir PROCEDURE (t WORD, c BYTE)
  LOCAL
    x WORD
  ENTRY
    x := jump(t, c, %DA, 0)
    p651e(%23, t)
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
        lab := p57ba
        p := symaddr(lab)
        p^.kind := %82
        p^.f1 := 0
        p^.f2 := 0
        p^.f4 := a4
        p := symaddr(symaddr(r)^.f2)
        p^.f4 := lab
      FI
      p668c
    ELSE
      p651e(%23, t)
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
    p50d2
    IF x5a08 = %58 THEN
      IF op = %DB THEN
        p31a4
        p6744(%5C)
        RETURN
      FI
      x5a18 := BYTE x5a0e
      p50d2
      f := TRUE
    FI
    ok, a, b, c := p79fe
    IF ok <> TRUE THEN
      p31a4
      p6744(%5C)
    ELSE
      jmpcond(a, f, op, c)
    FI
  END jmpop
END jumps
