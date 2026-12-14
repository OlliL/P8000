! cmdline.p: /bin/as 0x1960..0x1eec (PLZ/SYS): the command line: the options (-u -z -f -j -v -p -^ -@ -i -l -r
  -d string -o file, upper or lower case), the source name (.s added when missing; .S, .I, .L, .R for an upper case
  name), the names of the listing, the object, the intermediate and the relocation file; opens the source and the
  intermediate file. The callers of puts and fopen give the unit as a WORD (ldk r7). !

cmdline MODULE

CONSTANT
  CR := %0D
  TRUE := %FF
  FALSE := 0
  NAMELEN := 68

TYPE
  NAME ARRAY [71 BYTE]
  EXT ARRAY [2 BYTE]

EXTERNAL
  puts PROCEDURE (WORD ^BYTE WORD)
  copy PROCEDURE (^BYTE ^BYTE WORD)
  fopen PROCEDURE (WORD ^BYTE WORD)
  abort PROCEDURE
  plineb ARRAY [48 BYTE]
  lstfnb NAME
  objfnb NAME
  relfnb NAME
  uoption BYTE
  ovfflag WORD
  fflag BYTE
  jflag BYTE
  verbose BYTE
  print BYTE
  trace BYTE
  pcprnt BYTE
  mlist BYTE

GLOBAL
  scan ^BYTE
  ifname NAME := [CR ...]
  srcname NAME := [CR ...]

