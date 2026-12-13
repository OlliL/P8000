! output.p: /bin/as 0x6468..0x6aee (PLZ/SYS), the seventh module of the overlay of pass 1, with its data 0x5f28..0x5f92:
  the intermediate file of pass 1 (logical unit 7: outb and the words, records and code addresses built on it),
  the errors (error, warn: a record %1B and, with -t, the text on the terminal), the buffers of an instruction (putb,
  putc2) and the two stacks of the expressions (stk, stk2). Names are guesses; names of variables of other modules
  are placeholders (xADDR), so are the procedures (pADDR). !

output MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PB ^BYTE
  LW ARRAY [2 WORD]
  PLW ^LW
  PW ^WORD
  SYM RECORD [kind f1 BYTE f2 f4 WORD f6 len BYTE]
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
  p78a0 PROCEDURE RETURNS (BYTE)
  lbuf ARRAY [256 BYTE]
  x57e0 WORD
  x57e2 BYTE
  iorc BYTE
  curlu BYTE
  x58f6 BYTE
  x5a32 WORD
  x5a34 WORD
  x5a46 WORD
  x5a48 BYTE
  x5a4c WORD
  x5a51 BYTE
  x5a52 BYTE
  x5a60 WORD
  x5a64 WORD
  x5a6a BYTE
  buf1 ARRAY [128 BYTE]
  x5b92 PB
  x5b94 PB
  x5b96 PB
  x5b98 PB
  x5bb2 BYTE

INTERNAL
  errtxt ARRAY [* BYTE] := 'ERROR '

GLOBAL
  sp BYTE := %FF
  stk ARRAY [10 ENT]
  x5f6c BYTE := 1
  x5f6e WORD
  stk2 ARRAY [10 WORD]
  sp2 BYTE := %FF
  x5f86 WORD
  x5f88 WORD
  x5f8a LW
  x5f8e PW := #x5f86
  x5f90 PLW := #x5f8a

