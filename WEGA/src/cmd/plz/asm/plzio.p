! plzio.p: /bin/as 0x1028..0x1624 (PLZ/SYS), the PLZ I/O package of as ("plzio 810325"), the older version of
  src/lib/libp/PLZ.IO.N.p: GETSEQ with a 5-argument translate, PUTSEQ through a buffer of 256 bytes on the stack
  (it does not advance in its source: a record longer than 256 bytes repeats its start), OPEN with mode 0666, its
  errors by mode, a temporary file /tmp/T<pid><unit> unlinked at once. !

plzio MODULE

CONSTANT
  CR := %0D
  LF := %0A
    NAMELEN := 68
#ifdef SHIPPED

TYPE
  PBY ^BYTE
#endif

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

  ! The name of the temporary file of the unit lu: /tmp/T and five digits of the process id, the letter of the
    unit. !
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

  ! The file name from s (up to CR, ;, blank, tab, NUL) into fname. !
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

  ! Copies n bytes from src to dst, c1 replaced by c2. !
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

  ! Reads n bytes from the unit lu (LF becomes CR): RCODE %80, %C9 at the end, %C6 an error. !
  GETSEQ PROCEDURE (lu BYTE, buf ^BYTE, n WORD) RETURNS (stb0index WORD, RCODE BYTE)
  ENTRY
    stb0index := read(LuTable[lu], buf, n)
    IF stb0index = %FFFF THEN
      RCODE := %C6
      stb0index := 0
    ELSE
      IF stb0index = 0 ANDIF n <> 0 THEN
        RCODE := %C9
      ELSE
        RCODE := %80
        translate(LF, CR, buf, buf, stb0index)
      FI
    FI
  END GETSEQ

  ! Writes n bytes to the unit lu in pieces of 256 (CR becomes LF); RCODE %80 or %C6. !
  PUTSEQ PROCEDURE (lu BYTE, buf ^BYTE, n WORD) RETURNS (stb0index WORD, RCODE BYTE)
  LOCAL
    len WORD
    w WORD
    ifilebuf ARRAY [256 BYTE]
#ifdef SHIPPED
    q PBY
#endif
  ENTRY
    stb0index := 0
    RCODE := %80
#ifdef SHIPPED
    q := PBY (WORD buf)
#endif
    DO
      IF n = 0 THEN EXIT FI
      IF n > 256 THEN len := 256 ELSE len := n FI
      n := n - len
#ifdef SHIPPED
      translate(CR, LF, #q^, #ifilebuf[0], len)
#else
      translate(CR, LF, buf, #ifilebuf[0], len)
#endif
      w := write(LuTable[lu], #ifilebuf[0], len)
      IF w = %FFFF THEN
        RCODE := %C6
        stb0index := 0
        EXIT
      FI
      stb0index := stb0index + w
#ifdef SHIPPED
      ! on to the next block (the original writes the first 256 bytes again) !
      q := PBY (WORD q + len)
#endif
    OD
  END PUTSEQ

  ! Opens the unit lu: mode 0 read, 1 create and read/write, 2 create when it exists (guess), 3 read/write,
    created when missing; no name: a temporary file, unlinked at once (RCODE %82). RCODE %80, or %C7 not found, %C6,
    %D0, %C1. !
  OPEN PROCEDURE (lu BYTE, name ^BYTE, mode BYTE) RETURNS (RCODE BYTE)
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
        CASE 0 THEN RCODE := %C7
        CASE 1 THEN RCODE := %C6
        CASE 2 THEN RCODE := %D0
        CASE 3 THEN RCODE := %C6
      ELSE
        RCODE := %C1
      FI
      istemp[lu] := 0
    ELSE
      LuTable[lu] := fd
      IF istemp[lu] = 0 THEN
        RCODE := %80
      ELSE
        r := unlink(#fname[0])
        IF r = 0 THEN RCODE := %82 ELSE RCODE := %C6 FI
      FI
    FI
  END OPEN

  ! Moves the unit lu to the long hi:lo (lseek mode); RCODE %80 or %C6. !
  SEEK PROCEDURE (lu BYTE, hi WORD, lo WORD, mode BYTE) RETURNS (RCODE BYTE)
  LOCAL
    pos LONG
  ENTRY
    pos := LONG hi * 256 * 256 + LONG lo
    pos := lseek(LuTable[lu], pos, WORD mode)
    IF -1 = pos THEN RCODE := %C6 ELSE RCODE := %80 FI
  END SEEK

  ! Removes the file name; RCODE %80 or %C6. !
  DELETE PROCEDURE (lu BYTE, name ^BYTE) RETURNS (RCODE BYTE)
  LOCAL
    r WORD
  ENTRY
    IF name = NIL THEN
      RCODE := %C6
    ELSE
      setname(name)
      r := unlink(#fname[0])
      IF r = 0 THEN RCODE := %80 ELSE RCODE := %C6 FI
    FI
  END DELETE

  ! Closes the unit lu (a temporary file is removed); RCODE %80 or %C6. !
  CLOSE PROCEDURE (lu BYTE) RETURNS (RCODE BYTE)
  ENTRY
    RCODE := BYTE close(LuTable[lu])
    IF RCODE = 0 THEN RCODE := %80 ELSE RCODE := %C6 FI
    IF istemp[lu] <> 0 THEN
      tmpfile(lu)
      RCODE := DELETE(lu, #fname[0])
      istemp[lu] := 0
    FI
  END CLOSE

  ! Does nothing (RCODE %80). !
  TRUNC PROCEDURE (lu BYTE) RETURNS (RCODE BYTE)
  ENTRY
    RCODE := %80
  END TRUNC

END plzio
