! types.p: /bin/as 0x89cc..0x98b4 (PLZ/SYS), the twelfth module of the overlay of pass 1, with its selects
  0x6240..0x62b4: the declarations of data and procedures: ARRAY and RECORD types (arraytype, recordec), a
  declaration with its initial values (vardecl, idalloc, initvar), EXTERNAL names (labeldec), a PROCEDURE (procdef) and
  the declarations of a module (decls). Its bounds are a guess (idalloc calls 0x98b4, so that is another module).
  Names are ours (3.1b), the data: DATA.md. !

types MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  LW ARRAY [2 WORD]
  PLW ^LW
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]
  PREC ^REC
  REC RECORD [a WORD b WORD c PREC]

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  newsymbol PROCEDURE RETURNS (WORD)
  getsize PROCEDURE (WORD BYTE) RETURNS (WORD)
  needalign PROCEDURE (WORD) RETURNS (BYTE)
  alignpc PROCEDURE (WORD WORD) RETURNS (WORD)
  error PROCEDURE (BYTE)
  eolerror PROCEDURE (BYTE)
  advance PROCEDURE
  outpc PROCEDURE
  skip1 PROCEDURE
  constexpr PROCEDURE (PLW) RETURNS (BYTE)
  names PROCEDURE (BYTE) RETURNS (WORD)
  isdef PROCEDURE (WORD) RETURNS (BYTE)
  findtype PROCEDURE (WORD) RETURNS (BYTE)
  typespec PROCEDURE RETURNS (WORD)
  initb PROCEDURE
  allocword PROCEDURE
  alloclong PROCEDURE
  recordinit PROCEDURE (WORD)
  initarr PROCEDURE (WORD)
  initexpr PROCEDURE RETURNS (BYTE)
  locals PROCEDURE
  datasect PROCEDURE (BYTE)
  directive PROCEDURE
  datastmt PROCEDURE
  iscond PROCEDURE RETURNS (BYTE)
  iputeols PROCEDURE
  jumpopt PROCEDURE (BYTE)
  line PROCEDURE
  localdelete PROCEDURE
  deflabel PROCEDURE
  labelscan PROCEDURE
  getsym PROCEDURE RETURNS (WORD)
  freesym PROCEDURE (WORD)
  symptr PSYM
  curid WORD
  curprocid WORD
  deflabfound BYTE
  tokbuf BYTE
  nrecs BYTE
  sectab ARRAY [15 SECT]
  typ BYTE
  tok BYTE
  nexttok BYTE
  emptybrks BYTE
  lastlabelid WORD
  lastlocal WORD
  lc WORD
  localdecl BYTE
  locmode BYTE
  initmode BYTE
  nostars BYTE
  sc BYTE
  sflag BYTE
  stararray BYTE
  newnames BYTE
  recs ARRAY [20 REC]
  lastrec PREC

