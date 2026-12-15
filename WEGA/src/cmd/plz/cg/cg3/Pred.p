! Pred.p: /usr/lib/plzcg3 0x7518..0x7898 (PLZ/SYS), its data 0x72d0..0x7330: conditions of the peephole !

pred MODULE

CONSTANT
  TNONE := 0
  MIMM := 1
  SBYTE := 1
  TABS := 1
  MREG := 2
  MIR := 3
  SWORD := 3
  TFRAME := 4
  MX := 5
  MBA := 6
  SLONG := 7
  MSX := %0D

TYPE
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE reg BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE tag BYTE off WORD atag BYTE val WORD]
  PRXO ^RXO
  RXO RECORD [kind BYTE base BYTE index BYTE]

EXTERNAL
  opkind PROCEDURE (PADRO) RETURNS (BYTE)
  opreg PROCEDURE (PREGO) RETURNS (BYTE)
  opbase PROCEDURE (PRXO) RETURNS (BYTE)
  oprel PROCEDURE (PADRO) RETURNS (BYTE WORD)
  opabs PROCEDURE (PADRO) RETURNS (BYTE WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Pred.p%T1.1 11/05/81 12:44:23 - 87wega3.2c.%00'

GLOBAL

  samereg PROCEDURE (o1 POPND, o2 POPND) RETURNS (yes BYTE)
  LOCAL
    r1 BYTE
    r2 BYTE
  ENTRY
    yes := 0
    IF opkind(PADRO o1)
    CASE MREG MIR MX MSX THEN
      r1 := opreg(PREGO o1)
    CASE MBA THEN
      r1 := opbase(PRXO o1)
    ELSE
      RETURN
    FI
    IF opkind(PADRO o2)
    CASE MREG MIR MX MSX THEN
      r2 := opreg(PREGO o2)
    CASE MBA THEN
      r2 := opbase(PRXO o2)
    ELSE
      RETURN
    FI
    IF r1 = r2 THEN yes := 1 FI
  END samereg

  iszero PROCEDURE (o POPND) RETURNS (yes BYTE)
  LOCAL
    tag BYTE
    atag BYTE
    n WORD
    val WORD
  ENTRY
    yes := 0
    IF opkind(PADRO o) = MIMM THEN
      tag, n := oprel(PADRO o)
      IF tag = TNONE ORIF tag = TFRAME THEN
        atag, val := opabs(PADRO o)
        IF atag = TNONE ORIF atag = TABS THEN
          IF n + val = 0 THEN
            yes := 1
          ELSE
            yes := 0
          FI
        FI
      FI
    FI
  END iszero

  ! 0..15 !
  isnibble PROCEDURE (o POPND) RETURNS (yes BYTE)
  LOCAL
    tag BYTE
    atag BYTE
    n WORD
    val WORD
  ENTRY
    yes := 0
    IF opkind(PADRO o) = MIMM THEN
      tag, n := oprel(PADRO o)
      atag, val := opabs(PADRO o)
      IF (tag = TNONE ORIF tag = TFRAME) ANDIF atag = TABS ANDIF val + n >= 0 ANDIF val + n < %10 THEN
        yes := 1
      FI
    FI
  END isnibble

  is1to16 PROCEDURE (o POPND) RETURNS (yes BYTE)
  LOCAL
    tag BYTE
    atag BYTE
    n WORD
    val WORD
  ENTRY
    yes := 0
    IF opkind(PADRO o) = MIMM THEN
      tag, n := oprel(PADRO o)
      atag, val := opabs(PADRO o)
      IF (tag = TNONE ORIF tag = TFRAME) ANDIF atag = TABS ANDIF val + n > 0 ANDIF val + n <= %10 THEN
        yes := 1
      FI
    FI
  END is1to16

  ! -1..-16 !
  isneg16 PROCEDURE (o POPND, size BYTE) RETURNS (yes BYTE)
  LOCAL
    tag BYTE
    atag BYTE
    n WORD
    val WORD
  ENTRY
    IF opkind(PADRO o) = MIMM THEN
      tag, n := oprel(PADRO o)
      atag, val := opabs(PADRO o)
      IF tag = TNONE ANDIF atag = TABS THEN
        IF size
        CASE SBYTE THEN
          val := -(val OR %FF00)
        CASE SWORD THEN
          val := -val
        CASE SLONG THEN
          RETURN
        FI
        IF val > 0 ANDIF val <= %10 THEN
          yes := 1
          RETURN
        FI
      FI
    FI
    yes := 0
  END isneg16

  ! As is1to16, without a look at the kind. !
  valis16 PROCEDURE (o POPND) RETURNS (yes BYTE)
  LOCAL
    tag BYTE
    atag BYTE
    n WORD
    val WORD
  ENTRY
    yes := 0
    tag, n := oprel(PADRO o)
    atag, val := opabs(PADRO o)
    IF (tag = TNONE ORIF tag = TFRAME) ANDIF atag = TABS ANDIF val + n > 0 ANDIF val + n <= %10 THEN
      yes := 1
    FI
  END valis16

END pred
