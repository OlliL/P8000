! Retype.p: /usr/lib/plzcg2 0xbe68..0xc22a (PLZ/SYS), its data 0x96e0..0x97bc: the sizes of constants, conversions and
  operators !

retype MODULE

CONSTANT
  ZLDC := 0
  SBYTE := 1
  SWORD := 3
  SLONG := 7
  SMULT := %10
  ZCALL := %16
  SCONST := %30
  SFLEX := %31
  SCONV := %32
  SLCALL := %33
  ZS2I := %3C
  ZB2W := %3D
  ZW2B := %3E
  ZW2L := %3F
  ZL2W := %40
  ZB2L := %41
  ZL2B := %42
  ZI2LI := %43
  ZS2LI := %44
  ZI2S := %45
  ZLI2S := %46
  ZLI2I := %47
  ZB2S := %48
  ZS2B := %49
  SVOID := %FF

TYPE
  PNODE ^NODE
  NODE RECORD [op BYTE sub BYTE size BYTE tag BYTE sign BYTE first BYTE val WORD val2 WORD reg WORD off WORD depth BYTE len WORD flags BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  fatal PROCEDURE (BYTE)
  nodeop PROCEDURE (PNODE) RETURNS (BYTE)
  nodesub PROCEDURE (PNODE) RETURNS (BYTE)
  nodesize PROCEDURE (PNODE) RETURNS (BYTE)
  nodeval PROCEDURE (PNODE) RETURNS (WORD)
  son PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  setnsize PROCEDURE (PNODE BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Retype.p%T1.1 11/05/81 12:18:46 - 87wega3.2c.%00'

INTERNAL

  cnvfrom PROCEDURE (p PNODE) RETURNS (size BYTE)
  ENTRY
    IF nodesub(p)
    CASE ZB2W ZB2L ZB2S ZS2I ZS2LI ZS2B THEN
      size := SBYTE
    CASE ZW2B ZW2L ZI2LI ZI2S THEN
      size := SWORD
    CASE ZL2W ZL2B ZLI2S ZLI2I THEN
      size := SLONG
    ELSE
      fatal(160)
    FI
  END cnvfrom

  cnvto PROCEDURE (p PNODE) RETURNS (size BYTE)
  ENTRY
    IF nodesub(p)
    CASE ZW2B ZL2B ZS2B ZI2S ZLI2S ZB2S THEN
      size := SBYTE
    CASE ZB2W ZL2W ZS2I ZLI2I THEN
      size := SWORD
    CASE ZB2L ZW2L ZS2LI ZI2LI THEN
      size := SLONG
    ELSE
      fatal(160)
    FI
  END cnvto

  constsize PROCEDURE (p PNODE) RETURNS (size BYTE)
  ENTRY
    IF nodeop(p)
    CASE ZLDC THEN
      IF nodeval(p) < %0100 THEN
        size := %22
      ELSE
        size := %21
      FI
    ELSE
      fatal(161)
    FI
  END constsize

  isfixed PROCEDURE (size BYTE) RETURNS (yes BYTE)
  ENTRY
    IF size
    CASE SBYTE SWORD SLONG SMULT THEN
      yes := 1
    ELSE
      yes := 0
    FI
  END isfixed

  smaller PROCEDURE (a BYTE, b BYTE) RETURNS (r BYTE)
  ENTRY
    IF a < b THEN
      r := a
    ELSE
      r := b
    FI
  END smaller

  realsize PROCEDURE (size BYTE) RETURNS (r BYTE)
  ENTRY
    IF size
    CASE %22 THEN
      r := SBYTE
    CASE %21 THEN
      r := SWORD
    CASE %20 THEN
      r := SWORD
    CASE SBYTE SWORD SLONG THEN
      r := size
    ELSE
      fatal(162)
    FI
  END realsize

  common PROCEDURE (a BYTE, b BYTE) RETURNS (r BYTE)
  ENTRY
    IF isfixed(b) = 1 THEN
      r := b
    ELSE
      IF isfixed(a) = 1 THEN
        r := a
      ELSE
        r := realsize(smaller(a, b))
      FI
    FI
  END common

  sonsize PROCEDURE (p PNODE) RETURNS (size BYTE)
  LOCAL
    k BYTE
    q PNODE
    s BYTE
  ENTRY
    size := SVOID
    k := 0
    DO
      q := son(p, k)
      IF q = NIL THEN EXIT FI
      s := nodesize(q)
      IF s
      CASE SCONV THEN
        size := cnvto(q)
      CASE SLCALL THEN
        size := SLONG
      CASE SCONST THEN
        size := smaller(size, constsize(q))
      CASE SFLEX THEN
        size := smaller(size, sonsize(q))
      ELSE
        size := s
      FI
      IF isfixed(size) = 1 THEN EXIT FI
      k += 1
    OD
  END sonsize

GLOBAL

  retype PROCEDURE (p PNODE, size BYTE)
  LOCAL
    s BYTE
    k BYTE
  ENTRY
    IF nodeop(p)
    CASE ZCALL THEN
      IF size = SLCALL THEN setnsize(p, SLONG) FI
      s := %20
    ELSE
      s := nodesize(p)
      IF s
      CASE SCONST THEN
        setnsize(p, realsize(size))
      CASE SCONV THEN
        s := cnvfrom(p)
        setnsize(p, cnvto(p))
      CASE SFLEX THEN
        s := common(size, sonsize(p))
        setnsize(p, s)
      FI
    FI
    k := 0
    DO
      IF son(p, k) = NIL THEN EXIT FI
      retype(son(p, k), s)
      k += 1
    OD
  END retype

END retype
