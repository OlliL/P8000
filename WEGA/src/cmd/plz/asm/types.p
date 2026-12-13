! types.p: /bin/as 0x89cc..0x98b4 (PLZ/SYS), the twelfth module of the overlay of pass 1, with its selects
  0x6240..0x62b4: the declarations of data and procedures: ARRAY and RECORD types (arraytype, rectype), a
  declaration with its initial values (vardecl, declare, initvar), EXTERNAL names (extdecl), a PROCEDURE (procdef) and
  the declarations of a module (decls). Its bounds are a guess (declare calls 0x98b4, so that is another module).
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
  newsym PROCEDURE RETURNS (WORD)
  tsize PROCEDURE (WORD BYTE) RETURNS (WORD)
  needalign PROCEDURE (WORD) RETURNS (BYTE)
  alignpc PROCEDURE (WORD WORD) RETURNS (WORD)
  error PROCEDURE (BYTE)
  warn PROCEDURE (BYTE)
  advance PROCEDURE
  outpc PROCEDURE
  skip1 PROCEDURE
  evalbuf PROCEDURE (PLW) RETURNS (BYTE)
  names PROCEDURE (BYTE) RETURNS (WORD)
  isdef PROCEDURE (WORD) RETURNS (BYTE)
  basekind PROCEDURE (WORD) RETURNS (BYTE)
  typespec PROCEDURE RETURNS (WORD)
  initb PROCEDURE
  initw PROCEDURE
  initl PROCEDURE
  initrec PROCEDURE (WORD)
  initarr PROCEDURE (WORD)
  expr0 PROCEDURE RETURNS (BYTE)
  locals PROCEDURE
  datasect PROCEDURE (BYTE)
  directive PROCEDURE
  datastmt PROCEDURE
  iscond PROCEDURE RETURNS (BYTE)
  lines PROCEDURE
  jumpopt PROCEDURE (BYTE)
  line PROCEDURE
  unhide PROCEDURE
  deflabel PROCEDURE
  advance2 PROCEDURE
  getsym PROCEDURE RETURNS (WORD)
  freesym PROCEDURE (WORD)
  symp PSYM
  tsym WORD
  curproc WORD
  x5a2a BYTE
  toklen BYTE
  nrecs BYTE
  sects ARRAY [15 SECT]
  tcls BYTE
  tkind BYTE
  nkind BYTE
  initend BYTE
  prevlab WORD
  loclist WORD
  curpc WORD
  inlocal BYTE
  absmode BYTE
  initmode BYTE
  nostar BYTE
  cursect BYTE
  scope BYTE
  openarr BYTE
  newnames BYTE
  recs ARRAY [20 REC]
  lastrec PREC

