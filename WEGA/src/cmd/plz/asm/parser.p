! parser.p: /bin/as 0x5834..0x5af2 (PLZ/SYS), the fifth module of the overlay of pass 1 (no data of its own but the
  selects, 0x5e34..0x5ea2): the frame of a source (pbody: MODULE, the declarations, the procedures, END), a statement
  of it (stmt) and the skips after an error (skip1, skip2). Its bounds are a guess (the selects have no variables
  before them). Names are ours (3.1b), the data: DATA.md. !

parser MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0
  HILO := 1

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  advance PROCEDURE
  error PROCEDURE (BYTE)
  eolerror PROCEDURE (BYTE)
  putb PROCEDURE (BYTE)
  datasect PROCEDURE (BYTE)
  decls PROCEDURE
  constdec PROCEDURE
  typedecls PROCEDURE
  line PROCEDURE
  datastmt PROCEDURE
  directive PROCEDURE
  init PROCEDURE
  sections PROCEDURE
  iputeols PROCEDURE
  sectab ARRAY [15 SECT]
  symptr PSYM
  typ BYTE
  tok BYTE
  curid WORD
  lc WORD
  locmode BYTE
  modid WORD
  nextid WORD
  sc BYTE
  sflag BYTE

GLOBAL

  ! Skips to the next block (GLOBAL, EXTERNAL, CONSTANT, INTERNAL, TYPE, END) or line. !
  skip1 PROCEDURE
  ENTRY
    DO
      IF tok
      CASE %B8 %C1 %C0 %C1 %C2 %B2 %A8 %7D THEN EXIT
      CASE %51 %52 %53 THEN
        datasect(0)
        EXIT
      ELSE
        advance
      FI
    OD
  END skip1

  ! Skips to the next statement. !
  skip2 PROCEDURE
  ENTRY
    DO
      IF tok
      CASE %A0 %A1 %A2 %A3 %BB %AF %AE %A8 %7D %51 %52 %53 THEN EXIT
      ELSE
        advance
      FI
    OD
  END skip2

  ! One statement of the module: GLOBAL, EXTERNAL, INTERNAL (decls with their scope), CONSTANT, TYPE, a code line
    outside a procedure (warning %3E), a data line, a directive. !
  stmt PROCEDURE
  ENTRY
    IF tok
    CASE %B8 THEN
      advance
      sflag := %10
      decls
    CASE %C1 THEN
      advance
      sflag := 8
      decls
    CASE %C2 THEN
      advance
      sflag := %80
      decls
    CASE %C0 THEN
      advance
      sflag := 2
      constdec
    CASE %B2 THEN
      advance
      sflag := %80
      typedecls
    CASE %A8 %7D THEN
      error(%C7)
      tok := %A8
    CASE %51 THEN
      eolerror(%3E)
      datasect(0)
      DO
        line
        IF tok = %A8 ORIF tok = %7D THEN EXIT FI
      OD
      IF tok = %A8 ANDIF nextid <> modid THEN
        advance
        advance
        datasect(1)
      FI
    CASE %52 THEN datastmt
    CASE %53 THEN directive
    ELSE
      eolerror(%3E)
      skip1
    FI
  END stmt

  ! The module: init, the directives in front, name MODULE (modid, the sections), its statements up to END name
    (error 5 for another name, %C6 for text behind it). !
  pbody PROCEDURE
  ENTRY
    init
    DO
      IF tok <> %53 THEN EXIT FI
      directive
    OD
    modid := curid
    sections
    IF typ <> %54 THEN
      eolerror(%3D)
      skip1
    ELSE
      symptr := symaddr(curid)
      symptr^.kind := %6B
      advance
      IF tok = %B9 THEN
        advance
      ELSE
        eolerror(%3D)
        skip1
      FI
    FI
    DO
      IF tok = %A8 ORIF tok = %7D THEN EXIT FI
      datasect(1)
      stmt
    OD
    advance
    IF curid <> modid THEN error(5) FI
    advance
    IF tok <> %7D THEN
      error(%C6)
      DO
        advance
        IF tok = %7D THEN EXIT FI
      OD
    FI
    iputeols
    IF locmode = 0 ANDIF sc <> %FF ANDIF sectab[sc].f < lc THEN sectab[sc].f := lc FI
  END pbody

  ! A register number (vlo of the current token) into opbuffer; warning %5C for register 0 where it is not allowed. !
  pname PROCEDURE (f BYTE)
  LOCAL
    p PSYM
  ENTRY
    p := symaddr(curid)
    putb(%20)
    putb(BYTE p^.vlo)
    IF HILO = 1 ANDIF f = %FF ANDIF p^.vlo = 0 THEN eolerror(%5C) FI
  END pname
END parser