INTERNAL
  start ^BYTE
  n WORD
  ext WORD
  dirlen WORD
  iL EXT := ['.' 'i']
  iU EXT := ['.' 'I']
  iext ^BYTE := #iL[0]
  lL EXT := ['.' 'l']
  lU EXT := ['.' 'L']
  lext ^BYTE := #lL[0]
  rL EXT := ['.' 'r']
  rU EXT := ['.' 'R']
  rext ^BYTE := #rL[0]
  outflags WORD := 0
  unused WORD
  slen WORD
  sL EXT := ['.' 's']
  sU EXT := ['.' 'S']
  sext ^BYTE := #sL[0]
  msg0 ARRAY [* BYTE] := '%RASSEMBLER ERROR: '
  msg1 ARRAY [* BYTE] := '%RINVALID COMMANDLINE OPTION: '
  msg6 ARRAY [* BYTE] := '%RCOMMAND LINE ERROR: '
  cbuf ARRAY [NAMELEN BYTE]
  msg2 ARRAY [* BYTE] := '%RINVALID FILENAME: '
  msg4 ARRAY [* BYTE] := '%RFILENAME TOO LONG: '
  aout ARRAY [* BYTE] := 'a.out'
  tout ARRAY [* BYTE] := 't.out'

  ! Whether the character at scan separates words (blank, tab, parentheses). !
  isdelim PROCEDURE RETURNS (r BYTE)
  ENTRY
    IF scan^
      CASE ' ' %09 '(' ')' THEN r := TRUE
    ELSE
      r := FALSE
    FI
  END isdelim

  ! Whether the character at scan ends the command (CR or ;). !
  iseol PROCEDURE RETURNS (r BYTE)
  ENTRY
    IF scan^ = CR ORIF scan^ = ';' THEN r := TRUE ELSE r := FALSE FI
  END iseol

  ! Copies the word at scan to dst (ended by CR); returns its length (more than max: too long). !
  getword PROCEDURE (dst ^BYTE, max WORD) RETURNS (k WORD)
  ENTRY
    k := 0
    DO
      IF iseol = TRUE ORIF isdelim = TRUE THEN
        dst^ := CR
        EXIT
      FI
      k += 1
      IF k > max THEN EXIT FI
      dst^ := scan^
      dst := INC dst
      scan := INC scan
    OD
  END getword

  ! A command line error: the message of the code (1 invalid option, 2 and 5 invalid file name, 4 too long, 6
    command line error), the word at its start, abort. !
  error PROCEDURE (code WORD)
  ENTRY
    scan := start
    IF code
      CASE 1 THEN puts(2, #msg1[0], 29)
      CASE 6 THEN puts(2, #msg6[0], 21)
      CASE 2 5 THEN puts(2, #msg2[0], 19)
      CASE 4 THEN puts(2, #msg4[0], 20)
    ELSE
      puts(2, #msg0[0], 18)
    FI
    n := getword(#cbuf[0], NAMELEN)
#ifdef SHIPPED
    ! a longer word: getword stops at NAMELEN + 1, one byte behind cbuf !
    IF n > NAMELEN THEN n := NAMELEN FI
#endif
    puts(2, #cbuf[0], n)
    abort
  END error

  ! Moves scan over the separators. !
  skipblanks PROCEDURE
  ENTRY
    DO
      IF isdelim <> TRUE THEN EXIT FI
      scan := INC scan
    OD
  END skipblanks

  ! The length of the last part of a path whose end is p (m characters at most), the / not counted. !
  basename PROCEDURE (p ^BYTE, m WORD) RETURNS (k WORD)
  ENTRY
    k := 0
    DO
      IF k > m ORIF p^ = '/' THEN EXIT FI
      k += 1
      p := DEC p
    OD
    k -= 1
  END basename

  ! Reads the command line: -u -z -f -j -v (the version line) -p -^ -@ -i -l -r -d name (the title of the listing)
    -o name (the object file) and the source name, to which .s is added unless it has it (.S, .I, .L, .R in upper
    case when the name starts with one); error 1 for a second source. !
  options PROCEDURE
  ENTRY
    DO
      skipblanks
      start := scan
      IF scan^
        CASE '-' THEN
          scan := INC scan
          IF scan^ AND %5F
            CASE 'U' THEN uoption := TRUE
            CASE 'Z' THEN ovfflag := TRUE
            CASE 'F' THEN fflag := TRUE
            CASE 'J' THEN jflag := TRUE
            CASE 'V' THEN
              verbose := TRUE
              puts(2, #plineb[0], 48)
            CASE 'P' THEN print := TRUE
            CASE '^' THEN trace := TRUE
            CASE '@' THEN pcprnt := TRUE
            CASE 'I' THEN outflags := outflags OR 1
            CASE 'L' THEN
              outflags := outflags OR 2
              mlist := TRUE
            CASE 'R' THEN outflags := outflags OR 8
            CASE 'D' THEN
              scan := INC scan
              skipblanks
              n := getword(#plineb[18], 19)
              IF n > 19 THEN EXIT FI
            CASE 'O' THEN
              outflags := outflags OR 4
              scan := INC scan
              skipblanks
              n := getword(#objfnb[0], NAMELEN)
              IF n > NAMELEN ORIF n = 0 THEN EXIT FI
              IF basename(#objfnb[n], n) > 14 THEN EXIT FI
          ELSE
            EXIT
          FI
        CASE CR THEN
          RETURN
      ELSE
        IF srcname[0] <> CR THEN error(1) FI
        slen := getword(#srcname[0], NAMELEN)
        ext := basename(#srcname[slen], slen)
        dirlen := slen - ext
        IF srcname[dirlen] >= 'A' ANDIF srcname[dirlen] <= 'Z' THEN
          sext := #sU[0]
          iext := #iU[0]
          lext := #lU[0]
          rext := #rU[0]
        FI
        IF (srcname[slen - 1] = 'S' ORIF srcname[slen - 1] = 's') ANDIF srcname[slen - 2] = '.' THEN
          slen -= 2
        ELSE
          copy(sext, #srcname[slen], 2)
          ext += 2
        FI
        IF NAMELEN - 2 < slen ORIF ext > 14 THEN error(4) FI
      FI
      IF scan^ <> CR THEN scan := INC scan FI
    OD
    error(1)
  END options

GLOBAL

  ! The command line: the names of the object (a.out, t.out with -z), listing (.l), intermediate (.i) and
    relocation (.r) files from the source name; the source opened as unit 4, the intermediate file as unit 7.
    Error 5 without a source. !
  cmdline PROCEDURE
  ENTRY
    options
    IF srcname[0] <> CR THEN
      IF outflags AND 4 = 0 THEN
        IF ovfflag = 0 THEN copy(#aout[0], #objfnb[0], 5) ELSE copy(#tout[0], #objfnb[0], 5) FI
      FI
      IF outflags AND 2 <> 0 THEN
        copy(#srcname[dirlen], #lstfnb[0], ext - 2)
        copy(lext, #lstfnb[ext - 2], 2)
      FI
      IF outflags AND 1 <> 0 THEN
        copy(#srcname[dirlen], #ifname[0], ext - 2)
        copy(iext, #ifname[ext - 2], 2)
      FI
      IF outflags AND 8 <> 0 THEN
        copy(#srcname[dirlen], #relfnb[0], ext - 2)
        copy(rext, #relfnb[ext - 2], 2)
      FI
      fopen(4, #srcname[0], 0)
      fopen(7, #ifname[0], 1)
    ELSE
      error(5)
    FI
  END cmdline
END cmdline