GLOBAL

  ! ARRAY [dim dim .. type]: the dimensions (kind %7A, linked; the size of each counted from the right), * for an
    open first dimension (openarr, only where nostar allows it); the type t becomes kind %76 (vhi the element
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
    IF openarr = %FF THEN warn(%42) FI
    advance
    IF tkind <> %8B THEN warn(%2B) FI
    advance
    cur := 0
    DO
      prev := cur
      ok := evalbuf(#v)
      IF ok = %FF THEN
        IF tkind = %87 ANDIF nostar <> %FF THEN
          openarr := TRUE
          nostar := TRUE
          advance
          v[1] := 0
        ELSE
          IF tkind = %87 THEN warn(%3F) FI
          IF tcls = %54 THEN warn(%32) FI
          IF cur <> 0 THEN EXIT FI
          v[1] := 0
          warn(%41)
          IF tkind <> %8C ANDIF nkind <> %8C THEN advance FI
        FI
      FI
      cur := newsym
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
    nostar := TRUE
    et := typespec
    advance
    p := symaddr(t)
    p^.kind := %76
    p^.attr := 0
    p^.vhi := et
    p^.vlo := prev
    IF tkind <> %8C THEN warn(%2A) FI
  END arraytype

  ! RECORD [names type ..]: the fields (offsets, aligned when their type needs it) and the size; the type t
    becomes kind %7E. !
  rectype PROCEDURE (t WORD)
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
    IF openarr = %FF THEN warn(%42) FI
    advance
    IF tkind <> %8B THEN warn(%2B) FI
    advance
    off := 0
    first := names(0)
    cur := first
    last := 0
    nalign := 0
    nostar := TRUE
    DO
      IF cur = 0 THEN EXIT FI
      et := typespec
      advance
      sz := tsize(et, 0)
      DO
        IF cur = 0 THEN EXIT FI
        IF needalign(et) <> 0 THEN
          nalign += 1
          off := alignpc(off, et)
        FI
        n := newsym
        p := symaddr(n)
        p^.kind := %7B
        p^.attr := 0
        p^.vhi := et
        p^.vlo := off
        off := off + sz
        p := symaddr(cur)
        nx := p^.vlo
        IF inlocal = %FF THEN
          old := cur
          cur := newsym
          p := symaddr(old)
          p^.attr := 0
          p^.kind := %6A
          p^.vhi := loclist
          p^.vlo := cur
          loclist := old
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
    IF tkind <> %8C THEN warn(%2A) FI
  END rectype

  ! The initial value of a variable of type t from the source (initmode): BYTE, WORD, LONG, a type name, an array
    or record in [ .. ] (initend when ] comes early). !
  initvar PROCEDURE (t WORD)
  LOCAL
    p PSYM
    br BYTE
  ENTRY
    br := 0
    IF t
    CASE %73 THEN initb
    CASE %74 THEN initw
    CASE %75 THEN initl
    ELSE
      p := symaddr(t)
      IF p^.kind = %78 THEN
        initvar(p^.vlo)
      ELSE
        IF p^.kind
        CASE %76 %77 %7E THEN
          IF tkind = %8B THEN
            br := TRUE
            advance
          FI
          IF tkind = %8C THEN initend := TRUE FI
          IF p^.kind = %76 THEN initarr(t) ELSE initrec(t) FI
          IF tkind <> %8C ANDIF br = %FF THEN
            warn(%2A)
          ELSE
            IF tkind = %8C THEN
              IF initend = %FF THEN initend := 0 FI
              IF br <> 0 THEN advance FI
            FI
          FI
        ELSE
          error(%FF)
        FI
      FI
    FI
  END initvar

  ! The label in front of a data declaration (prevlab, aliases followed) is moved to curpc. !
  setlab PROCEDURE
  LOCAL
    p PSYM
  ENTRY
    IF prevlab <> 0 THEN
      p := symaddr(prevlab)
      DO
        IF p^.kind = %6B THEN
          p^.vlo := curpc
          p^.grp := sects[cursect].g
          EXIT
        FI
        p := symaddr(p^.vlo)
      OD
    FI
  END setlab

  ! Declares the names of list with the type t: EXTERNAL (scope 8) only the size; else the address in the current
    section (the address record once per declaration), the scope bits, a copy for a LOCAL name (loclist); then the
    initial values. !
  declare PROCEDURE (list WORD, t WORD)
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
      k := basekind(t)
      IF k
      CASE %76 %77 %7E THEN
        n := newsym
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
      IF scope = 8 THEN
        p^.attr := p^.attr AND NOT (%10 OR %80) OR scope OR 4
        p^.vlo := tsize(t, 0)
        IF first = %FF THEN
          IF p^.vlo < lastrec^.b THEN p^.vlo := lastrec^.b FI
          first := 0
          IF lastrec^.c <> NIL THEN lastrec := lastrec^.c FI
        FI
        IF initmode <> 1 THEN
          warn(%52)
          skip1
        FI
      ELSE
        curpc := alignpc(curpc, t)
        IF newnames = %FF ANDIF scope <> 8 THEN
          outpc
          newnames := 0
          IF prevlab <> 0 THEN setlab FI
        FI
        p := symaddr(n)
        p^.vlo := curpc
        p^.vhi := WORD cursect
        p^.grp := sects[cursect].g
        IF isdef(n) <> 0 THEN FI
        p^.attr := p^.attr AND NOT (8 OR %10 OR %80) OR 4 OR scope OR absmode
        IF inlocal = %FF THEN
          p := symaddr(cur)
          kind := p^.kind
          f2v := p^.vhi
          f4v := p^.vlo
          f1v := p^.attr
          n2 := newsym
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
          p^.vhi := loclist
          loclist := cur
        FI
        initvar(t)
      FI
    OD
  END declare

  ! type [:= init]: the kind of the initialisation (initmode 1 none, 2 a list [..], 3 one expression for all, 4 a
    string), then declare. Error %40 for an open array without init. !
  vardecl PROCEDURE (list WORD)
  LOCAL
    ok BYTE
    t WORD
  ENTRY
    t := typespec
    advance
    IF tkind = %97 THEN
      IF nkind = %68 ANDIF (openarr = %FF ORIF toklen > 4) THEN
        initmode := 4
        declare(list, t)
      ELSE
        advance
        IF tkind = %8B THEN
          initmode := 2
          IF t
          CASE %73 %74 %75 THEN
            advance
            declare(list, t)
            IF tkind = %8C THEN advance FI
          ELSE
            declare(list, t)
          FI
        ELSE
          initmode := 3
          ok := expr0
          IF ok = 0 THEN warn(%70) ELSE declare(list, t) FI
        FI
      FI
    ELSE
      initmode := 1
      IF openarr = %FF THEN error(%40) FI
      declare(list, t)
    FI
    openarr := 0
    nostar := 0
  END vardecl

  ! Error %63 when x5a2a is set (never set in pass 1). !
  chk2a PROCEDURE
  ENTRY
    IF x5a2a = %FF THEN error(%63) FI
  END chk2a

  ! name PROCEDURE: EXTERNAL only marks it; else curproc, LOCAL and the directives up to ENTRY, the label of the
    procedure at curpc (made even), its lines up to END (the jumps decided first when the section has more than
    %AF open jumps), the local names made visible again. Warning %46 when it cannot be a procedure here. !
  procdef PROCEDURE (n WORD)
  ENTRY
    symp := symaddr(n)
    IF symp = NIL ORIF symp^.vlo <> 0 ORIF (curproc <> 0 ANDIF scope <> 8) THEN
      warn(%46)
      advance
      RETURN
    FI
    IF isdef(n) <> 0 THEN FI
    IF scope = 8 THEN
      symp^.kind := %6B
      symp^.attr := symp^.attr AND NOT (%10 OR %80) OR 8 OR 4
      symp^.vlo := 0
      advance
      RETURN
    FI
    curproc := n
    advance
    DO
      locals
      IF tkind
      CASE %A8 THEN EXIT
      CASE %B6 THEN
        datasect(0)
        advance
        EXIT
      CASE %53 THEN directive
      ELSE
        warn(%46)
        curproc := 0
        skip1
        RETURN
      FI
    OD
    DO
      IF tkind <> %53 THEN EXIT FI
      directive
    OD
    curpc := alignpc(curpc, %74)
    outpc
    symp := symaddr(n)
    IF symp^.attr AND 4 = 0 THEN
      symp^.kind := %6B
      symp^.attr := symp^.attr AND NOT (%10 OR 8 OR %80) OR scope OR 4 OR (absmode AND 1)
      symp^.vhi := WORD cursect
      symp^.vlo := curpc
      symp^.grp := sects[cursect].g
    FI
    IF sects[cursect].g > %AF THEN jumpopt(cursect) FI
    DO
      IF tkind = %A8 ORIF tkind = %7D THEN EXIT FI
      line
    OD
    curproc := 0
    IF tkind = %A8 THEN
      lines
      outpc
      advance
      IF tcls = %52 ORIF tcls = %54 THEN
        IF n <> tsym THEN error(4) FI
      ELSE
        error(%48)
      FI
    ELSE
      error(%5A)
      skip1
    FI
    datasect(1)
    unhide
    advance
  END procdef

  ! name LABEL: labels declared for the scope (an external declared again keeps its old value), a LOCAL copy for a
    local one. !
  extdecl PROCEDURE (list WORD)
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
      p^.attr := p^.attr AND NOT (8 OR %10 OR %80) OR scope OR absmode
      p^.kind := %6B
      IF inlocal = %FF THEN
        p := symaddr(cur)
        f1v := p^.attr
        n := newsym
        p := symaddr(n)
        p^.kind := %6B
        p^.attr := f1v
        p := symaddr(cur)
        p^.kind := %6C
        p^.attr := 0
        p^.vlo := n
        p^.vhi := loclist
        loclist := cur
      FI
    OD
  END extdecl

  ! The declarations of a GLOBAL, EXTERNAL or INTERNAL block: data lines, directives, labels, name lists with a
    type (vardecl), LABEL (extdecl) or PROCEDURE (procdef). !
  decls PROCEDURE
  LOCAL
    unused WORD
    n WORD
  ENTRY
    DO
      IF tkind
      CASE %52 THEN
        datastmt
        prevlab := 0
      CASE %53 THEN
        IF iscond = %FF THEN EXIT FI
        directive
        prevlab := 0
      ELSE
        IF nkind = %91 THEN
          deflabel
          advance2
        ELSE
          lines
          n := names(scope)
          nrecs := 0
          lastrec := #recs[0]
          IF tkind
          CASE %B3 %D5 %BA %B4 %AC THEN
            IF n = 0 THEN
              IF inlocal <> 0 THEN EXIT FI
              n := getsym
              vardecl(n)
              freesym(n)
            ELSE
              chk2a
              vardecl(n)
            FI
          CASE %78 THEN
            IF n = 0 THEN
              warn(%63)
              advance
            ELSE
              chk2a
              vardecl(n)
            FI
          CASE %D2 THEN
            IF n = 0 THEN EXIT FI
            extdecl(n)
            advance
          CASE %C3 THEN
            IF n = 0 THEN EXIT FI
            IF inlocal <> 0 THEN
              warn(%3C)
              EXIT
            FI
            chk2a
            procdef(n)
          ELSE
            IF n = 0 THEN EXIT FI
            warn(%3C)
          FI
          prevlab := 0
        FI
      FI
    OD
  END decls
END types
