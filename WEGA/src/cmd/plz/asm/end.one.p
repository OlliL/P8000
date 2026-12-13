! end.one.p: /bin/as 0xb552..0xb56a (PLZ/SYS), module endone of the overlay of pass 1 (u8as: e.end.on (the end of the
  name guessed)), with its data 0x6472..0x6d00: p2main and finishobj empty (the resident part calls them; in the
  overlays of pass 2 they do the work), the rest of the data !

endone MODULE


INTERNAL
  pad1 ARRAY [1001 WORD]
  mark ARRAY [2 WORD] := [%AAAA %5555]
  pad2 ARRAY [92 WORD]

GLOBAL
  ! Empty in pass 1 (the resident part calls it; the overlay of pass 2 has the real one). !
  p2main PROCEDURE
  ENTRY
  END p2main

  ! Empty in pass 1. !
  finishobj PROCEDURE
  ENTRY
  END finishobj
END endone
