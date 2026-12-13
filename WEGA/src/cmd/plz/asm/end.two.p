! end.two.p: /lib/as2 0x8108..0x8116 (PLZ/SYS), the last module of the overlay of pass 2 of as2 (u8as: e.end.two, the
  end of the name guessed), with its data 0x669a..0x6700: pass1 empty (the resident part calls it; the overlay of pass
  1 has the real one) and the rest of the data of as2d (two words %8E38, guess: what the data of pass 1 holds at
  0x59f4). !

endtwo MODULE


INTERNAL
  x669a ARRAY [2 WORD] := [%8E38 %8E38]
  x669e ARRAY [49 WORD]

GLOBAL
  pass1 PROCEDURE (cmd ^BYTE)
  ENTRY
  END pass1
END endtwo