GLOBAL
  outb PROCEDURE (c BYTE)
  LOCAL
    n WORD
  ENTRY
    curlu := 7
    lbuf[x57e0] := c
    x57e0 := x57e0 + 1
    IF x57e0 = 256 THEN
      n, iorc := put(7, #lbuf[0], 256)
      IF iorc <> %80 THEN fatal(3) FI
      x57e0 := 0
      x57e2 := TRUE
    FI
  END outb

  out2 PROCEDURE (a BYTE, b BYTE)
  ENTRY
    outb(a)
    outb(b)
  END out2

  outw PROCEDURE (w WORD)
  ENTRY
    outb(BYTE (w / 256))
    outb(BYTE w)
  END outw

  outcw PROCEDURE (c BYTE, w WORD)
  ENTRY
    outb(c)
    outw(w)
  END outcw

  outl PROCEDURE (p PLW)
  ENTRY
    outw(p^[0])
    outw(p^[1])
  END outl

  outcl PROCEDURE (c BYTE, p PLW)
  ENTRY
    outb(c)
    outl(p)
  END outcl

  advpc PROCEDURE (n WORD)
  ENTRY
    IF x5a60 <> x5a4c THEN x5a51 := 0 FI
    IF x5a51 = 0 THEN
      IF x5a52 <> 1 THEN
        IF x5bb2 = 0 THEN outcw(%10, x5a4c) ELSE outcw(%28, x5a4c) FI
      ELSE
        IF x5bb2 = 0 THEN outcw(%11, x5a4c) ELSE outcw(%29, x5a4c) FI
      FI
    FI
    x5a4c := x5a4c + n
    x5a60 := x5a4c
    x5a51 := TRUE
  END advpc

  outpc PROCEDURE
  ENTRY
    IF x5bb2 = 0 THEN outcw(%1C, x5a4c) ELSE outcw(%2A, x5a4c) FI
  END outpc

  flushb PROCEDURE
  LOCAL
    p PB
  ENTRY
    p := #buf1[0]
    DO
      IF p >= x5b96 THEN EXIT FI
      outb(p^)
      p := INC p
    OD
  END flushb

  flush PROCEDURE
  ENTRY
    flushb
    x5b96 := #buf1[0]
  END flush

  lines PROCEDURE
  ENTRY
    IF x5a32 > 0 THEN
      outb(%15)
      outw(x5a32)
      x5a32 := 0
    FI
  END lines

  errout PROCEDURE (code BYTE, line WORD)
  ENTRY
    outb(%1B)
    outb(code)
    IF x58f6 <> 0 THEN
      putstr(2, #errtxt[0], 6)
      putdec(2, INTEGER code)
      putch(2, %2F)
      puthex(2, line)
      putch(2, %0D)
    FI
  END errout

  error PROCEDURE (code BYTE)
  LOCAL
    n WORD
  ENTRY
    n := zero
    errout(code, n)
  END error

  warn PROCEDURE (code BYTE)
  LOCAL
    n WORD
  ENTRY
    lines
    n := zero
    errout(code, n)
  END warn

  putb PROCEDURE (c BYTE)
  ENTRY
    IF x5b96 > x5b92 THEN
      IF x5a64 = %FF THEN error(%EC) FI
    ELSE
      x5b96^ := c
      x5b96 := INC x5b96
    FI
  END putb

  putw PROCEDURE (w WORD)
  ENTRY
    putb(BYTE (w / 256))
    putb(BYTE w)
  END putw

  unput PROCEDURE
  ENTRY
    x5b98 := DEC x5b98
    x5b96 := PB (x5a46)
  END unput

  delb PROCEDURE
  LOCAL
    p PB
    q PB
  ENTRY
    p := PB (x5a46)
    DO
      q := INC p
      IF q = x5b96 THEN EXIT FI
      p^ := q^
      p := q
    OD
    x5b96 := DEC x5b96
  END delb

  putc2 PROCEDURE (c BYTE)
  ENTRY
    x5a48 := c
    IF x5b98 > x5b94 THEN
      IF x5a64 = %FF THEN error(%EC) FI
    ELSE
      x5b98^ := c
      x5b98 := INC x5b98
    FI
  END putc2

  expr0 PROCEDURE RETURNS (r BYTE)
  ENTRY
    x5b96 := #buf1[0]
    x5a46 := WORD x5b96
    putb(%17)
    x5a6a := 0
    r := p78a0
    IF x5a6a = %FF THEN
      putb(%18)
      x5a6a := 0
    ELSE
      delb
    FI
    x5a34 := WORD x5b96
  END expr0

  push PROCEDURE (p PLW)
  ENTRY
    IF 10 - 1 <= sp ANDIF sp <> %FF THEN
      error(%EC)
      x5f6c := 3
    ELSE
      sp += 1
      stk[sp].a := p^[0]
      stk[sp].b := p^[1]
    FI
  END push

  pop PROCEDURE
  ENTRY
    sp -= 1
  END pop

  settype PROCEDURE (t BYTE)
  ENTRY
    stk[sp].c := t
  END settype

  push2 PROCEDURE (w WORD)
  ENTRY
    IF 10 - 1 <= sp2 ANDIF sp2 <> %FF THEN
      error(%EC)
      x5f6c := 3
    ELSE
      sp2 += 1
      stk2[sp2] := w
    FI
  END push2

  pop2 PROCEDURE
  ENTRY
    sp2 -= 1
  END pop2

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
    IF p^.f1 AND 4 = 0 THEN
      r := 0
      RETURN
    FI
    s1 := BYTE p^.f2
    g1 := p^.f6
    p := symaddr(stk2[sp2 - 1])
    IF p^.f1 AND 4 = 0 THEN
      r := 0
      RETURN
    FI
    s2 := BYTE p^.f2
    g2 := p^.f6
    IF s1 <> s2 THEN
      r := 0
      RETURN
    FI
    IF g1 <> g2 THEN jumpopt(s1) FI
  END samesect
END output
