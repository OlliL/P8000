! ovmain.p: /bin/as 0x2bf2..0x2c36 (PLZ/SYS): asmain, called by main with the command line: pass 1 (the
  overlay of /bin/as), then the loader of pass 2; in the overlay (inovl set) pass 2. ovend: the end of an overlay. !

ovmain MODULE

CONSTANT
  TRUE := %FF

EXTERNAL
  ovload PROCEDURE
  pass1 PROCEDURE (^BYTE)
  pass2 PROCEDURE
  ovend2 PROCEDURE
  inovl BYTE

GLOBAL
  asmain PROCEDURE (cmd ^BYTE)
  ENTRY
    IF inovl = 0 THEN
      pass1(cmd)
      inovl := TRUE
      ovload
    FI
    pass2
  END asmain

  ovend PROCEDURE
  ENTRY
    IF inovl <> 0 THEN ovend2 FI
  END ovend
END ovmain
