! main.p: /bin/as 0x2bf2..0x2c36 (PLZ/SYS): asmain, called by main with the command line: pass 1 (the
  overlay of /bin/as), then the loader of pass 2; in the overlay (inovl set) pass 2. flushobj: the end of an overlay. !

main MODULE

CONSTANT
  TRUE := %FF

EXTERNAL
  overlay PROCEDURE
  pass1 PROCEDURE (^BYTE)
  p2main PROCEDURE
  finishobj PROCEDURE
  inovl BYTE

GLOBAL

  ! pass1 in the resident part with its overlay, then the overlay of pass 2 loaded (overlay) and p2main. !
  asmain PROCEDURE (cmd ^BYTE)
  ENTRY
    IF inovl = 0 THEN
      pass1(cmd)
      inovl := TRUE
      overlay
    FI
    p2main
  END asmain

  ! The end of the overlay of pass 2 (finishobj), when it is loaded. !
  flushobj PROCEDURE
  ENTRY
    IF inovl <> 0 THEN finishobj FI
  END flushobj
END main
