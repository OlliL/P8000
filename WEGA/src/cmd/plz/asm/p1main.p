! p1main.p: /bin/as 0x2c6a..0x2cdc (PLZ/SYS), module p1main of the overlay of pass 1 (u8as: s.p1main, there in
  PLZ/ASM), with its data 0x59f4..0x5a06: the order of pass 1 (pass1) !

p1main MODULE

CONSTANT
  CR := %0D
  TRUE := %FF
  FALSE := 0
  UNIX := 1

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  PW ^WORD
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]

EXTERNAL
  scan ^BYTE
  cmdline PROCEDURE
  stpage PROCEDURE
  pbody PROCEDURE
  jumpall PROCEDURE
  iputbyte PROCEDURE (BYTE)
  put PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  PUTSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  ifilebuf ARRAY [256 BYTE]
  ifilecount WORD
  RET_BYTE WORD
  RCODE BYTE
  verbose BYTE

GLOBAL
  ovbase WORD := %8E38
  p1msg ARRAY [* BYTE] := 'Pass 1 complete%R'

GLOBAL
  ! The order of pass 1: the command line, the memory, the body of the source (pbody), jumpall, record 3 (the end)
    and the rest of ifilebuf to the intermediate file, "Pass 1 complete" with -v. !
  pass1 PROCEDURE (cmd ^BYTE)
  ENTRY
    scan := cmd
    cmdline
    stpage
    pbody
    jumpall
    iputbyte(3)
    RET_BYTE, RCODE := put(7, #ifilebuf[0], ifilecount)
    IF verbose = TRUE THEN RET_BYTE, RCODE := PUTSEQ(2, #p1msg[0], 16) FI
  END pass1
END p1main
