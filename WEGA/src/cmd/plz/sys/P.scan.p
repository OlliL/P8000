! P.scan.p: /usr/bin/plzsys 0x6c80..0x71b6 (PLZ/SYS), its data 0x79dc..0x7d6a: the scanner: next gives the next token
  !

scan MODULE

CONSTANT
  IDENT := 1
  STRTOK := 3
  EOFTOK := 4
  ASSIGN := %21
  DOTDOT := %24
  DOTS3 := %26
  KLONG := %54
  KLINT := %8E
  KSINT := %91
  NONE := %FF

TYPE
  PB ^BYTE
  BA ARRAY [256 BYTE]
  PBA ^BA

EXTERNAL
  error PROCEDURE (BYTE)
  empty3 PROCEDURE
  nextch PROCEDURE
  scanerr PROCEDURE (BYTE)
  chkdelim PROCEDURE
  decimal PROCEDURE
  digit PROCEDURE RETURNS (BYTE BYTE)
  hexnum PROCEDURE
  trace PROCEDURE (BYTE)
  rdword PROCEDURE RETURNS (WORD)
  newline BYTE
  noext BYTE
  nextlen BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.scan.p%T1.1 11/05/81 10:43:48 - 87wega3.2c.%00'
  idbuf ARRAY [257 BYTE]  ! the length, the characters !
  idptr PB

GLOBAL
  tok BYTE := %FF  ! the current token !
  tokval WORD := %FFFF  ! its value: a number, the first two characters of a string !
  ident PB := #idbuf[0]  ! its characters !
  ch BYTE  ! the current character !
  nskipped BYTE  ! skip1 has passed over so many errors !
  cached BYTE  ! find has searched the token !
  prevpos BYTE  ! the position of the token before (its column in the line) !
  tokpos BYTE  ! of the current token !
  prevch BYTE  ! the character before the token !
  cclass ARRAY [128 BYTE] := [1 0 0 0 0 0 0 0 0 4 4 0 4 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 4 4 0 5 0 3 0 2 5 5 5 5
      4 5 5 5 8 8 8 8 8 8 8 8 8 8 4 4 5 5 5 5 0 6 6 6 6 6 6 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 5 0 5 5 9 0 6 6 6
      6 6 6 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 0 0 0 0 4]  ! the classes of the characters (C..) !

