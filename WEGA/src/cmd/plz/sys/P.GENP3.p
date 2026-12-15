! P.GENP3.p: /usr/bin/plzsys 0x28ba..0x313c (PLZ/SYS), its data 0x03d8..0x043c: jumps and labels: the jumps to a place
  not yet known form a chain through the code (the links behind the jump codes) !

genp3 MODULE

CONSTANT
  EQ := %10
  LT := %11
  GT := %12
  LE := %1E
  GE := %1F
  NE := %20

TYPE
  PB ^BYTE
  PW ^WORD

EXTERNAL
  msbfirst PROCEDURE (WORD) RETURNS (WORD)
  putz PROCEDURE (BYTE)
  putzw PROCEDURE (WORD)
  putzn PROCEDURE (WORD)
  storew PROCEDURE (WORD PB)
  store_ext PROCEDURE (BYTE BYTE BYTE WORD)
  backup PROCEDURE
  store_pseudo PROCEDURE (BYTE WORD)
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  subptr PROCEDURE (PB PB) RETURNS (WORD)
  trace PROCEDURE (BYTE)
  opc1 BYTE
  rand1 WORD
  ptr1 PB
  pc WORD
  uflpos BYTE
  prev_jp BYTE
  nerrors WORD
  codeptr PB
  codebuf ARRAY [1000 BYTE]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GENP3.p%T1.1 11/05/81 10:23:29 - 87wega3.2c.%00'

GLOBAL
  pjqp PW  ! the chain that the last jump was added to !

INTERNAL
  caseop ARRAY [6 BYTE] := [0 3 2 0 %0E 0]  ! the code of a CASE by size !

