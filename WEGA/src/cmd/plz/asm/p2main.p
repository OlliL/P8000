! p2main.p: /lib/as2 and /lib/asz2 0x2c6a..0x2d5e (PLZ/SYS), module p2main of the overlay of pass 2 (u8as: e.p2main),
  with its data 0x59f4..0x5a16: the order of pass 2 and the summary of the errors (p2main), the rest of the object
  buffer (finishobj) !

p2main MODULE

CONSTANT
  CR := %0D
  TRUE := %FF
  FALSE := 0
  UNIX := 1

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]
  REC RECORD [kind b1 BYTE f2 f4 WORD b6 b7 BYTE f8 fa WORD bc bd BYTE]
  PREC ^REC

EXTERNAL
  PUTSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  put PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  putdec3 PROCEDURE (WORD ^BYTE)
  quit PROCEDURE (WORD)
  closeall PROCEDURE
  inip2f PROCEDURE
  listinit PROCEDURE
  listerrors PROCEDURE
  pass2 PROCEDURE
  ERRCNT WORD
  mlist BYTE
  ovfflag WORD
  RCODE BYTE
  RET_BYTE WORD
  verbose BYTE
  objbuffer ARRAY [128 BYTE]
  objcount WORD

GLOBAL
  ovbase WORD := %8E38
  x59f6 ARRAY [* BYTE] := 'Assembly complete%R'
  x5a08 ARRAY [* BYTE] := '%R'
  x5a09 ARRAY [* BYTE] := '   0 error'
  x5a13 ARRAY [* BYTE] := 's%R%00'

GLOBAL
  p2main PROCEDURE
  ENTRY
    inip2f
    listinit
    pass2
    listerrors
    putdec3(ERRCNT, #x5a09[0])
    IF ERRCNT = 1 THEN x5a13[0] := ' ' FI
    IF verbose <> 0 ORIF ERRCNT <> 0 THEN RET_BYTE, RCODE := PUTSEQ(2, #x5a08[0], 13) FI
    IF verbose <> 0 THEN RET_BYTE, RCODE := PUTSEQ(2, #x59f6[0], 18) FI
    IF mlist <> 0 THEN
      RET_BYTE, RCODE := PUTSEQ(5, #x5a08[0], 13)
      RET_BYTE, RCODE := PUTSEQ(5, #x59f6[0], 18)
    FI
    closeall
    quit(ERRCNT)
  END p2main

  finishobj PROCEDURE
  ENTRY
    IF UNIX <> 0 ORIF ovfflag <> 0 THEN RET_BYTE, RCODE := put(6, #objbuffer[0], objcount) FI
  END finishobj
END p2main
