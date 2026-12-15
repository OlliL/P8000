! Identify.p: /usr/lib/plzcg2 0xa922..0xace2 (PLZ/SYS), its data 0x8804..0x8966: the next Z code: its prefix and the
  numbers in it !

identify MODULE

CONSTANT
  EINSTR := 0
  EEND := 3
  ESTMT := %0C
  EPARMS := %20

TYPE
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]
  RNG RECORD [lo BYTE hi BYTE code BYTE how BYTE]

EXTERNAL
  fatal PROCEDURE (BYTE)
  isempty PROCEDURE RETURNS (BYTE)
  findrange PROCEDURE (BYTE BYTE) RETURNS (BYTE)
  newcode PROCEDURE (BYTE BYTE BYTE WORD WORD) RETURNS (PNODE)
  stmtcode PROCEDURE (BYTE PNODE) RETURNS (PNODE)
  readforms PROCEDURE (BYTE BYTE) RETURNS (PNODE)
  zcbyte PROCEDURE RETURNS (BYTE)
  zcnext PROCEDURE RETURNS (BYTE BYTE BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Identify.p%T1.1 11/05/81 12:12:17 - 87wega3.2c.%00'

GLOBAL
  ! the Z codes with a number in them: first, last, its code in templates, how the number is made !
  ranges ARRAY [40 RNG] := [[0 %0F %7C 0] [%10 %1F %7D 0] [%20 %20 %7F 4] [%21 %24 %69 1] [%25 %28 %68 1] [%33 %33
      %53 0] [%34 %34 %54 0] [%80 %90 %7F 0] [%91 %93 %4E 2] [%98 %9F %4F 1] [%A0 %A7 %50 1] [%A8 %AF %A8 3] [%B0 %B7
      %B0 3] [%B8 %BF %B8 3] [%C0 %C7 %C0 3] [%C8 %CF %C8 3] [%D0 %D7 %D0 3] [%D8 %DF %D8 3] [%E0 %E7 %E0 3] [%E8 %EF
      %E8 3] [%F0 %F7 %F0 3] [%F8 %FF %F8 3] [%FF 0 ...] [%70 %77 %70 3] [%78 %7F %78 3] [%80 %90 %3D 0] [%98 %9F %98
      3] [%A0 %A7 %A0 3] [%A8 %AF %A8 3] [%B0 %B7 %B0 3] [%B8 %BF %B8 3] [%C0 %C7 %C0 3] [%C8 %CF %C8 3] [%D0 %D7 %D0
      3] [%D8 %DF %D8 3] [%E0 %E7 %E0 3] [%E8 %EF %E8 3] [%F0 %F7 %F0 3] [%FF 0 ...] [0 ...]]

INTERNAL
  shorts ARRAY [23 BYTE] := [%F8 %F9 2 3 0 %7A %7B %70 %74 %75 %55 0 0 0 %0E 0 0 0 %48 %45 %4B %4C 0]

INTERNAL

  rangeval PROCEDURE (b BYTE, lo BYTE, how BYTE) RETURNS (r WORD)
  LOCAL
    v WORD
  ENTRY
    v := WORD (b - lo)
    IF how
    CASE 0 THEN
      r := v
    CASE 1 THEN
      r := v + 1
    CASE 2 THEN
      r := v * 2
    CASE 3 THEN
      r := WORD (b AND 7)
      IF r > 3 THEN r := r OR %FFF8 FI
    CASE 4 THEN
      r := %FFFF
    ELSE
      fatal(7)
    FI
  END rangeval

  shortcode PROCEDURE (pre BYTE, b BYTE) RETURNS (how BYTE, code BYTE, val WORD)
  LOCAL
    k BYTE
  ENTRY
    k := findrange(pre, b)
    IF k < %27 THEN
      code := ranges[k].code
      val := rangeval(b, ranges[k].lo, ranges[k].how)
      IF ranges[k].how
      CASE 0 1 2 4 THEN
        how := 1
      ELSE
        how := 0
      FI
    ELSE
      how := 0
      val := 0
      code := b
    FI
  END shortcode

  speccode PROCEDURE (b BYTE) RETURNS (val WORD, code BYTE)
  ENTRY
    IF b
    CASE 0 THEN
      val := %7FFF
    CASE 1 THEN
      val := WORD (-%8000)
    CASE 5 6 7 8 9 %0A %12 %13 %14 %15 THEN
      val := %8000
    CASE 2 3 %0E THEN
      val := 0
    ELSE
      fatal(8)
    FI
    code := shorts[b]
  END speccode

  plaincode PROCEDURE (b BYTE) RETURNS (val WORD, code BYTE)
  ENTRY
    val := 0
    code := b
  END plaincode

  prefixed PROCEDURE (pre BYTE, b BYTE) RETURNS (how BYTE, val WORD, code BYTE)
  ENTRY
    IF pre
    CASE %3A THEN
      how := 5
      val, code := speccode(b)
    CASE %3B THEN
      how := 4
      val, code := plaincode(b)
    ELSE
      fatal(9)
    FI
  END prefixed

GLOBAL

  ! One statement: up to the end of its tree. !
  readtree PROCEDURE RETURNS (p PNODE, parms BYTE, last BYTE)
  LOCAL
    how BYTE
    pre BYTE
    b BYTE
    kind BYTE
    val WORD
    val2 WORD
    nres BYTE
  ENTRY
    parms := 0
    last := 0
    DO
      val := 0
      pre := 0
      val2 := 0
      kind, b, nres := zcnext
      IF kind
      CASE EINSTR THEN
        IF b
        CASE %3A %3B THEN
          how := b
          b := zcbyte
          pre, val2, b := prefixed(how, b)
        CASE %3E THEN
          how := b
          b := zcbyte
          pre, b, val := shortcode(how, b)
        ELSE
          how := %39
          pre, b, val := shortcode(how, b)
        FI
        p := newcode(pre, how, b, val, val2)
      CASE EEND THEN
        p := NIL
        last := 1
        EXIT
      CASE ESTMT THEN
        p := stmtcode(b, p)
      CASE EPARMS THEN
        p := readforms(b, nres)
        parms := 1
      FI
      IF isempty = 1 THEN EXIT FI
    OD
  END readtree

END identify
