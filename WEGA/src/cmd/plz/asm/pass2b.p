! pass2b.p: /lib/as2 and /lib/asz2 0x341e..0x373c (PLZ/SYS), the first module of the overlay of pass 2, with the
  global data of pass 2 0x59f4..0x5f76: pass2 (the order of pass 2, the summary of the errors), ovend2 (the rest of
  the object buffer), the main loop over the records of the intermediate file, the error lines of the listing. !

pass2b MODULE

CONSTANT
  CR := %0D
  TRUE := %FF
  FALSE := 0
  UNIX := 1

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]
  REC RECORD [kind b1 BYTE f2 f4 WORD b6 b7 BYTE f8 fa WORD bc bd BYTE]
  PREC ^REC

EXTERNAL
  PUTSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  put PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  putdec3 PROCEDURE (WORD ^BYTE)
  quit PROCEDURE (WORD)
  closeall PROCEDURE
  zero PROCEDURE RETURNS (WORD)
  putch PROCEDURE (BYTE BYTE)
  putdec PROCEDURE (BYTE INTEGER)
  puthex PROCEDURE (BYTE WORD)
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  p7682 PROCEDURE
  p80f6 PROCEDURE
  p7932 PROCEDURE
  p684a PROCEDURE (BYTE WORD)
  p7b24 PROCEDURE
  p5c16 PROCEDURE (WORD)
  p7886 PROCEDURE (WORD)
  p7b7a PROCEDURE
  p7fc2 PROCEDURE RETURNS (BYTE)
  p800e PROCEDURE RETURNS (WORD)
  p3a78 PROCEDURE (PREC)
  p3b14 PROCEDURE (BYTE PREC) RETURNS (BYTE)
  p8044 PROCEDURE
  p7c8a PROCEDURE (BYTE BYTE)
  p6128 PROCEDURE (BYTE BYTE BYTE)
  p7ce0 PROCEDURE (BYTE WORD)
  p6182 PROCEDURE (BYTE WORD BYTE)
  p7d30 PROCEDURE (BYTE WORD WORD)
  p631a PROCEDURE (BYTE BYTE WORD WORD)
  p797c PROCEDURE (WORD)
  p764e PROCEDURE
  p7da4 PROCEDURE
  p373c PROCEDURE (WORD) RETURNS (PREC)
  p6834 PROCEDURE (BYTE)
  p68ce PROCEDURE
  p439e PROCEDURE (BYTE)
  p518c PROCEDURE (BYTE)
  p5258 PROCEDURE (BYTE)
  p5398 PROCEDURE (BYTE)
  p64ac PROCEDURE (BYTE)
  p7718 PROCEDURE (BYTE)
  p7572 PROCEDURE
  p6f6c PROCEDURE
  p7fa6 PROCEDURE
  p77e6 PROCEDURE (WORD BYTE)
  p77bc PROCEDURE (WORD)
  header ARRAY [48 BYTE]
  x46ec WORD
  lbufn WORD
  lflag BYTE
  jlongsz ARRAY [4 BYTE]
  zflag WORD
  aflag BYTE
  pflag BYTE
  rc BYTE
  cnt WORD
  sects ARRAY [15 SECT]
  jshortsz ARRAY [4 BYTE]
  vflag BYTE
  p3074 PROCEDURE
  p2e10 PROCEDURE (BYTE)
  x5a9a WORD
  x5ade WORD
  x5ae8 BYTE
  x5ada BYTE
  x5ad9 BYTE
  x5af2 BYTE
  x5af8 BYTE
  x5af9 BYTE
  x5ec2 BYTE
  x5ec4 BYTE
  x5ec5 ARRAY [42 BYTE]
  x5ef2 BYTE
  x5ef4 WORD
  x5ef7 ARRAY [24 BYTE]
  x5a96 BYTE

GLOBAL
  init2 PROCEDURE
  ENTRY
    lbufn := 0
    x5a9a := 0
    IF lflag <> 0 ORIF pflag <> 0 THEN x5af9 := TRUE ELSE x5af9 := 0 FI
    p7886(2)
    x5ec4 := 0
    DO
      p7718(header[x5ec4])
      IF header[x5ec4] = CR THEN EXIT FI
      x5ec4 += 1
    OD
    x5ec4 := 0
    DO
      p7718(x5ec5[x5ec4])
      x5ec4 += 1
      IF x5ec4 = 42 THEN EXIT FI
    OD
    x5ae8 := 0
    p7572
    p6f6c
    x5ade := 0
    x5ef4 := 0
    x5ef2 := 'R'
    x5ec2 := TRUE
    p3074
    p7fa6
  END init2

  errline PROCEDURE (code BYTE, line WORD)
  LOCAL
    i BYTE
    f BYTE
  ENTRY
    IF x5af2 = 0 THEN
      x5af2 := TRUE
      f := TRUE
    ELSE
      f := 0
    FI
    x46ec += 1
    IF x5af9 = 0 THEN p797c(%FFFF) FI
    IF pflag = 0 ORIF f = TRUE THEN
      i := 0
      DO
        IF i >= x5af8 THEN EXIT FI
        putch(2, header[i])
        IF f = TRUE THEN p7718(header[i]) FI
        i += 1
      OD
    FI
    i := 0
    DO
      p7718(x5ef7[i])
      IF pflag = 0 THEN putch(2, x5ef7[i]) FI
      i += 1
      IF i = 24 THEN EXIT FI
    OD
    p77e6(WORD code, TRUE)
    IF code = TRUE ORIF aflag <> 0 THEN
      p7718('/')
      p77bc(line)
    FI
    IF pflag = 0 THEN
      putdec(2, INTEGER code)
      IF code = TRUE ORIF aflag <> 0 THEN
        putch(2, '/')
        puthex(2, line)
      FI
      putch(2, CR)
    FI
    p7886(1)
    IF f = TRUE THEN x5af2 := 0 FI
    x5ada := 0
  END errline

  p362c PROCEDURE RETURNS (r WORD)
  LOCAL
    p PSYM
    c BYTE
  ENTRY
    r := p800e
    c := p7fc2
    p := symaddr(r)
    IF p^.attr AND %80 <> 0 THEN
      p := symaddr(p^.vhi)
      sects[x5a96].i += WORD (jlongsz[p^.grp] - jshortsz[p^.grp])
      IF p^.attr = %DA THEN
        IF c = 1 THEN r := %B8 ELSE r := %B5 FI
      ELSE
        r := %27
      FI
    ELSE
      p := symaddr(p^.vhi)
      IF p^.attr = %DA THEN
        IF c = 1 THEN r := %BB ELSE r := %BA FI
      ELSE
        r := %29
      FI
    FI
  END p362c

  p3722 PROCEDURE
  ENTRY
    x5ad9 := TRUE
    p2e10(%6E)
  END p3722
END pass2b
