! noncom.p: /bin/as 0x30e8..0x31a4 (PLZ/SYS), module noncom of the overlay of pass 1 (u8as: e.noncom (the end of the
  name guessed)): the alignment of the location counter (needalign, alignpc), the signature of the intermediate file
  (putsig) !

noncom MODULE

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
  put PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  findbasetype PROCEDURE (WORD) RETURNS (BYTE)

INTERNAL
  s8k2 ARRAY [* BYTE] := 's8k2,%R'

GLOBAL
  ! Whether the type x (aliases followed) needs an even address: the kinds %74 %75 %77 (guess: WORD, LONG and a
    record or array of them). !
  needalign PROCEDURE (x WORD) RETURNS (r BYTE)
  LOCAL
    t BYTE
  ENTRY
    r := FALSE
    t := findbasetype(x)
    IF t
      CASE %74 %75 %77 THEN r := TRUE
    FI
  END needalign

  ! The address a made even when the type b needs it (needalign). !
  alignpc PROCEDURE (a WORD, b WORD) RETURNS (r WORD)
  ENTRY
    r := a
    IF a AND 1 <> 0 ANDIF needalign(b) <> 0 THEN r += 1 FI
  END alignpc

  ! Writes the signature of the intermediate file (s8k2). !
  putsig PROCEDURE (lu BYTE)
  LOCAL
    c WORD
    r BYTE
  ENTRY
    c, r := put(lu, #s8k2[0], SIZEOF s8k2 - 2)
  END putsig
END noncom