GLOBAL

  ! The word at p. !
  getw PROCEDURE (p PB) RETURNS (r WORD)
  LOCAL
    q PB
    s PB
  ENTRY
    q := p
    s := PB #r
    s^ := q^
    q := INC q
    s := INC s
    s^ := q^
  END getw

  ! w at p. !
  putwat PROCEDURE (p PB, w WORD)
  LOCAL
    q PB
    s PB
  ENTRY
    q := p
    s := PB #w
    q^ := s^
    q := INC q
    s := INC s
    q^ := s^
  END putwat

  ! The next jump of a chain and the place of the link. !
  chainnext PROCEDURE (ref WORD) RETURNS (next WORD, pos WORD)
  ENTRY
    IF ref = 0 THEN
      next := 0
      pos := 0
    ELSE
      pos := ref + 2
      IF codebuf[ref] < %A8 THEN
        IF codebuf[pos] >= %80 THEN
          pos += 2
        ELSE
          pos += 1
        FI
      FI
      next := getw(#codebuf[pos])
    FI
  END chainnext

  ! Fills in the jumps of a chain: the distance to adr. !
  fillchain PROCEDURE (ref WORD, adr WORD)
  LOCAL
    w WORD
    op WORD
    d WORD
    at WORD
    dist WORD
    pos WORD
  ENTRY
    trace(%DF)
    empty3
    IF nerrors = 0 THEN
      DO
        IF ref = 0 THEN EXIT FI
        at := msbfirst(getw(#codebuf[ref]))
        d := at AND %07FF
        op := at AND %F800
        dist := adr - d
        IF INTEGER dist < -%0400 ORIF INTEGER dist > %03FF THEN
          errorp(252)
          EXIT
        FI
        w := dist AND %07FF OR op
        storew(w, #codebuf[ref])
        ref, pos := chainnext(ref)
        storew(%3C * %0100, #codebuf[pos])
      OD
      uflpos := 0
    FI
  END fillchain

  ! The offset of a jump code in codebuf (behind its prefix). !
  codeoff PROCEDURE (p PB) RETURNS (r WORD)
  ENTRY
    r := subptr(p, #codebuf[0])
    IF p^ = %3E THEN r += 1 FI
  END codeoff

  ! The jump over the statements of a CASE to its table. !
  casejump PROCEDURE (size WORD) RETURNS (ref WORD, at WORD)
  ENTRY
    trace(%E2)
    empty3
    IF prev_jp = 1 THEN
      ref := 0
    ELSE
      store_ext(%3A, caseop[size], caseop[size], 0)
      putzw(0)
      ref := codeoff(DEC DEC codeptr)
      at := pc
      prev_jp := 1
    FI
  END casejump

  ! A jump to a known place. !
  jumpback PROCEDURE (op BYTE, size BYTE, adr WORD, n WORD)
  LOCAL
    d WORD
    w WORD
    b BYTE
  ENTRY
    IF prev_jp <> 1 THEN
      d := adr - (pc + 2)
      IF op <> %F8 THEN
        IF size = 4 THEN
          d -= 1
        ELSE
          IF size = 0 THEN
            IF n < %80 THEN
              d -= 2
            ELSE
              d -= 3
            FI
          FI
        FI
      FI
      IF INTEGER d < -%0400 ORIF INTEGER d > %03FF THEN errorp(252) FI
      w := d AND %07FF
      IF uflpos = 1 ANDIF op = %F8 THEN
        fillchain(rand1, adr)
        backup
        IF prev_jp = 1 THEN RETURN FI
      FI
      b := BYTE (w / %0100) + op
      IF op <> %F8 ANDIF (size = 4 ORIF size = 0) THEN
        store_ext(%3E, b, op, d)
        putz(BYTE w)
        IF size = 0 THEN putzn(n) FI
      ELSE
        store_ext(0, b, op, d)
        putz(BYTE w)
      FI
      IF op = %F8 THEN
        prev_jp := 1
        pjqp := NIL
      FI
    FI
  END jumpback

  ! Joins two chains. !
  joinchain PROCEDURE (a WORD, b WORD) RETURNS (r WORD)
  LOCAL
    n WORD
    pos WORD
  ENTRY
    empty3
    IF nerrors = 0 THEN
      IF a = 0 THEN
        r := b
      ELSE
        r := a
        n := r
        DO
          n, pos := chainnext(n)
          IF n = 0 THEN EXIT FI
        OD
        putwat(#codebuf[pos], b)
      FI
    FI
  END joinchain

  ! A jump to a place not yet known: added to the chain. !
  jumpfwd PROCEDURE (op BYTE, size BYTE, chain PW, n WORD)
  LOCAL
    old WORD
    d WORD
  ENTRY
    trace(%DC)
    empty3
    IF prev_jp <> 1 THEN
      IF uflpos = 1 ANDIF op = %F8 THEN
        chain^ := joinchain(rand1, chain^)
        backup
        IF prev_jp = 1 THEN RETURN FI
      FI
      IF op = %F8 THEN size := 2 FI
      IF size
      CASE 4 THEN
        d := pc + 3
        store_ext(%3E, BYTE (d / %0100) + op, op, 0)
        putz(BYTE d)
      CASE 0 THEN
        IF n < %80 THEN
          d := pc + 4
        ELSE
          d := pc + 5
        FI
        store_ext(%3E, BYTE (d / %0100) + op, op, 0)
        putz(BYTE d)
        putzn(n)
      ELSE
        d := pc + 2
        store_ext(0, BYTE (d / %0100) + op, op, 0)
        putz(BYTE d)
      FI
      old := chain^
      chain^ := codeoff(ptr1)
      store_pseudo(2, old)
      IF op = %F8 THEN
        prev_jp := 1
        pjqp := chain
      FI
    FI
  END jumpfwd

  ! The jump of a relation of numbers (taken when the relation is false). !
  reljump PROCEDURE (rel BYTE, signed BYTE, size BYTE) RETURNS (r WORD)
  LOCAL
    op BYTE
    unsop BYTE
  ENTRY
    trace(%E4)
    empty3
    IF signed = 0 THEN
      unsop := %28
    ELSE
      unsop := 0
    FI
    IF rel
    CASE NE THEN
      op := %A8
      unsop := 0
    CASE EQ THEN
      op := %D0
      unsop := 0
    CASE GE THEN
      op := %C0
    CASE LE THEN
      op := %C8
    CASE GT THEN
      op := %B0
    CASE LT THEN
      op := %B8
    ELSE
      errorp(251)
    FI
    r := 0
    jumpfwd(op + unsop, size, #r, 0)
  END reljump

  ! The jump of = or <> of structures of n bytes. !
  structjump PROCEDURE (rel BYTE, dir BYTE, n WORD) RETURNS (r WORD)
  LOCAL
    op BYTE
  ENTRY
    trace(%DB)
    empty3
    IF dir = 1 THEN
      dir := 0
    ELSE
      dir := %70 - %98
    FI
    IF rel
    CASE NE THEN
      op := %98
    CASE EQ THEN
      op := %A0
    ELSE
      errorp(164)
    FI
    r := 0
    jumpfwd(op + dir, 0, #r, n)
  END structjump

  ! Turns the condition of a jump around. !
  negjump PROCEDURE (ref WORD)
  LOCAL
    op WORD
  ENTRY
    trace(%DE)
    empty3
    IF ref <> 0 ANDIF nerrors = 0 THEN
      op := WORD codebuf[ref] AND %F8
      IF op <= %F0 THEN
        IF op >= %D8 THEN
          op := %01C8 - op
        ELSE
          IF op >= %A8 THEN
            op := %0178 - op
          ELSE
            IF op >= %98 THEN
              op := %0138 - op
            ELSE
              IF op = %70 THEN
                op := %78
              ELSE
                IF op = %78 THEN
                  op := %70
                ELSE
                  errorp(246)
                FI
              FI
            FI
          FI
        FI
      ELSE
        errorp(246)
      FI
      codebuf[ref] := BYTE op OR codebuf[ref] AND 7
    FI
  END negjump

  ! A label for the jumps of a chain. !
  label PROCEDURE (chain WORD)
  ENTRY
    trace(%F3)
    empty3
    prev_jp := 0
    IF opc1 = %37 ANDIF (rand1 = 0 ANDIF chain = 0 ORIF rand1 <> 0 ANDIF chain <> 0) THEN
      rand1 := joinchain(chain, rand1)
    ELSE
      IF opc1 = %37 ANDIF chain = 0 THEN
        chain := rand1
        rand1 := 0
      FI
      store_pseudo(%37, chain)
    FI
  END label

END genp3
