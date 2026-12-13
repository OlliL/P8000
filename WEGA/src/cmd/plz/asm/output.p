! output.p: /bin/as 0x6468..0x6aee (PLZ/SYS), the seventh module of the overlay of pass 1, with its data 0x5f28..0x5f92:
  the intermediate file of pass 1 (logical unit 7: outb and the words, records and code addresses built on it),
  the errors (error, warn: a record %1B and, with -t, the text on the terminal), the buffers of an instruction (putb,
  putc2) and the two stacks of the expressions (stk, stk2). Names are guesses; the shared data: DATA.md. !

output MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PB ^BYTE
  LW ARRAY [2 WORD]
  PLW ^LW
  PW ^WORD
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  ENT RECORD [a WORD b WORD c BYTE]

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  put PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  fatal PROCEDURE (BYTE)
  zero PROCEDURE RETURNS (WORD)
  putch PROCEDURE (BYTE BYTE)
  putstr PROCEDURE (BYTE ^BYTE WORD)
  putdec PROCEDURE (BYTE INTEGER)
  puthex PROCEDURE (BYTE WORD)
  jumpopt PROCEDURE (BYTE)
  unary PROCEDURE RETURNS (BYTE)
  lbuf ARRAY [256 BYTE]
  lbufn WORD
  lbufout BYTE
  iorc BYTE
  curlu BYTE
  tflag BYTE
  nlpend WORD
  exprend WORD
  exprbeg WORD
  lastop BYTE
  curpc WORD
  pcsent BYTE
  absmode BYTE
  lastpc WORD
  bufchk WORD
  exprrec BYTE
  ibuf ARRAY [128 BYTE]
  ibuflim PB
  oplim PB
  ibufp PB
  opp PB
  jlabels BYTE

INTERNAL
  errtxt ARRAY [* BYTE] := 'ERROR '

GLOBAL
  sp BYTE := %FF
  stk ARRAY [10 ENT]
  exprst BYTE := 1
  x5f6e WORD
  stk2 ARRAY [10 WORD]
  sp2 BYTE := %FF
  x5f86 WORD
  x5f88 WORD
  x5f8a LW
  x5f8e PW := #x5f86
  x5f90 PLW := #x5f8a

