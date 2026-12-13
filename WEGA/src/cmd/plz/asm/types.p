! types.p: /bin/as 0x98b4..0x9b56 (PLZ/SYS), module types of the overlay of pass 1 (u8as: e.types.): types (findtype,
  findbasetype, typespec, typedecls). Only this module declares error and eolerror with a WORD parameter (its calls
  load the code with ld r7, the other modules with ldb rl7). !

types MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PB ^BYTE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  newsymbol PROCEDURE RETURNS (WORD)
  getsize PROCEDURE (WORD BYTE) RETURNS (WORD)
  error PROCEDURE (WORD)
  eolerror PROCEDURE (WORD)
  advance PROCEDURE
  arraytype PROCEDURE (WORD)
  recordec PROCEDURE (WORD)
  iscond PROCEDURE RETURNS (BYTE)
  directive PROCEDURE
  symptr PSYM
  typ BYTE
  tok BYTE
  curid WORD
  nostars BYTE

GLOBAL
  ! The kind of the type t (%73 BYTE, %74 WORD, %75 LONG; type names followed). !
  findtype PROCEDURE (t WORD) RETURNS (k BYTE)
  LOCAL
    p PSYM
  ENTRY
    IF t
    CASE %73 %74 %75 THEN k := BYTE t
    ELSE
      p := symaddr(t)
      IF p^.kind <> %78 THEN k := p^.kind ELSE k := findtype(p^.vlo) FI
    FI
  END findtype

  ! The scalar kind under the type t: an array its element type, a record %73, %77 kept; error %FF for anything
    else. !
  findbasetype PROCEDURE (t WORD) RETURNS (k BYTE)
  LOCAL
    p PSYM
  ENTRY
    IF t
    CASE %73 %74 %75 THEN k := BYTE t
    ELSE
      p := symaddr(t)
      IF p^.kind
      CASE %78 THEN k := findbasetype(p^.vlo)
      CASE %77 THEN k := %77
      CASE %7E THEN k := %73
      CASE %76 THEN k := findbasetype(p^.vhi)
      ELSE
        error(%FF)
      FI
    FI
  END findbasetype

  ! A type: BYTE (%73), WORD (%74), LONG (%75), ARRAY, RECORD, a type name; warning %3C for anything else. !
  typespec PROCEDURE RETURNS (t WORD)
  LOCAL
    n WORD
  ENTRY
    t := %73
    IF typ
    CASE %50 THEN
      IF tok
      CASE %AC THEN t := %73
      CASE %B3 THEN t := %74
      CASE %D5 THEN t := %75
      CASE %B4 THEN
        n := newsymbol
        t := n
        arraytype(n)
      CASE %BA THEN
        n := newsymbol
        t := n
        recordec(n)
      ELSE
        eolerror(%3C)
      FI
    CASE %53 THEN
      IF tok
      CASE %78 THEN t := curid
      ELSE
      FI
    ELSE
      eolerror(%3C)
    FI
  END typespec

  ! TYPE: name type .. (kind %78: vhi the size, vlo the type). !
  typedecls PROCEDURE
  LOCAL
    et WORD
    sz WORD
    n WORD
  ENTRY
    nostars := TRUE
    DO
      IF typ <> %54 THEN
        IF tok = %53 ANDIF iscond = 0 THEN
          directive
          REPEAT
        FI
        IF tok = %97 THEN
          eolerror(%52)
          advance
        FI
        nostars := 0
        EXIT
      FI
      n := curid
      advance
      et := typespec
      sz := getsize(et, 0)
      symptr := symaddr(n)
      symptr^.kind := %78
      symptr^.attr := 4
      symptr^.vhi := sz
      symptr^.vlo := et
      advance
    OD
  END typedecls
END types
