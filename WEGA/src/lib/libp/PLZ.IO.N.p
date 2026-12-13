! PLZ.IO.N.p: member PLZ.IO.N.o of /usr/lib/libp.a (PLZ/SYS, Zilog 02/03/82), written from the member: the PLZ
  I/O package (OPEN CLOSE GETSEQ PUTSEQ SEEK TRUNC DELETE on the logical units of LuTable). The SCCS line as in WEGA
  (Zilog, Inc. patched to 87wega3.2c.). Compiled by the plzsys and plzcg of the root (code generator 2.3). !

plzio MODULE

CONSTANT
  CR := %0D
  LF := %0A
  RECLEN := 128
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
  sccsid ARRAY [* BYTE] := '@[$]PLZ.IO.N.p%T1.1 02/03/82 12:02:36 - 87wega3.2c.%00'
  version ARRAY [* BYTE] := 'PLZ.IO.U 800918'
  fname ARRAY [69 BYTE]
  istemp ARRAY [20 BYTE]
  tmpname ARRAY [* BYTE] := 'T_xxxxx'
  rbuf ARRAY [RECLEN BYTE]

  tmpfile PROCEDURE (lu BYTE)
  LOCAL
    p ^BYTE
    pid WORD
    i BYTE
  ENTRY
    i := 7 - 1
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
      IF i = 7 THEN EXIT FI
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
      IF s = NIL ORIF s^ = CR ORIF s^ = ';' ORIF s^ = ' ' ORIF s^ = %09 THEN EXIT FI
      fname[i] := s^
      s := INC s
      i += 1
      IF i = NAMELEN THEN EXIT FI
    OD
    fname[i] := 0
  END setname

  translate PROCEDURE (c1 BYTE, c2 BYTE, p ^BYTE, n WORD)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      IF p^ = c1 THEN p^ := c2 FI
      p := INC p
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
      IF count = 0 THEN
        rc := %C9
      ELSE
        rc := %80
        translate(LF, CR, buf, count)
      FI
    FI
  END GETSEQ

  PUTSEQ PROCEDURE (lu BYTE, buf ^BYTE, n WORD) RETURNS (count WORD, rc BYTE)
  LOCAL
    len WORD
    i WORD
  ENTRY
    count := 0
    DO
      IF n > RECLEN THEN len := RECLEN ELSE len := n FI
      IF len = 0 THEN EXIT FI
      i := 0
      DO
        IF i >= len THEN EXIT FI
        IF buf^ = CR THEN
          rbuf[i] := LF
        ELSE
          rbuf[i] := buf^
        FI
        buf := INC buf
        i += 1
      OD
      n := n - len
      i := write(LuTable[lu], #rbuf[0], len)
      IF i = %FFFF ORIF i < len THEN
        rc := %C6
        EXIT
      FI
      rc := %80
      count := count + i
    OD
  END PUTSEQ

  OPEN PROCEDURE (lu BYTE, name ^BYTE, mode BYTE) RETURNS (rc BYTE)
  LOCAL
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
        fd := creat(#fname[0], %1ED)
        IF fd <> %FFFF THEN fd := close(fd) FI
        IF fd <> %FFFF THEN fd := open(#fname[0], 2) FI
      CASE 2 THEN
        fd := open(#fname[0], 0)
        IF fd <> %FFFF THEN fd := creat(#fname[0], %1ED) FI
      CASE 3 THEN
        fd := open(#fname[0], 2)
        IF fd = %FFFF THEN fd := creat(#fname[0], %1ED) FI
        IF fd <> %FFFF THEN fd := close(fd) FI
        IF fd <> %FFFF THEN fd := open(#fname[0], 2) FI
    ELSE
      fd := %FFFF
    FI
    IF fd = %FFFF THEN
      IF mode = 0 THEN
        rc := %C7
      ELSE
        rc := %C6
        istemp[lu] := 0
      FI
    ELSE
      LuTable[lu] := fd
      IF istemp[lu] = 0 THEN rc := %80 ELSE rc := %82 FI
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
