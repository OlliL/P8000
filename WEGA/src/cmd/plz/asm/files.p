! files.p: /bin/as 0x1eec..0x2096 (PLZ/SYS): the names of the output files; puts (a string to a unit), getc (the
  source in symchunk of 512 bytes; at the end %7F twice, then ERR 199), fopen (OPEN with the messages of as). !

files MODULE

CONSTANT
  CR := %0D
  NAMELEN := 68

EXTERNAL
  GETSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  OPEN PROCEDURE (BYTE ^BYTE BYTE) RETURNS (BYTE)
  put PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  fatal PROCEDURE (BYTE)
  abort PROCEDURE
  ioerrn BYTE
  iolun BYTE

GLOBAL
  lstfnb ARRAY [71 BYTE] := [CR ...]
  objfnb ARRAY [73 BYTE] := [CR ...]
  relfnb ARRAY [71 BYTE] := [CR ...]
  name4 ARRAY [71 BYTE] := [CR ...]

INTERNAL
  n WORD
  eofcnt BYTE
  nfmsg ARRAY [* BYTE] := '%RFILE NOT FOUND: '
  p ^BYTE
  wcount WORD
  buf ARRAY [512 BYTE]
  bufn WORD
  bufp ^BYTE := #buf[0]
  errmsg ARRAY [* BYTE] := 'ERR 199%R'

GLOBAL

  ! Writes len bytes to the unit lu (fatal error 3 when that fails). !
  puts PROCEDURE (lu BYTE, s ^BYTE, len WORD)
  ENTRY
    IF len <> 0 THEN
      iolun := lu
      wcount, ioerrn := put(lu, s, len)
      IF ioerrn <> %80 THEN fatal(3) FI
    FI
  END puts

  ! The next character of the source (unit 4, symchunk of 512 bytes); %7F at the end, "ERR 199" and abort when it is
    read past the end three times; fatal error 2 for a read error. !
  getc PROCEDURE RETURNS (c BYTE)
  ENTRY
    IF bufn = 0 THEN
      iolun := 4
      bufp := #buf[0]
      bufn, ioerrn := GETSEQ(4, bufp, 512)
      IF ioerrn <> %80 THEN
        IF ioerrn = %C9 THEN
          IF bufn = 0 THEN
            eofcnt += 1
            IF eofcnt < 3 THEN
              c := %7F
              RETURN
            ELSE
              puts(2, #errmsg[0], 8)
              abort
            FI
          FI
        ELSE
          fatal(2)
        FI
      FI
    FI
    c := bufp^
    bufp := INC bufp
    bufn -= 1
  END getc

  ! Opens the unit lu with name and mode: "FILE NOT FOUND" and abort when it is not there; fatal error 1 for any
    other error (%82 is accepted for the units 7, 8, 9). !
  fopen PROCEDURE (lu BYTE, name ^BYTE, mode BYTE)
  ENTRY
    iolun := lu
    ioerrn := OPEN(lu, name, mode)
    IF ioerrn
      CASE %80 THEN
      CASE %82 THEN
        IF lu <> 7 ANDIF lu <> 8 ANDIF lu <> 9 THEN fatal(1) FI
      CASE %C7 THEN
        puts(2, #nfmsg[0], 17)
        n := 0
        p := name
        DO
          IF p^ = CR THEN EXIT FI
          n += 1
          p := INC p
        OD
        puts(2, name, n)
        abort
    ELSE
      fatal(1)
    FI
  END fopen
END files