GLOBAL

  ! ARRAY [dim dim .. type]: the dimensions (kind %7A, linked; the size of each counted from the right), * for an
    open first dimension (stararray, only where nostars allows it); the type t becomes kind %76 (vhi the element
    type, vlo the dimensions). !
  arraytype PROCEDURE (t WORD)
  LOCAL
    et WORD
    ok BYTE
    cur WORD
    nx WORD
    dim WORD
    prev WORD
    unused WORD
    p PSYM
    v LW
  ENTRY
    IF stararray = %FF THEN eolerror(%42) FI
    advance
    IF tok <> %8B THEN eolerror(%2B) FI
    advance
    cur := 0
    DO
      prev := cur
      ok := constexpr(#v)
      IF ok = %FF THEN
        IF tok = %87 ANDIF nostars <> %FF THEN
          stararray := TRUE
          nostars := TRUE
          advance
          v[1] := 0
        ELSE
          IF tok = %87 THEN eolerror(%3F) FI
          IF typ = %54 THEN eolerror(%32) FI
          IF cur <> 0 THEN EXIT FI
          v[1] := 0
          eolerror(%41)
          IF tok <> %8C ANDIF nexttok <> %8C THEN advance FI
        FI
      FI
      cur := newsymbol
      p := symaddr(cur)
      p^.kind := %7A
      p^.attr := 0
      p^.vhi := v[1]
      p^.vlo := prev
    OD
    prev := 0
    v[1] := 1
    DO
      dim := p^.vhi
      v[1] := v[1] * dim
      p^.vhi := v[1]
      nx := p^.vlo
      p^.vlo := prev
      prev := cur
      cur := nx
      IF cur = 0 THEN EXIT FI
      p := symaddr(cur)
    OD
    nostars := TRUE
    et := typespec
    advance
    p := symaddr(t)
    p^.kind := %76
    p^.attr := 0
    p^.vhi := et
    p^.vlo := prev
    IF tok <> %8C THEN eolerror(%2A) FI
  END arraytype

  ! RECORD [names type ..]: the fields (offsets, aligned when their type needs it) and the size; the type t
    becomes kind %7E. !
  recordec PROCEDURE (t WORD)
  LOCAL
    n WORD
    first WORD
    sz WORD
    cur WORD
    et WORD
    old WORD
    nx WORD
    off WORD
    last WORD
    p PSYM
    nalign BYTE
  ENTRY
    IF stararray = %FF THEN eolerror(%42) FI
    advance
    IF tok <> %8B THEN eolerror(%2B) FI
    advance
    off := 0
    first := names(0)
    cur := first
    last := 0
    nalign := 0
    nostars := TRUE
    DO
      IF cur = 0 THEN EXIT FI
      et := typespec
      advance
      sz := getsize(et, 0)
      DO
        IF cur = 0 THEN EXIT FI
        IF needalign(et) <> 0 THEN
          nalign += 1
          off := alignpc(off, et)
        FI
        n := newsymbol
        p := symaddr(n)
        p^.kind := %7B
        p^.attr := 0
        p^.vhi := et
        p^.vlo := off
        off := off + sz
        p := symaddr(cur)
        nx := p^.vlo
        IF localdecl = %FF THEN
          old := cur
          cur := newsymbol
          p := symaddr(old)
          p^.attr := 0
          p^.kind := %6A
          p^.vhi := lastlocal
          p^.vlo := cur
          lastlocal := old
        FI
        p := symaddr(cur)
        p^.kind := %69
        p^.attr := 4
        last := cur
        cur := nx
        p^.vhi := n
      OD
      cur := names(0)
      p := symaddr(last)
      p^.vlo := cur
    OD
    p := symaddr(t)
    p^.kind := %77
    IF nalign = 0 THEN
      p^.kind := %7E
    ELSE
      IF off AND 1 <> 0 THEN off += 1 FI
    FI
    p^.attr := 0
    p^.vhi := off
    p^.vlo := first
    IF tok <> %8C THEN eolerror(%2A) FI
  END recordec

  ! The initial value of a variable of type t from the source (initmode): BYTE, WORD, LONG, a type name, an array
    or record in [ .. ] (emptybrks when ] comes early). !
  initvar PROCEDURE (t WORD)
  LOCAL
    p PSYM
    br BYTE
  ENTRY
    br := 0
    IF t
    CASE %73 THEN initb
    CASE %74 THEN allocword
    CASE %75 THEN alloclong
    ELSE
      p := symaddr(t)
      IF p^.kind = %78 THEN
        initvar(p^.vlo)
      ELSE
        IF p^.kind
        CASE %76 %77 %7E THEN
          IF tok = %8B THEN
            br := TRUE
            advance
          FI
          IF tok = %8C THEN emptybrks := TRUE FI
          IF p^.kind = %76 THEN initarr(t) ELSE recordinit(t) FI
          IF tok <> %8C ANDIF br = %FF THEN
            eolerror(%2A)
          ELSE
            IF tok = %8C THEN
              IF emptybrks = %FF THEN emptybrks := 0 FI
              IF br <> 0 THEN advance FI
            FI
          FI
        ELSE
          error(%FF)
        FI
      FI
    FI
  END initvar

  ! The label in front of a data declaration (lastlabelid, aliases followed) is moved to lc. !
  setlab PROCEDURE
  LOCAL
    p PSYM
  ENTRY
    IF lastlabelid <> 0 THEN
      p := symaddr(lastlabelid)
      DO
        IF p^.kind = %6B THEN
          p^.vlo := lc
          p^.grp := sectab[sc].g
          EXIT
        FI
        p := symaddr(p^.vlo)
      OD
    FI
  END setlab

  ! Declares the names of list with the type t: EXTERNAL (sflag 8) only the size; else the address in the current
    section (the address record once per declaration), the sflag bits, a copy for a LOCAL name (lastlocal); then the
    initial values. !
  idalloc PROCEDURE (list WORD, t WORD)
  LOCAL
    k BYTE
    n2 WORD
    f2v WORD
    n WORD
    f4v WORD
    unused BYTE
    first BYTE
    f1v BYTE
    cur WORD
    p PSYM
    kind BYTE
  ENTRY
    first := 0
    lastrec := #recs[0]
    DO
      IF lastrec^.a = list THEN first := TRUE FI
      p := symaddr(list)
      IF p = NIL THEN EXIT FI
      cur := list
      list := p^.vlo
      n := cur
      k := findtype(t)
      IF k
      CASE %76 %77 %7E THEN
        n := newsymbol
        p := symaddr(cur)
        IF k = %76 THEN p^.kind := %6F ELSE p^.kind := %71 FI
        p^.attr := 0
        p^.vhi := t
        p^.vlo := n
        p := symaddr(n)
        p^.attr := 0
      FI
      p := symaddr(n)
      p^.kind := %6B
      IF sflag = 8 THEN
        p^.attr := p^.attr AND NOT (%10 OR %80) OR sflag OR 4
        p^.vlo := getsize(t, 0)
        IF first = %FF THEN
          IF p^.vlo < lastrec^.b THEN p^.vlo := lastrec^.b FI
          first := 0
          IF lastrec^.c <> NIL THEN lastrec := lastrec^.c FI
        FI
        IF initmode <> 1 THEN
          eolerror(%52)
          skip1
        FI
      ELSE
        lc := alignpc(lc, t)
        IF newnames = %FF ANDIF sflag <> 8 THEN
          outpc
          newnames := 0
          IF lastlabelid <> 0 THEN setlab FI
        FI
        p := symaddr(n)
        p^.vlo := lc
        p^.vhi := WORD sc
        p^.grp := sectab[sc].g
        IF isdef(n) <> 0 THEN FI
        p^.attr := p^.attr AND NOT (8 OR %10 OR %80) OR 4 OR sflag OR locmode
        IF localdecl = %FF THEN
          p := symaddr(cur)
          kind := p^.kind
          f2v := p^.vhi
          f4v := p^.vlo
          f1v := p^.attr
          n2 := newsymbol
          p := symaddr(n2)
          p^.kind := kind
          p^.vhi := f2v
          p^.vlo := f4v
          p^.attr := f1v
          p := symaddr(cur)
          IF kind
          CASE %6F THEN p^.kind := %70
          CASE %71 THEN p^.kind := %72
          ELSE
            p^.kind := %6C
          FI
          p^.vlo := n2
          p^.attr := 0
          p^.vhi := lastlocal
          lastlocal := cur
        FI
        initvar(t)
      FI
    OD
  END idalloc

  ! type [:= init]: the kind of the initialisation (initmode 1 none, 2 a list [..], 3 one expression for all, 4 a
    string), then idalloc. Error %40 for an open array without init. !
  vardecl PROCEDURE (list WORD)
  LOCAL
    ok BYTE
    t WORD
  ENTRY
    t := typespec
    advance
    IF tok = %97 THEN
      IF nexttok = %68 ANDIF (stararray = %FF ORIF tokbuf > 4) THEN
        initmode := 4
        idalloc(list, t)
      ELSE
        advance
        IF tok = %8B THEN
          initmode := 2
          IF t
          CASE %73 %74 %75 THEN
            advance
            idalloc(list, t)
            IF tok = %8C THEN advance FI
          ELSE
            idalloc(list, t)
          FI
        ELSE
          initmode := 3
          ok := initexpr
          IF ok = 0 THEN eolerror(%70) ELSE idalloc(list, t) FI
        FI
      FI
    ELSE
      initmode := 1
      IF stararray = %FF THEN error(%40) FI
      idalloc(list, t)
    FI
    stararray := 0
    nostars := 0
  END vardecl

  ! Error %63 when deflabfound is set (never set in pass 1). !
  checklabdef PROCEDURE
  ENTRY
    IF deflabfound = %FF THEN error(%63) FI
  END checklabdef

  ! name PROCEDURE: EXTERNAL only marks it; else curprocid, LOCAL and the directives up to ENTRY, the label of the
    procedure at lc (made even), its iputeols up to END (the jumps decided first when the section has more than
    %AF open jumps), the local names made visible again. Warning %46 when it cannot be a procedure here. !
  procdef PROCEDURE (n WORD)
  ENTRY
    symptr := symaddr(n)
    IF symptr = NIL ORIF symptr^.vlo <> 0 ORIF (curprocid <> 0 ANDIF sflag <> 8) THEN
      eolerror(%46)
      advance
      RETURN
    FI
    IF isdef(n) <> 0 THEN FI
    IF sflag = 8 THEN
      symptr^.kind := %6B
      symptr^.attr := symptr^.attr AND NOT (%10 OR %80) OR 8 OR 4
      symptr^.vlo := 0
      advance
      RETURN
    FI
    curprocid := n
    advance
    DO
      locals
      IF tok
      CASE %A8 THEN EXIT
      CASE %B6 THEN
        datasect(0)
        advance
        EXIT
      CASE %53 THEN directive
      ELSE
        eolerror(%46)
        curprocid := 0
        skip1
        RETURN
      FI
    OD
    DO
      IF tok <> %53 THEN EXIT FI
      directive
    OD
    lc := alignpc(lc, %74)
    outpc
    symptr := symaddr(n)
    IF symptr^.attr AND 4 = 0 THEN
      symptr^.kind := %6B
      symptr^.attr := symptr^.attr AND NOT (%10 OR 8 OR %80) OR sflag OR 4 OR (locmode AND 1)
      symptr^.vhi := WORD sc
      symptr^.vlo := lc
      symptr^.grp := sectab[sc].g
    FI
    IF sectab[sc].g > %AF THEN jumpopt(sc) FI
    DO
      IF tok = %A8 ORIF tok = %7D THEN EXIT FI
      line
    OD
    curprocid := 0
    IF tok = %A8 THEN
      iputeols
      outpc
      advance
      IF typ = %52 ORIF typ = %54 THEN
        IF n <> curid THEN error(4) FI
      ELSE
        error(%48)
      FI
    ELSE
      error(%5A)
      skip1
    FI
    datasect(1)
    localdelete
    advance
  END procdef

  ! name LABEL: labels declared for the sflag (an external declared again keeps its old value), a LOCAL copy for a
    local one. !
  labeldec PROCEDURE (list WORD)
  LOCAL
    p PSYM
    cur WORD
    unused BYTE
    f1v BYTE
    n WORD
  ENTRY
    lastrec := #recs[0]
    DO
      p := symaddr(list)
      IF p = NIL THEN EXIT FI
      cur := list
      list := p^.vlo
      IF lastrec^.a = cur THEN
        p^.vlo := lastrec^.b
        IF lastrec^.c <> NIL THEN lastrec := lastrec^.c FI
      ELSE
        p^.vlo := 0
      FI
      IF isdef(cur) = %FF THEN REPEAT FI
      p^.attr := p^.attr AND NOT (8 OR %10 OR %80) OR sflag OR locmode
      p^.kind := %6B
      IF localdecl = %FF THEN
        p := symaddr(cur)
        f1v := p^.attr
        n := newsymbol
        p := symaddr(n)
        p^.kind := %6B
        p^.attr := f1v
        p := symaddr(cur)
        p^.kind := %6C
        p^.attr := 0
        p^.vlo := n
        p^.vhi := lastlocal
        lastlocal := cur
      FI
    OD
  END labeldec

  ! The declarations of a GLOBAL, EXTERNAL or INTERNAL block: data iputeols, directives, labels, name lists with a
    type (vardecl), LABEL (labeldec) or PROCEDURE (procdef). !
  decls PROCEDURE
  LOCAL
    unused WORD
    n WORD
  ENTRY
    DO
      IF tok
      CASE %52 THEN
        datastmt
        lastlabelid := 0
      CASE %53 THEN
        IF iscond = %FF THEN EXIT FI
        directive
        lastlabelid := 0
      ELSE
        IF nexttok = %91 THEN
          deflabel
          labelscan
        ELSE
          iputeols
          n := names(sflag)
          nrecs := 0
          lastrec := #recs[0]
          IF tok
          CASE %B3 %D5 %BA %B4 %AC THEN
            IF n = 0 THEN
              IF localdecl <> 0 THEN EXIT FI
              n := getsym
              vardecl(n)
              freesym(n)
            ELSE
              checklabdef
              vardecl(n)
            FI
          CASE %78 THEN
            IF n = 0 THEN
              eolerror(%63)
              advance
            ELSE
              checklabdef
              vardecl(n)
            FI
          CASE %D2 THEN
            IF n = 0 THEN EXIT FI
            labeldec(n)
            advance
          CASE %C3 THEN
            IF n = 0 THEN EXIT FI
            IF localdecl <> 0 THEN
              eolerror(%3C)
              EXIT
            FI
            checklabdef
            procdef(n)
          ELSE
            IF n = 0 THEN EXIT FI
            eolerror(%3C)
          FI
          lastlabelid := 0
        FI
      FI
    OD
  END decls
END types