INTERNAL
  opers1 ARRAY [32 BYTE] := [5 %0F 1 %2B 1 %2D 1 %2A 1 %2F 1 %28 1 %29 1 %5B 1 %5D 1 %2E 1 %23 1 %5E 1 %3D 1 %3C 1
      %3E 1 %3F]  ! the first token code, the number, the length of the words, then the words with their length !
  opers2 ARRAY [23 BYTE] := [%1E 7 2 %3C %3D 2 %3E %3D 2 %3C %3E 2 %3A %3D 2 %2B %3D 2 %2D %3D 2 %2E ...]
  words2 ARRAY [17 BYTE] := [%28 5 2 %49 %46 2 %46 %49 2 %44 %4F 2 %4F %44 2 %4F %52]
  words3 ARRAY [38 BYTE] := [%37 9 3 %41 %4E %44 3 %41 %42 %53 3 %44 %45 %43 3 %45 %4E %44 3 %49 %4E %43 3 %4D %4F
      %44 3 %4E %4F %54 3 %58 %4F %52 3 %4E %49 %4C]
  words4 ARRAY [52 BYTE] := [%4B %0A 4 %42 %59 %54 %45 4 %43 %41 %53 %45 4 %45 %4C %53 %45 4 %45 %58 %49 %54 4 %46
      %52 %4F %4D 4 %54 %48 %45 %4E 4 %54 %59 %50 %45 4 %57 %4F %52 %44 4 %4F %52 %49 %46 4 %4C %4F %4E %47]
  words5 ARRAY [26 BYTE] := [%5F 4 5 %41 %52 %52 %41 %59 5 %45 %4E %54 %52 %59 5 %4C %4F %43 %41 %4C 5 %41 %4E %44
      %49 %46]
  words6 ARRAY [44 BYTE] := [%6E 6 6 %47 %4C %4F %42 %41 %4C 6 %4D %4F %44 %55 %4C %45 6 %52 %45 %43 %4F %52 %44 6
      %52 %45 %50 %45 %41 %54 6 %52 %45 %54 %55 %52 %4E 6 %53 %49 %5A %45 %4F %46]
  words7 ARRAY [18 BYTE] := [%79 2 7 %49 %4E %54 %45 %47 %45 %52 7 %52 %45 %54 %55 %52 %4E %53]
  words8 ARRAY [29 BYTE] := [%82 3 8 %43 %4F %4E %53 %54 %41 %4E %54 8 %45 %58 %54 %45 %52 %4E %41 %4C 8 %49 %4E %54
      %45 %52 %4E %41 %4C]
  words9 ARRAY [12 BYTE] := [%8C 1 9 %50 %52 %4F %43 %45 %44 %55 %52 %45]
  words12 ARRAY [28 BYTE] := [%8E 2 %0C %4C %4F %4E %47 %5F %49 %4E %54 %45 %47 %45 %52 %0C %4C %4F %4E %47 %7F %49
      %4E %54 %45 %47 %45 %52]
  words13 ARRAY [31 BYTE] := [%91 2 %0D %53 %48 %4F %52 %54 %5F %49 %4E %54 %45 %47 %45 %52 %0D %53 %48 %4F %52 %54
      %7F %49 %4E %54 %45 %47 %45 %52 0]
  ! the tables by the length of the word !
  words ARRAY [15 PBA] := [NIL NIL PBA #words2[0] PBA #words3[0] PBA #words4[0] PBA #words5[0] PBA #words6[0] PBA
      #words7[0] PBA #words8[0] PBA #words9[0] NIL NIL PBA #words12[0] PBA #words13[0] NIL]
  opers PBA := PBA #opers1[0]
  operpair PBA := PBA #opers2[0]

GLOBAL

  ! An object from the list of initial values. !
  getptr PROCEDURE RETURNS (o WORD)
  ENTRY
    o := rdword
  END getptr

  ! Whether two names are equal; fold %20: q is upper case, p lower case. !
  same PROCEDURE (p PB, q PB, fold BYTE) RETURNS (r BYTE)
  LOCAL
    n BYTE
  ENTRY
    n := q^
    IF q^ <> p^ THEN
      r := 0
    ELSE
      DO
        IF n = 0 THEN
          r := 1
          EXIT
        FI
        q := INC q
        p := INC p
        IF q^ XOR fold <> p^ THEN
          r := 0
          EXIT
        FI
        n -= 1
      OD
    FI
  END same

INTERNAL

  ! The character behind a % in a string; 1: the string ends (%'). !
  escape PROCEDURE RETURNS (ended BYTE)
  LOCAL
    d BYTE
    bad BYTE
  ENTRY
    empty3
    ended := 0
    nextch
    IF ch
    CASE 'R' 'r' THEN
      ch := %0D
    CASE 'L' 'l' THEN
      ch := %0A
    CASE 'P' 'p' THEN
      ch := %0C
    CASE 'T' 't' THEN
      ch := 9
    CASE 'Q' 'q' THEN
      ch := %27
    CASE %25 THEN
      ch := %25
    CASE %27 THEN
      error(12)
      ch := %25
      ended := 1
    ELSE
      d, bad := digit
      IF bad = 0 THEN
        nextch
        ch, bad := digit
        IF bad = 0 THEN
          ch += d * %10
          RETURN
        FI
      FI
      scanerr(12)
    FI
  END escape

  ! Adds ch to the token (error 230 at 255 characters). !
  addch PROCEDURE
  ENTRY
    empty3
    IF ident^ = 0 - 1 THEN
      scanerr(230)
      ident^ := 0
      idptr := INC ident
    ELSE
      idptr^ := ch
      ident^ += 1
      idptr := INC idptr
    FI
  END addch

  ! The token code of the current word in a table, %FF none. !
  keyword PROCEDURE (p PBA, fold BYTE) RETURNS (t BYTE)
  LOCAL
    size BYTE
    stop BYTE
    i BYTE
  ENTRY
    empty3
    IF p = NIL THEN
      t := NONE
    ELSE
      t := p^[0]
      stop := p^[1] + t
      size := p^[2] + 1
      i := 2
      DO
        IF t >= stop THEN
          t := NONE
          EXIT
        FI
        IF same(ident, #p^[i], fold) = 1 THEN EXIT FI
        t += 1
        i += size
      OD
    FI
  END keyword

GLOBAL

  ! The next token: blanks and comments are passed over; a word is an identifier or a word of the language
    (LONG\x7FINTEGER is the old form of LONG_INTEGER); numbers, strings, operators. !
  next PROCEDURE
  LOCAL
    fold BYTE
    p PB
    e BYTE
  ENTRY
    trace(1)
    empty3
    prevch := ch
    nskipped := 0
    cached := 0
    ident^ := 0
    idptr := INC ident
    newline := 0
    DO
      IF cclass[ch]
      CASE 4 THEN
        IF ch = '!' THEN
          DO
            nextch
            IF ch = '!' THEN EXIT FI
          OD
          nextch
        ELSE
          IF ch = ':' THEN
            nextch
            IF ch <> '=' THEN REPEAT FI
            nextch
            tok := ASSIGN
            EXIT
          FI
          nextch
        FI
      CASE 7 6 THEN
        DO
          addch
          nextch
          IF cclass[ch] < 6 THEN EXIT FI
        OD
        chkdelim
        IF ident^ > %0D THEN
          tok := IDENT
          IF ident^ <= %7F THEN EXIT FI
          ident^ := %7F
          EXIT
        FI
        p := INC ident
        IF p^ > %5A THEN
          fold := %20
        ELSE
          fold := 0
        FI
        tok := keyword(words[ident^], fold)
        IF tok = NONE THEN tok := IDENT FI
        IF tok = %92 THEN tok := KSINT FI
        IF tok = %8F THEN tok := KLINT FI
        IF noext = 0 ORIF tok <> KLINT ANDIF tok <> KLONG THEN EXIT FI
        tok := IDENT
        EXIT
      CASE 5 THEN
        addch
        nextch
        IF cclass[ch] = 5 THEN
          addch
          tok := keyword(operpair, 0)
          IF tok = DOTDOT THEN
            nextch
            addch
            IF ch <> '.' THEN scanerr(11) FI
            tok := DOTS3
            nextch
            EXIT
          FI
          IF tok <> NONE THEN
            nextch
            EXIT
          FI
          idptr := DEC idptr
          ident^ -= 1
        FI
        tok := keyword(opers, 0)
        IF tok <> NONE THEN EXIT FI
        scanerr(11)
        nextch
      CASE 8 THEN
        decimal
        EXIT
      CASE 3 THEN
        hexnum
        EXIT
      CASE 2 THEN
        DO
          nextch
          IF ch = %25 THEN
            e := escape
            IF e = 1 THEN
              addch
              EXIT
            FI
          ELSE
            IF ch = %27 THEN EXIT FI
          FI
          addch
        OD
        tok := STRTOK
        nextch
        chkdelim
        p := INC ident
        tokval := WORD p^
        IF ident^
        CASE 0 THEN
          scanerr(14)
          EXIT
        CASE 1 THEN
          EXIT
        FI
        p := INC p
        tokval += WORD p^ * %0100
        EXIT
      CASE 1 THEN
        tok := EOFTOK
        ch := ' '
        EXIT
      ELSE
        scanerr(15)
        nextch
      FI
    OD
    prevpos := tokpos
    tokpos := nextlen - 2
  END next

END scan
