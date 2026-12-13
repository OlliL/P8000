! asplzio.p: /bin/as 0x1028..0x1624 (PLZ/SYS), the PLZ I/O package of as ("plzio 810325"), the older version of
  src/lib/libp/PLZ.IO.N.p: GETSEQ with a 5-argument translate, PUTSEQ through a buffer of 256 bytes on the stack
  (it does not advance in its source: a record longer than 256 bytes repeats its start), OPEN with mode 0666, its
  errors by mode, a temporary file /tmp/T<pid><unit> unlinked at once. !

plzio MODULE

CONSTANT
  CR := %0D
  LF := %0A
    NAMELEN := 68

EXTERNAL
  LuTable ARRAY [20 WORD]
  getpid PROCEDURE RETURNS (WORD)
  read PROCEDURE (WORD ^BYTE WORD) RETURNS (WORD)
  write PROCEDURE (WORD ^BYTE WORD) RETURNS (WORD)
  open PROCEDURE (^BYTE WORD) RETURNS (WORD)
  creat PROCEDURE (^BYTE WORD) RETURNS (WORD)
  close PROCEDURE (WORD) RETURNS (WORD)
  lseek PROCEDURE (WORD LONG WORD) RETURNS (LONG)
  unlink PROCEDURE (^BYTE) RETURNS (WORD)

INTERNAL
  version ARRAY [* BYTE] := 'plzio 810325'
  fname ARRAY [69 BYTE]
  istemp ARRAY [20 BYTE]
  tmpname ARRAY [* BYTE] := '/tmp/Txxxxx'

  tmpfile PROCEDURE (lu BYTE)
  LOCAL
    p ^BYTE
    pid WORD
    i BYTE
  ENTRY
    i := 11 - 1
    IF tmpname[i] = 'x' THEN
      p := #tmpname[i]
      i := 5
      pid := getpid
      DO
        p^ := BYTE (pid MOD 10 + '0')
        pid := pid / 10
        p := DEC p
        i -= 1
        IF i = 0 THEN EXIT FI
      OD
    FI
    i := 0
    p := #tmpname[0]
    DO
      IF i = 11 THEN EXIT FI
      fname[i] := p^
      p := INC p
      i += 1
    OD
    fname[i] := lu + 'A'
    fname[i + 1] := 0
  END tmpfile

  setname PROCEDURE (s ^BYTE)
  LOCAL
    i WORD
  ENTRY
    i := 0
    DO
      IF s = NIL ORIF s^ = CR ORIF s^ = ';' ORIF s^ = ' ' ORIF s^ = %09 ORIF s^ = 0 ORIF i = NAMELEN THEN EXIT FI
      fname[i] := s^
      s := INC s
      i += 1
    OD
    fname[i] := 0
  END setname

  translate PROCEDURE (c1 BYTE, c2 BYTE, src ^BYTE, dst ^BYTE, n WORD)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      IF src^ = c1 THEN dst^ := c2 ELSE dst^ := src^ FI
      src := INC src
      dst := INC dst
      n -= 1
    OD
  END translate

GLOBAL
  GETSEQ PROCEDURE (lu BYTE, buf ^BYTE, n WORD) RETURNS (count WORD, rc BYTE)
  ENTRY
    count := read(LuTable[lu], buf, n)
    IF count = %FFFF THEN
      rc := %C6
      count := 0
    ELSE
      IF count = 0 ANDIF n <> 0 THEN
        rc := %C9
      ELSE
        rc := %80
        translate(LF, CR, buf, buf, count)
      FI
    FI
  END GETSEQ

  PUTSEQ PROCEDURE (lu BYTE, buf ^BYTE, n WORD) RETURNS (count WORD, rc BYTE)
  LOCAL
    len WORD
    w WORD
    lbuf ARRAY [256 BYTE]
  ENTRY
    count := 0
    rc := %80
    DO
      IF n = 0 THEN EXIT FI
      IF n > 256 THEN len := 256 ELSE len := n FI
      n := n - len
      translate(CR, LF, buf, #lbuf[0], len)
      w := write(LuTable[lu], #lbuf[0], len)
      IF w = %FFFF THEN
        rc := %C6
        count := 0
        EXIT
      FI
      count := count + w
    OD
  END PUTSEQ

  OPEN PROCEDURE (lu BYTE, name ^BYTE, mode BYTE) RETURNS (rc BYTE)
  LOCAL
    r WORD
    fd WORD
  ENTRY
    setname(name)
    IF fname[0] = 0 THEN
      tmpfile(lu)
      istemp[lu] := 1
    FI
    IF mode
      CASE 0 THEN
        fd := open(#fname[0], 0)
      CASE 1 THEN
        fd := creat(#fname[0], %1B6)
        IF fd <> %FFFF THEN
          fd := close(fd)
          fd := open(#fname[0], 2)
        FI
      CASE 2 THEN
        fd := open(#fname[0], 0)
        IF fd <> %FFFF THEN fd := creat(#fname[0], %1B6) FI
      CASE 3 THEN
        fd := open(#fname[0], 2)
        IF fd = %FFFF THEN
          fd := creat(#fname[0], %1B6)
          fd := close(fd)
          fd := open(#fname[0], 2)
        FI
    ELSE
      fd := %FFFF
    FI
    IF fd = %FFFF THEN
      IF mode
        CASE 0 THEN rc := %C7
        CASE 1 THEN rc := %C6
        CASE 2 THEN rc := %D0
        CASE 3 THEN rc := %C6
      ELSE
        rc := %C1
      FI
      istemp[lu] := 0
    ELSE
      LuTable[lu] := fd
      IF istemp[lu] = 0 THEN
        rc := %80
      ELSE
        r := unlink(#fname[0])
        IF r = 0 THEN rc := %82 ELSE rc := %C6 FI
      FI
    FI
  END OPEN

  SEEK PROCEDURE (lu BYTE, hi WORD, lo WORD, mode BYTE) RETURNS (rc BYTE)
  LOCAL
    pos LONG
  ENTRY
    pos := LONG hi * 256 * 256 + LONG lo
    pos := lseek(LuTable[lu], pos, WORD mode)
    IF -1 = pos THEN rc := %C6 ELSE rc := %80 FI
  END SEEK

  DELETE PROCEDURE (lu BYTE, name ^BYTE) RETURNS (rc BYTE)
  LOCAL
    r WORD
  ENTRY
    IF name = NIL THEN
      rc := %C6
    ELSE
      setname(name)
      r := unlink(#fname[0])
      IF r = 0 THEN rc := %80 ELSE rc := %C6 FI
    FI
  END DELETE

  CLOSE PROCEDURE (lu BYTE) RETURNS (rc BYTE)
  ENTRY
    rc := BYTE close(LuTable[lu])
    IF rc = 0 THEN rc := %80 ELSE rc := %C6 FI
    IF istemp[lu] <> 0 THEN
      tmpfile(lu)
      rc := DELETE(lu, #fname[0])
      istemp[lu] := 0
    FI
  END CLOSE

  TRUNC PROCEDURE (lu BYTE) RETURNS (rc BYTE)
  ENTRY
    rc := %80
  END TRUNC

END plzio
