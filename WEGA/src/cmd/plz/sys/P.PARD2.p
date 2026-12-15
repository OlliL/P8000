! P.PARD2.p: /usr/bin/plzsys 0x7e58..0x838e (PLZ/SYS), its data 0x8134..0x81ba: the module and its classes of
  declarations, constant expressions (factor, term) !

pard2 MODULE

CONSTANT
  OGLOBAL := 0
  IDENT := 1
  OINTERN := 1
  NUMBER := 2
  OEXTERN := 2
  OTYPE := 3
  STRTOK := 3
  EOFTOK := 4
  PLUS := 5
  MINUS := 6
  STAR := 7
  OCONST := 8
  SLASH := 8
  LPAR := 9
  RPAR := %0A
  ASSIGN := %21
  KAND := %37
  KABS := %38
  KEND := %3A
  KMOD := %3C
  KNOT := %3D
  KTYPE := %51
  KGLOBAL := %6E
  KMODULE := %6F
  KSIZEOF := %73
  KCONST := %82
  KEXTERN := %83
  KINTERN := %84
  NONE := %FF

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  puthead PROCEDURE
  endmodule PROCEDURE
  dbgsym PROCEDURE (POBJ)
  error PROCEDURE (BYTE)
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  lookup PROCEDURE RETURNS (POBJ)
  declare PROCEDURE RETURNS (POBJ BYTE)
  endline PROCEDURE
  addname PROCEDURE (PB) RETURNS (PB)
  chkfree PROCEDURE
  same PROCEDURE (PB PB BYTE) RETURNS (BYTE)
  next PROCEDURE
  trace PROCEDURE (BYTE)
  skipdecl PROCEDURE
  mulop PROCEDURE RETURNS (BYTE)
  constexpr PROCEDURE RETURNS (BYTE WORD)
  addrconst PROCEDURE (BYTE) RETURNS (POBJ WORD WORD BYTE)
  vardecls PROCEDURE
  typedecls PROCEDURE
  tok BYTE
  tokval WORD
  ident PB

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARD2.p%T1.1 11/05/81 11:22:40 - 87wega3.2c.%00'

GLOBAL
  declclass BYTE  ! the class: OGLOBAL, OINTERN, OEXTERN, OTYPE, OCONST !

GLOBAL

  ! A number, a string of at most two characters, a constant name, SIZEOF. !
  constprim PROCEDURE RETURNS (t BYTE, v WORD)
  LOCAL
    o POBJ
    k BYTE
  ENTRY
    empty3
    trace(%10)
    t := NUMBER
    v := tokval
    IF tok
    CASE NUMBER THEN
      next
    CASE STRTOK THEN
      IF ident^ > 2 THEN error(121) FI
      next
    CASE IDENT THEN
      o := lookup
      IF o <> NIL THEN
        IF o^.kind = OCONST THEN
          v := o^.val
          next
        ELSE
          t := NONE
        FI
      ELSE
        error(50)
        next
      FI
    CASE KSIZEOF THEN
      next
      o, v, v, k := addrconst(1)
      v := o^.link^.val
      IF v = %FFFF THEN errorp(101) FI
    ELSE
      t := NONE
    FI
  END constprim

INTERNAL

  ! With unary operators and parentheses. !
  constfactor PROCEDURE RETURNS (t BYTE, v WORD)
  LOCAL
    op BYTE
  ENTRY
    trace(%0F)
    empty3
    IF tok
    CASE PLUS MINUS KNOT KABS THEN
      op := tok
      next
      t, v := constfactor
      IF t = NONE THEN errorp(112) FI
      IF op
      CASE PLUS THEN
      CASE MINUS THEN
        v := -v
      CASE KNOT THEN
        v := NOT v
      CASE KABS THEN
        v := WORD (ABS (INTEGER v))
      FI
    ELSE
      IF tok = LPAR THEN
        next
        t, v := constexpr
        IF t = NONE THEN errorp(112) FI
        IF tok <> RPAR THEN errorp(40) FI
        next
      ELSE
        t, v := constprim
      FI
    FI
  END constfactor

GLOBAL

  ! With * / AND MOD. !
  constterm PROCEDURE RETURNS (t BYTE, v WORD)
  LOCAL
    op BYTE
    w WORD
  ENTRY
    trace(%0E)
    empty3
    t, v := constfactor
    IF t <> NONE THEN
      DO
        op := mulop
        IF op = NONE THEN EXIT FI
        t, w := constfactor
        IF t <> NONE THEN
          IF op
          CASE STAR THEN
            v := v * w
          CASE SLASH THEN
            v := v / w
          CASE KAND THEN
            v := v AND w
          CASE KMOD THEN
            v := v MOD w
          FI
        ELSE
          errorp(112)
        FI
      OD
    FI
  END constterm

INTERNAL

  ! The declarations of a CONSTANT class. !
  constdecls PROCEDURE
  LOCAL
    o POBJ
    t BYTE
    err BYTE
    v WORD
  ENTRY
    trace(%0C)
    empty3
    DO
      IF tok <> IDENT THEN EXIT FI
      o, err := declare
      IF err <> 255 THEN
        error(err)
        o := NIL
      FI
      next
      IF tok <> ASSIGN THEN
        error(44)
      ELSE
        next
      FI
      t, v := constexpr
      IF t = NONE THEN
        error(80)
      ELSE
        IF o <> NIL THEN
          o^.val := v
          o^.kind := OCONST
          dbgsym(o)
        FI
      FI
    OD
  END constdecls

  ! One class of declarations. !
  declare1 PROCEDURE
  ENTRY
    trace(%0B)
    empty3
    IF tok
    CASE KEXTERN THEN
      next
      declclass := OEXTERN
      vardecls
    CASE KGLOBAL THEN
      next
      declclass := OGLOBAL
      vardecls
    CASE KINTERN THEN
      next
      declclass := OINTERN
      vardecls
    CASE KCONST THEN
      next
      declclass := OCONST
      constdecls
    CASE KTYPE THEN
      next
      declclass := OTYPE
      typedecls
    ELSE
      error(62)
      skipdecl
    FI
  END declare1

GLOBAL

  ! The module: NAME MODULE declarations END NAME. !
  compmod PROCEDURE
  LOCAL
    id PB
  ENTRY
    trace(%0A)
    empty3
    next
    IF tok <> IDENT THEN
      error(61)
      skipdecl
    ELSE
      id := addname(ident)
      puthead
      next
      IF tok = KMODULE THEN
        next
      ELSE
        error(61)
        skipdecl
      FI
    FI
    DO
      IF tok = KEND THEN EXIT FI
      declare1
    OD
    next
    IF tok = IDENT THEN
      IF same(ident, id, 0) = 0 THEN error(5) FI
    ELSE
      error(61)
    FI
    next
    IF tok <> EOFTOK THEN
      error(198)
      DO
        next
        IF tok = EOFTOK THEN EXIT FI
      OD
    FI
    endline
    endmodule
    chkfree
  END compmod

  ! The bytes to the next multiple of align. !
  padding PROCEDURE (pos WORD, align BYTE) RETURNS (r WORD)
  ENTRY
    IF align = 1 THEN
      r := 0
    ELSE
      r := WORD align - pos MOD WORD align
      IF WORD align = r THEN r := 0 FI
    FI
  END padding

END pard2
