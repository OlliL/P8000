! ov1end.p: /bin/as 0xb552..0xb56a (PLZ/SYS), the last module of the overlay of pass 1, with its data
  0x6472..0x6d00: p2main and finishobj empty (the resident part calls them; in the overlays of pass 2 they do the work)
  and 2190 bytes no code reads, with %AAAA %5555 at 0x6c44: the data of pass 1 reaches to 0x6d00, above the data
  of the overlays of pass 2 (as2d 0x6700, asz2d 0x6900 bytes), so the bss behind it is not loaded over (a guess). !

ov1end MODULE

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
END ov1end
