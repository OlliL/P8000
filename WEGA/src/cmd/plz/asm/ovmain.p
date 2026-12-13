! ovmain.p: /bin/as 0x2bf2..0x2c36 (PLZ/SYS): asmain, called by main with the command line: pass 1 (the
  overlay of /bin/as), then the loader of pass 2; in the overlay (inovl set) pass 2. ovend: the end of an overlay. !

ovmain MODULE

CONSTANT
  TRUE := %FF

EXTERNAL
  ovload PROCEDURE
  pass1 PROCEDURE (^BYTE)
  p2main PROCEDURE
  ovend2 PROCEDURE
  inovl BYTE

GLOBAL

  ! pass1 in the resident part with its overlay, then the overlay of pass 2 loaded (ovload) and p2main. !
  asmain PROCEDURE (cmd ^BYTE)
  ENTRY
    IF inovl = 0 THEN
      pass1(cmd)
      inovl := TRUE
      ovload
    FI
    p2main
  END asmain

  ! The end of the overlay of pass 2 (ovend2), when it is loaded. !
  ovend PROCEDURE
  ENTRY
    IF inovl <> 0 THEN ovend2 FI
  END ovend
END ovmain
