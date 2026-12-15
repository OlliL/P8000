! Spec.p: /usr/lib/plzcg2 0xedce..0xf2ae (PLZ/SYS), its data 0x9f82..0xa1a2: the specification of a value: what is
  wanted (W...), size, the size the register has at least, byter 1: with halves, not0: not R0; the stack depth !

spec MODULE

CONSTANT
  SBYTE := 1

TYPE
  PSPEC ^SPEC
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]

EXTERNAL
  fatal PROCEDURE (BYTE)
  depths ARRAY [20 WORD]
  ndepth BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Spec.p%T1.1 11/05/81 12:31:40 - 87wega3.2c.%00'
  specs ARRAY [31 SPEC]  ! the specifications; the list of the free ones starts in element 0 !

GLOBAL

  initspec PROCEDURE
  LOCAL
    s PSPEC
  ENTRY
    s := #specs[0]
    DO
      IF s = #specs[%1E] THEN
        s^.next := 0
        EXIT
      FI
      s^.next := WORD INC s
      s := INC s
    OD
  END initspec

  newspec PROCEDURE (want BYTE, size BYTE, min BYTE, byter BYTE, not0 BYTE) RETURNS (r PSPEC)
  ENTRY
    r := PSPEC specs[0].next
    IF r = NIL THEN fatal(175) FI
    specs[0].next := r^.next
    r^.want := want
    r^.size := size
    r^.min := min
    r^.byter := byter
    r^.not0 := not0
    r^.reg := %FFFF
    r^.off := %FFFF
    r^.len := %FFFF
    r^.base := %FFFF
    IF size = SBYTE THEN r^.byter := 1 FI
    r^.next := %FFFF
  END newspec

  freespec PROCEDURE (s PSPEC)
  ENTRY
    IF s <> NIL ANDIF s^.next = %FFFF THEN
      s^.next := specs[0].next
      specs[0].next := WORD s
    FI
  END freespec

  swant PROCEDURE (s PSPEC) RETURNS (r BYTE)
  ENTRY
    r := s^.want
  END swant

  ssize PROCEDURE (s PSPEC) RETURNS (r BYTE)
  ENTRY
    r := s^.size
  END ssize

  smin PROCEDURE (s PSPEC) RETURNS (r BYTE)
  ENTRY
    r := s^.min
  END smin

  sbyter PROCEDURE (s PSPEC) RETURNS (r BYTE)
  ENTRY
    r := s^.byter
  END sbyter

  snot0 PROCEDURE (s PSPEC) RETURNS (r BYTE)
  ENTRY
    r := s^.not0
  END snot0

  setsreg PROCEDURE (s PSPEC, reg WORD)
  ENTRY
    s^.reg := reg
  END setsreg

  setsoff PROCEDURE (s PSPEC, off WORD)
  ENTRY
    s^.off := off
  END setsoff

  setslen PROCEDURE (s PSPEC, len WORD)
  ENTRY
    s^.len := len
  END setslen

  setsbase PROCEDURE (s PSPEC, base WORD)
  ENTRY
    s^.base := base
  END setsbase

  sreg PROCEDURE (s PSPEC) RETURNS (r WORD)
  ENTRY
    r := s^.reg
  END sreg

  soff PROCEDURE (s PSPEC) RETURNS (r WORD)
  ENTRY
    r := s^.off
  END soff

  slen PROCEDURE (s PSPEC) RETURNS (r WORD)
  ENTRY
    r := s^.len
  END slen

INTERNAL

  sbase PROCEDURE (s PSPEC) RETURNS (r WORD)
  ENTRY
    r := s^.base
  END sbase

GLOBAL

  initdepth PROCEDURE
  ENTRY
    ndepth := 0
    depths[0] := 0
  END initdepth

  depth PROCEDURE RETURNS (r WORD)
  ENTRY
    r := depths[ndepth]
  END depth

  adddepth PROCEDURE (n INTEGER)
  ENTRY
    depths[ndepth] += WORD n
    IF INTEGER depths[ndepth] < 0 THEN fatal(182) FI
  END adddepth

  addouter PROCEDURE (n WORD)
  ENTRY
    depths[ndepth - 1] += n
    IF INTEGER depths[ndepth - 1] < 0 THEN fatal(182) FI
  END addouter

  pushdepth PROCEDURE
  ENTRY
    IF ndepth < %13 THEN
      ndepth += 1
      depths[ndepth] := depths[ndepth - 1]
    ELSE
      fatal(180)
    FI
  END pushdepth

  popdepth PROCEDURE
  ENTRY
    IF ndepth > 0 THEN
      ndepth -= 1
    ELSE
      fatal(181)
    FI
  END popdepth

END spec
