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

  ! Reads n bytes from the unit lu (LF becomes CR): rc %80, %C9 at the end, %C6 an error. !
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

  ! Writes n bytes to the unit lu in pieces of 256 (CR becomes LF); rc %80 or %C6. !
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

  ! Opens the unit lu: mode 0 read, 1 create and read/write, 2 create when it exists (guess), 3 read/write,
    created when missing; no name: a temporary file, unlinked at once (rc %82). rc %80, or %C7 not found, %C6,
    %D0, %C1. !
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

  ! Moves the unit lu to the long hi:lo (lseek mode); rc %80 or %C6. !
  SEEK PROCEDURE (lu BYTE, hi WORD, lo WORD, mode BYTE) RETURNS (rc BYTE)
  LOCAL
    pos LONG
  ENTRY
    pos := LONG hi * 256 * 256 + LONG lo
    pos := lseek(LuTable[lu], pos, WORD mode)
    IF -1 = pos THEN rc := %C6 ELSE rc := %80 FI
  END SEEK

  ! Removes the file name; rc %80 or %C6. !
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

  ! Closes the unit lu (a temporary file is removed); rc %80 or %C6. !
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

  ! Does nothing (rc %80). !
  TRUNC PROCEDURE (lu BYTE) RETURNS (rc BYTE)
  ENTRY
    rc := %80
  END TRUNC

END plzio
