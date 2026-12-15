! ZcodeFilte.p: /usr/lib/plzcg2 0xf356..0xf4d2 (PLZ/SYS), its data 0xa23a..0xa2a6: the bytes of the Z code without the
  records around them !

zcodefilte MODULE

CONSTANT
  EINSTR := 0
  EEND := 3
  RENTER := 3
  ESTMT := %0C
  RMOD := %0C
  EPARMS := %20
  RBYTE := %20
  RNREP := %41

EXTERNAL
  getzb PROCEDURE RETURNS (BYTE)
  fatal PROCEDURE (BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ZcodeFilte.p%T1.1 11/05/81 12:35:18 - 87wega3.2c.%00'

GLOBAL
  zleft BYTE  ! the bytes left in the record RNREP !

INTERNAL
  ztype BYTE

GLOBAL
  zcount WORD  ! the place in the Z code !

GLOBAL

  zcbyte PROCEDURE RETURNS (b BYTE)
  ENTRY
    IF zleft > 0 THEN
      b := getzb
      zcount += 1
      zleft -= 1
    ELSE
      DO
        IF getzb
        CASE 0 THEN
        CASE RENTER THEN
          fatal(195)
        CASE RNREP THEN
          zleft := getzb
          ztype := getzb
          IF zleft <> 0 THEN
            b := getzb
            zcount += 1
            zleft -= 1
            EXIT
          FI
        CASE RBYTE THEN
          b := getzb
          zcount += 1
          EXIT
        ELSE
          fatal(196)
        FI
      OD
    FI
  END zcbyte

  ! kind: a byte of the Z code or another record. !
  zcnext PROCEDURE RETURNS (kind BYTE, b BYTE, n BYTE)
  ENTRY
    kind := EINSTR
    IF zleft > 0 THEN
      b := getzb
      zcount += 1
      zleft -= 1
    ELSE
      DO
        IF getzb
        CASE 0 THEN
        CASE RENTER THEN
          kind := EEND
          EXIT
        CASE RNREP THEN
          zleft := getzb
          ztype := getzb
          IF zleft <> 0 THEN
            b := getzb
            zcount += 1
            zleft -= 1
            EXIT
          FI
        CASE RBYTE THEN
          b := getzb
          zcount += 1
          EXIT
        CASE RMOD THEN
          IF getzb
          CASE 0 THEN
          CASE 1 RENTER THEN
            kind := ESTMT
            b := getzb
            EXIT
          CASE 2 THEN
            kind := EPARMS
            b := getzb
            n := getzb
            EXIT
          ELSE
            fatal(198)
          FI
        ELSE
          fatal(197)
        FI
      OD
    FI
  END zcnext

END zcodefilte
