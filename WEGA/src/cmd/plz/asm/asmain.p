! asmain.p: /bin/as 0x250a..0x2bf2 (PLZ/SYS) and the global data of as 0x46e8..0x59f4 (shared with pass 2: the
  loader of the overlay reads the data of pass 2 from 0x59f4 on): the symbol hashtab (2039 words), the makemode of the
  options, the sections, the memory symchunk; copy, the output of numbers, put and get (units 6..9 by bytes, the others
  by PLZ records), closing, abort and the I/O messages, the symbol addresses, the size of a type. Names are
  ours (3.1b), the data: DATA.md; xADDR: used only by pass 2, named with it (3.2). !

asmain MODULE

CONSTANT
  CR := %0D
  TRUE := %FF
  FALSE := 0
  ALIGN := 1

TYPE
  TYP RECORD [kind BYTE vhi WORD vlo WORD]
  PTYP ^TYP
  WARR ARRAY [1 WORD]
  BLK RECORD [lim WORD tab ^WARR x WORD]
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]

EXTERNAL
  BPUTSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  PUTSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  BGETSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  GETSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  CLOSE PROCEDURE (BYTE) RETURNS (BYTE)
  Exit PROCEDURE (BYTE)
  getmem PROCEDURE
  flushobj PROCEDURE
  memlen WORD
  membase WORD
  newlen WORD
  newbase WORD
  wtab WARR

GLOBAL
  x46e8 WORD
  jflag BYTE
  ERRCNT WORD
  x46ee WORD
  fflag BYTE
  hashtab ARRAY [2039 WORD]
  ifilebuf ARRAY [256 BYTE]
  ifilecount WORD
  ifileflg BYTE
  ioerrn BYTE
  iolun BYTE
  mlist BYTE
  longtable ARRAY [4 BYTE] := [3 4 6 4]
  nextpos WORD := 1
  nextsect BYTE := 2
  obj BYTE := TRUE
  ovfflag WORD := 0
  inovl BYTE
  pcprnt BYTE
  print BYTE
  RCODE BYTE
  RET_BYTE WORD
  sectab ARRAY [15 SECT] := [[0 0 0 0 0 0 0 0 %FF] ...]
  x58c8 BYTE
  segmode BYTE
  shorttable ARRAY [4 BYTE] := [2 2 2 2]
  stb0index WORD := %FFFF
  symchunk ARRAY [6 BLK] := [[%FFFF NIL 0] ...]
  symptr WORD
  trace BYTE
  x58f7 BYTE
  x58f8 WORD
  verbose BYTE
  uoption BYTE

INTERNAL
  abortmsg ARRAY [* BYTE] := '%RAssembler abort%R'
  x590d BYTE := %10
  errbuf ARRAY [* BYTE] := '      error on '
  m_std ARRAY [* BYTE] := 'standard output'
  m_src ARRAY [* BYTE] := 'source'
  m_lst ARRAY [* BYTE] := 'listing'
  m_obj ARRAY [* BYTE] := 'object'
  m_int ARRAY [* BYTE] := 'intermediate'
  m_rel ARRAY [* BYTE] := 'relocation'
  m_tmp ARRAY [* BYTE] := 'temporary object'
  m_file ARRAY [* BYTE] := ' file%R'
  m_read ARRAY [* BYTE] := '%RRead '
  m_write ARRAY [* BYTE] := '%RWrite'
  m_seek ARRAY [* BYTE] := '%RSeek '
  m_open ARRAY [* BYTE] := '%ROpen '
  bp ^BLK
  base WORD

