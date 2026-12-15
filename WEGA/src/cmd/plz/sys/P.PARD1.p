! P.PARD1.p: /usr/bin/plzsys 0x7b30..0x7e58 (PLZ/SYS), its data 0x8066..0x8134: the way out of errors, operators,
  constant expressions (sum) !

pard1 MODULE

CONSTANT
  IDENT := 1
  PLUS := 5
  MINUS := 6
  STAR := 7
  SLASH := 8
  LPAR := 9
  BPROC := %0A
  RPAR := %0A
  EQ := %10
  LT := %11
  GT := %12
  LE := %1E
  GE := %1F
  NE := %20
  ASSIGN := %21
  ADDTO := %22
  SUBFROM := %23
  KIF := %28
  KFI := %29
  KDO := %2A
  KOD := %2B
  KOR := %2C
  KAND := %37
  KABS := %38
  KDEC := %39
  KEND := %3A
  KINC := %3B
  KMOD := %3C
  KNOT := %3D
  KXOR := %3E
  KCASE := %4C
  KELSE := %4D
  KEXIT := %4E
  KTHEN := %50
  KTYPE := %51
  KGLOBAL := %6E
  KREPEAT := %71
  KRETURN := %72
  KCONST := %82
  KEXTERN := %83
  KINTERN := %84
  NONE := %FF

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  error PROCEDURE (BYTE)
  errorp PROCEDURE (BYTE)
  empty3 PROCEDURE
  lookup PROCEDURE RETURNS (POBJ)
  basetype PROCEDURE (POBJ) RETURNS (BYTE)
  next PROCEDURE
  signalone PROCEDURE RETURNS (BYTE)
  trace PROCEDURE (BYTE)
  constterm PROCEDURE RETURNS (BYTE WORD)
  expr PROCEDURE (POBJ) RETURNS (POBJ WORD WORD WORD)
  tconst POBJ
  tok BYTE
  nskipped BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARD1.p%T1.1 11/05/81 11:21:56 - 87wega3.2c.%00'

INTERNAL

  ! The next token; only 4 times for one token (a loop of errors). !
  skip1 PROCEDURE
  ENTRY
    IF nskipped >= 4 THEN
      next
    ELSE
      nskipped += 1
    FI
  END skip1

GLOBAL

  ! Up to the next class of declarations. !
  skipdecl PROCEDURE
  ENTRY
    trace(4)
    empty3
    DO
      IF tok
      CASE KGLOBAL KCONST KEXTERN KINTERN KTYPE THEN
        EXIT
      FI
      next
    OD
    skip1
  END skipdecl

  ! Up to the token t. !
  skipto PROCEDURE (t BYTE)
  ENTRY
    trace(5)
    empty3
    DO
      IF t = tok THEN EXIT FI
      next
    OD
    skip1
  END skipto

  ! Up to the next statement; an assignment or call is read on. !
  skipstmt PROCEDURE
  LOCAL
    t POBJ
    w WORD
  ENTRY
    trace(6)
    empty3
    skip1
    DO
      IF tok
      CASE KIF KTHEN KCASE KDO KFI KOD KRETURN KEXIT KREPEAT KEND THEN
        EXIT
      CASE KELSE THEN
        next
        EXIT
      CASE ASSIGN ADDTO SUBFROM THEN
        next
        IF tok = IDENT THEN
          t := lookup
          IF t <> NIL ANDIF basetype(t) = BPROC THEN
            next
            IF tok <> LPAR THEN EXIT FI
            skipto(RPAR)
            next
            EXIT
          FI
        FI
        t, w, w, w := expr(tconst)
        EXIT
      FI
      next
    OD
  END skipstmt

  ! + - OR XOR, or NONE. !
  addop PROCEDURE RETURNS (op BYTE)
  ENTRY
    trace(%14)
    empty3
    IF tok
    CASE PLUS MINUS THEN
      IF signalone = 1 THEN error(0) FI
      op := tok
      next
    CASE KOR KXOR THEN
      op := tok
      next
    ELSE
      op := NONE
    FI
  END addop

  ! * / AND MOD !
  mulop PROCEDURE RETURNS (op BYTE)
  ENTRY
    trace(%13)
    empty3
    IF tok
    CASE STAR SLASH KMOD KAND THEN
      op := tok
      next
    ELSE
      op := NONE
    FI
  END mulop

  ! = <> < > <= >= !
  relop PROCEDURE RETURNS (op BYTE)
  ENTRY
    trace(%12)
    empty3
    IF tok
    CASE EQ NE LT GT LE GE THEN
      op := tok
      next
    ELSE
      op := NONE
    FI
  END relop

  ! + - ABS NOT INC DEC !
  unaryop PROCEDURE RETURNS (op BYTE)
  ENTRY
    trace(%11)
    empty3
    IF tok
    CASE PLUS MINUS KABS KNOT KINC KDEC THEN
      op := tok
      next
    ELSE
      op := NONE
    FI
  END unaryop

  ! A constant expression: its value; t NONE: there is none. !
  constexpr PROCEDURE RETURNS (t BYTE, v WORD)
  LOCAL
    op BYTE
    w WORD
  ENTRY
    trace(%0D)
    empty3
    t, v := constterm
    IF t <> NONE THEN
      DO
        op := addop
        IF op = NONE THEN EXIT FI
        t, w := constterm
        IF t <> NONE THEN
          IF op
          CASE PLUS THEN
            v += w
          CASE MINUS THEN
            v -= w
          CASE KOR THEN
            v := v OR w
          CASE KXOR THEN
            v := v XOR w
          FI
        ELSE
          errorp(112)
        FI
      OD
    FI
  END constexpr

END pard1