GLOBAL

  ! Writes a byte to the intermediate file (unit 7) through lbuf: a full block of 256 bytes is written (fatal
    error 3 when that fails) and lbufout set. !
  outb PROCEDURE (c BYTE)
  LOCAL
    n WORD
  ENTRY
    curlu := 7
    lbuf[lbufn] := c
    lbufn := lbufn + 1
    IF lbufn = 256 THEN
      n, iorc := put(7, #lbuf[0], 256)
      IF iorc <> %80 THEN fatal(3) FI
      lbufn := 0
      lbufout := TRUE
    FI
  END outb

  ! Writes two bytes to the intermediate file. !
  out2 PROCEDURE (a BYTE, b BYTE)
  ENTRY
    outb(a)
    outb(b)
  END out2

  ! Writes a word to the intermediate file, high byte first. !
  outw PROCEDURE (w WORD)
  ENTRY
    outb(BYTE (w / 256))
    outb(BYTE w)
  END outw

  ! Writes a record code and a word. !
  outcw PROCEDURE (c BYTE, w WORD)
  ENTRY
    outb(c)
    outw(w)
  END outcw

  ! Writes a long (two words, high word first). !
  outl PROCEDURE (p PLW)
  ENTRY
    outw(p^[0])
    outw(p^[1])
  END outl

  ! Writes a record code and a long. !
  outcl PROCEDURE (c BYTE, p PLW)
  ENTRY
    outb(c)
    outl(p)
  END outcl

  ! Moves the location counter curpc on by n bytes. When curpc changed since the last code (lastpc) or no record
    was written yet (pcsent), first the record of the address: %10 (relocatable) or %11 (absolute), %28 or %29
    when the section has jump labels (jlabels). !
  advpc PROCEDURE (n WORD)
  ENTRY
    IF lastpc <> curpc THEN pcsent := 0 FI
    IF pcsent = 0 THEN
      IF absmode <> 1 THEN
        IF jlabels = 0 THEN outcw(%10, curpc) ELSE outcw(%28, curpc) FI
      ELSE
        IF jlabels = 0 THEN outcw(%11, curpc) ELSE outcw(%29, curpc) FI
      FI
    FI
    curpc := curpc + n
    lastpc := curpc
    pcsent := TRUE
  END advpc

  ! Writes the current address: record %1C, %2A when the section has jump labels. !
  outpc PROCEDURE
  ENTRY
    IF jlabels = 0 THEN outcw(%1C, curpc) ELSE outcw(%2A, curpc) FI
  END outpc

  ! Writes the instruction buffer ibuf (up to ibufp) to the intermediate file. !
  flushb PROCEDURE
  LOCAL
    p PB
  ENTRY
    p := #ibuf[0]
    DO
      IF p >= ibufp THEN EXIT FI
      outb(p^)
      p := INC p
    OD
  END flushb

  ! flushb and empties ibuf. !
  flush PROCEDURE
  ENTRY
    flushb
    ibufp := #ibuf[0]
  END flush

  ! Writes the pending new lines (nlpend) as record %15 and a word. !
  lines PROCEDURE
  ENTRY
    IF nlpend > 0 THEN
      outb(%15)
      outw(nlpend)
      nlpend := 0
    FI
  END lines

  ! Writes an error record (%1B, the code) to the intermediate file; with -t also "ERROR code/line" on unit 2. !
  errout PROCEDURE (code BYTE, line WORD)
  ENTRY
    outb(%1B)
    outb(code)
    IF tflag <> 0 THEN
      putstr(2, #errtxt[0], 6)
      putdec(2, INTEGER code)
      putch(2, %2F)
      puthex(2, line)
      putch(2, %0D)
    FI
  END errout

  ! An error with the code (line 0: pass 2 knows the line from the %15 records). !
  error PROCEDURE (code BYTE)
  LOCAL
    n WORD
  ENTRY
    n := zero
    errout(code, n)
  END error

  ! A warning: the pending lines first (lines), then the record as error does. !
  warn PROCEDURE (code BYTE)
  LOCAL
    n WORD
  ENTRY
    lines
    n := zero
    errout(code, n)
  END warn

  ! Appends a byte to the instruction buffer ibuf; error %EC when it is full (once: bufchk). !
  putb PROCEDURE (c BYTE)
  ENTRY
    IF ibufp > ibuflim THEN
      IF bufchk = %FF THEN error(%EC) FI
    ELSE
      ibufp^ := c
      ibufp := INC ibufp
    FI
  END putb

  ! Appends a word to ibuf, high byte first. !
  putw PROCEDURE (w WORD)
  ENTRY
    putb(BYTE (w / 256))
    putb(BYTE w)
  END putw

  ! Drops the last opcode byte (opp) and the expression from ibuf (back to exprbeg). !
  unput PROCEDURE
  ENTRY
    opp := DEC opp
    ibufp := PB (exprbeg)
  END unput

  ! Deletes the byte at exprbeg from ibuf (the %17 of an expression that needs no record). !
  delb PROCEDURE
  LOCAL
    p PB
    q PB
  ENTRY
    p := PB (exprbeg)
    DO
      q := INC p
      IF q = ibufp THEN EXIT FI
      p^ := q^
      p := q
    OD
    ibufp := DEC ibufp
  END delb

  ! Appends a byte to the opcode buffer buf2 and keeps it in lastop; error %EC when it is full. !
  putc2 PROCEDURE (c BYTE)
  ENTRY
    lastop := c
    IF opp > oplim THEN
      IF bufchk = %FF THEN error(%EC) FI
    ELSE
      opp^ := c
      opp := INC opp
    FI
  END putc2

  ! An expression from the start of ibuf: %17, unary, then %18 when it needs a record (exprrec), else the %17
    deleted; exprend is the end. Returns the result of unary. !
  expr0 PROCEDURE RETURNS (r BYTE)
  ENTRY
    ibufp := #ibuf[0]
    exprbeg := WORD ibufp
    putb(%17)
    exprrec := 0
    r := unary
    IF exprrec = %FF THEN
      putb(%18)
      exprrec := 0
    ELSE
      delb
    FI
    exprend := WORD ibufp
  END expr0

  ! Pushes a long value on the operand stack stk (error %EC and exprst 3 when it is full). !
  push PROCEDURE (p PLW)
  ENTRY
    IF 10 - 1 <= sp ANDIF sp <> %FF THEN
      error(%EC)
      exprst := 3
    ELSE
      sp += 1
      stk[sp].a := p^[0]
      stk[sp].b := p^[1]
    FI
  END push

  ! Drops the top of stk. !
  pop PROCEDURE
  ENTRY
    sp -= 1
  END pop

  ! Sets the type of the top of stk. !
  settype PROCEDURE (t BYTE)
  ENTRY
    stk[sp].c := t
  END settype

  ! Pushes a symbol index on the stack stk2 (error %EC and exprst 3 when it is full). !
  push2 PROCEDURE (w WORD)
  ENTRY
    IF 10 - 1 <= sp2 ANDIF sp2 <> %FF THEN
      error(%EC)
      exprst := 3
    ELSE
      sp2 += 1
      stk2[sp2] := w
    FI
  END push2

  ! Drops the top of stk2. !
  pop2 PROCEDURE
  ENTRY
    sp2 -= 1
  END pop2

  ! Whether the two symbols on top of stk2 are defined in the same section (their difference is a constant); when
    they lie in different jump groups (grp) the jumps of that section are resolved first (jumpopt). !
  samesect PROCEDURE RETURNS (r BYTE)
  LOCAL
    s1 BYTE
    s2 BYTE
    g1 BYTE
    g2 BYTE
    p PSYM
  ENTRY
    r := TRUE
    p := symaddr(stk2[sp2])
    IF p^.attr AND 4 = 0 THEN
      r := 0
      RETURN
    FI
    s1 := BYTE p^.vhi
    g1 := p^.grp
    p := symaddr(stk2[sp2 - 1])
    IF p^.attr AND 4 = 0 THEN
      r := 0
      RETURN
    FI
    s2 := BYTE p^.vhi
    g2 := p^.grp
    IF s1 <> s2 THEN
      r := 0
      RETURN
    FI
    IF g1 <> g2 THEN jumpopt(s1) FI
  END samesect
END output