GLOBAL

  ! Empty (called before each token and each permanent symbol; guess: a hook left from debugging). !
  dummy1 PROCEDURE
  ENTRY
  END dummy1

  ! Empty. !
  dummy2 PROCEDURE
  ENTRY
  END dummy2

  ! Exits with code (TRUE when it does not fit a byte). !
  quit PROCEDURE (code WORD)
  ENTRY
    IF code < 256 THEN Exit(BYTE code) ELSE Exit(TRUE) FI
  END quit

  ! Returns 0. !
  zero PROCEDURE RETURNS (r WORD)
  ENTRY
    r := 0
  END zero

  ! Copies n bytes from src to dst. !
  copy PROCEDURE (src ^BYTE, dst ^BYTE, n WORD)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      dst^ := src^
      dst := INC dst
      src := INC src
      n -= 1
    OD
  END copy

  ! Writes v as up to 4 decimal digits right-aligned into p[0..3], blanks in front. !
  putdec3 PROCEDURE (v WORD, p ^BYTE)
  LOCAL
    i BYTE
  ENTRY
    i := 3
    p := INC INC INC p
    DO
      p^ := BYTE (v MOD 10) + '0'
      v := v / 10
      IF i = 0 ORIF v = 0 THEN EXIT FI
      i -= 1
      p := DEC p
    OD
    DO
      IF i = 0 THEN EXIT FI
      p := DEC p
      p^ := ' '
      i -= 1
    OD
  END putdec3

  ! Writes the low byte of v as two hex digits into p. !
  puthex2 PROCEDURE (v WORD, p ^BYTE)
  ENTRY
    p^ := BYTE ((v / 16) AND %F + '0')
    IF p^ > '9' THEN p^ += 'A' - '0' - 10 FI
    p := INC p
    p^ := BYTE (v AND %F + '0')
    IF p^ > '9' THEN p^ += 'A' - '0' - 10 FI
  END puthex2

  ! v shifted left by n (right for n < 0, unsigned). !
  shift PROCEDURE (v WORD, n INTEGER) RETURNS (r WORD)
  ENTRY
    r := v
    IF n < 0 THEN
      DO
        r := r / 2
        n += 1
        IF n = 0 THEN RETURN FI
      OD
    ELSE
      DO
        IF n = 0 THEN EXIT FI
        r += r
        n -= 1
      OD
    FI
  END shift

  ! v shifted right by n. !
  shiftr PROCEDURE (v WORD, n INTEGER) RETURNS (r WORD)
  ENTRY
    r := shift(v, 0 - n)
  END shiftr

  ! Writes n bytes to the unit lu: the binary units 6..9 by BPUTSEQ, the others by PUTSEQ. !
  put PROCEDURE (lu BYTE, p ^BYTE, n WORD) RETURNS (c WORD, r BYTE)
  ENTRY
    IF lu
      CASE 6 7 8 9 THEN c, r := BPUTSEQ(lu, p, n)
    ELSE
      c, r := PUTSEQ(lu, p, n)
    FI
  END put

  ! Reads n bytes from the unit lu (BGETSEQ for 6..9, GETSEQ for the others). !
  get PROCEDURE (lu BYTE, p ^BYTE, n WORD) RETURNS (c WORD, r BYTE)
  ENTRY
    IF lu
      CASE 6 7 8 9 THEN c, r := BGETSEQ(lu, p, n)
    ELSE
      c, r := GETSEQ(lu, p, n)
    FI
  END get


  ! The end of the overlay (flushobj) and every file closed (units 4..9). !
  closeall PROCEDURE
  ENTRY
    flushobj
    RCODE := CLOSE(4)
    RCODE := CLOSE(6)
    RCODE := CLOSE(5)
    RCODE := CLOSE(7)
    RCODE := CLOSE(8)
    RCODE := CLOSE(9)
  END closeall

  ! "Assembler abort", every file closed, exit 1. !
  abort PROCEDURE
  ENTRY
    closeall
    RET_BYTE, RCODE := put(2, #abortmsg[0], 17)
    quit(1)
  END abort

  ! An I/O error: "Open/Read/Write/Seek error on" and the file of the unit iolun (2, 3 standard output, 4 source,
    5 listing, 6 object, 7 intermediate, 8 relocation, 9 temporary object), then abort. !
  fatal PROCEDURE (code BYTE)
  LOCAL
    msg ^BYTE
    len WORD
    op ^BYTE
  ENTRY
    IF code
      CASE 1 THEN op := #m_open[0]
      CASE 2 THEN op := #m_read[0]
      CASE 3 THEN op := #m_write[0]
      CASE 4 THEN op := #m_seek[0]
    FI
    copy(op, #errbuf[0], 6)
    RET_BYTE, RCODE := put(2, #errbuf[0], 15)
    IF iolun
      CASE 2 3 THEN
        msg := #m_std[0]
        len := 15
      CASE 4 THEN
        msg := #m_src[0]
        len := 6
      CASE 5 THEN
        msg := #m_lst[0]
        len := 7
      CASE 6 THEN
        msg := #m_obj[0]
        len := 6
      CASE 7 THEN
        msg := #m_int[0]
        len := 12
      CASE 8 THEN
        msg := #m_rel[0]
        len := 10
      CASE 9 THEN
        msg := #m_tmp[0]
        len := 16
    FI
    RET_BYTE, RCODE := put(2, msg, len)
    RET_BYTE, RCODE := put(2, #m_file[0], 6)
    abort
  END fatal

  ! The address of the symbol index n: in the data (wtab) below stb0index, else in the block of symchunk that holds it;
    NIL for 0. !
  symaddr PROCEDURE (n WORD) RETURNS (r PTYP)
  ENTRY
    IF n = 0 THEN
      r := NIL
    ELSE
      IF n < stb0index THEN
        r := PTYP #wtab[n]
      ELSE
        base := stb0index
        bp := #symchunk[0]
        DO
          IF bp^.lim > n THEN
            r := PTYP #bp^.tab^[n - base]
            EXIT
          FI
          base := bp^.lim
          bp := INC bp
        OD
      FI
    FI
  END symaddr

  ! A block of memory for the symbol space: the rest of the data space (memlen) first, then what getmem gives; 0
    when there is none. !
  achunk PROCEDURE RETURNS (b WORD, l WORD)
  ENTRY
    IF memlen <> 0 THEN
      b := membase
      l := memlen
      memlen := 0
    ELSE
      IF newlen = 0 THEN getmem FI
      IF newlen <> 0 THEN
        b := newbase
        l := newlen
        newlen := 0
      ELSE
        b := 0
        l := 0
      FI
    FI
  END achunk

  ! The size of the type t: BYTE 1, WORD 2, LONG 4, an array its element size times its length (only the element
    size when f), a record its size, a type name that of its type. !
  getsize PROCEDURE (t WORD, f BYTE) RETURNS (v WORD)
  LOCAL
    p PTYP
  ENTRY
    IF t
      CASE %73 THEN v := 1
      CASE %74 THEN v := 2
      CASE %75 THEN v := 4
    ELSE
      p := symaddr(t)
      IF p^.kind
        CASE %76 THEN
          t := p^.vlo
          v := getsize(p^.vhi, FALSE)
          IF f <> TRUE THEN
            p := symaddr(t)
            v := p^.vhi * v
          FI
        CASE %77 %7E THEN v := p^.vhi
        CASE %78 THEN v := getsize(p^.vlo, f)
      FI
    FI
  END getsize

  ! n made even (ALIGN). !
  fixsecsize PROCEDURE (n WORD) RETURNS (r WORD)
  ENTRY
    IF ALIGN <> 0 THEN r := (n + 1) AND %FFFE ELSE r := n FI
  END fixsecsize

END asmain
