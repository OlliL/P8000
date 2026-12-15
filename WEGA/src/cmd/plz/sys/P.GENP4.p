! P.GENP4.p: /usr/bin/plzsys 0x313c..0x37e0 (PLZ/SYS), its data 0x043c..0x0494: changes of finished code: a label
  right behind the jump to it, additions to a variable, the store of 0 !

genp4 MODULE

CONSTANT
  ADDTO := %22
  SUBFROM := %23
  QINC := %69
  QLDAWE := %6F
  QLDAWL := %71
  QLDC := %7F
  QADDMW := %94
  QSUBMW := %96

TYPE
  PB ^BYTE
  PW ^WORD
  POBJ ^OBJ
  OBJ RECORD [kind BYTE val WORD typ POBJ id PB link POBJ]

EXTERNAL
  putzn PROCEDURE (WORD)
  store_opc PROCEDURE (BYTE WORD)
  store_ext PROCEDURE (BYTE BYTE BYTE WORD)
  backup PROCEDURE
  store PROCEDURE (BYTE)
  storestruct PROCEDURE (WORD)
  chainnext PROCEDURE (WORD) RETURNS (WORD WORD)
  codeoff PROCEDURE (PB) RETURNS (WORD)
  jumpback PROCEDURE (BYTE BYTE WORD WORD)
  joinchain PROCEDURE (WORD WORD) RETURNS (WORD)
  jumpfwd PROCEDURE (BYTE BYTE PW WORD)
  negjump PROCEDURE (WORD)
  label PROCEDURE (WORD)
  putconst PROCEDURE (WORD WORD POBJ)
  addr PROCEDURE (BYTE WORD)
  errorp PROCEDURE (BYTE)
  typesize PROCEDURE (POBJ) RETURNS (BYTE)
  subptr PROCEDURE (PB PB) RETURNS (WORD)
  trace PROCEDURE (BYTE)
  opc1 BYTE
  opc2 BYTE
  opc3 BYTE
  rand1 WORD
  rand2 WORD
  rand3 WORD
  ptr1 PB
  ptr2 PB
  pc WORD
  prev_jp BYTE
  pjqp PW
  codebuf ARRAY [1000 BYTE]
  tbyte POBJ
  tword POBJ
  tlong POBJ

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.GENP4.p%T1.1 11/05/81 10:25:19 - 87wega3.2c.%00'

GLOBAL

  ! The place of the jumps of a chain is here; a jump that leads only to the next code is taken out, a conditional
    jump over a jump is turned around. !
  setlabel PROCEDURE (chain WORD)
  LOCAL
    size BYTE
    off WORD
    op BYTE
    adr WORD
    pos WORD
    atpjqp BYTE
    n WORD
    u1 WORD
  ENTRY
    trace(%DD)
    IF pjqp^ = chain THEN
      atpjqp := 1
    ELSE
      atpjqp := 0
    FI
    IF opc1 = %37 ANDIF rand1 <> 0 ANDIF prev_jp = 0 THEN
      chain := joinchain(chain, rand1)
      backup
    FI
    off := codeoff(ptr1)
    IF off = chain ANDIF codebuf[off] AND %F8 = %F8 THEN
      chain, pos := chainnext(off)
      prev_jp := 0
      opc1 := %B5
      backup
      pjqp := NIL
    ELSE
      off := codeoff(ptr2)
      IF ptr2^ = %3E THEN
        IF codebuf[off] < %A8 THEN
          size := 0
          n := WORD codebuf[off + 2]
          IF n > %80 THEN n := (n - %80) * %0100 + WORD codebuf[off + 3] FI
        ELSE
          size := 4
        FI
      ELSE
        size := 2
      FI
      IF prev_jp = 1 ANDIF off = chain THEN
        chain, pos := chainnext(chain)
        op := codebuf[off] AND %F8
        prev_jp := 0
        opc1 := %B5
        IF rand1 = 0 THEN
          off := codeoff(ptr1)
          IF pjqp^ = off THEN
            pjqp^, pos := chainnext(off)
            backup
            backup
            jumpfwd(op, size, pjqp, n)
          ELSE
            errorp(248)
          FI
        ELSE
          adr := rand1 + pc
          backup
          backup
          jumpback(op, size, adr, n)
        FI
        IF op = %F8 THEN
          IF pjqp <> NIL THEN
            pjqp^, pos := chainnext(subptr(ptr1, #codebuf[0]))
          FI
          backup
        ELSE
          negjump(codeoff(ptr1))
        FI
      FI
    FI
    IF atpjqp = 1 THEN pjqp := NIL FI
    IF chain <> 0 THEN label(chain) FI
  END setlabel

INTERNAL

  ! The code of +1, -1 or 0 to a variable. !
  incvar PROCEDURE (dir BYTE, kind BYTE, size BYTE, adr WORD)
  ENTRY
    IF dir
    CASE 0 THEN
      RETURN
    CASE %FF THEN
      store_opc(kind + %5C + kind + size, adr)
    CASE 1 THEN
      store_opc(kind + %62 + kind + size, adr)
    FI
    putzn(adr)
  END incvar

  ! v += 1, v -= 1 as one code. !
  isincdec PROCEDURE (dir BYTE, size BYTE) RETURNS (r BYTE)
  LOCAL
    kind BYTE
    adr WORD
  ENTRY
    IF size = 4 THEN
      r := 0
    ELSE
      IF opc2 = QLDC ANDIF (INTEGER (WORD (-1)) <= INTEGER rand2 ANDIF INTEGER rand2 <= 1 ORIF size = 1 ANDIF
          ABS (SHORT_INTEGER rand2) <= 1) ANDIF opc1 >= QLDAWE ANDIF opc1 <= QLDAWL ANDIF rand1 <= %7FFF THEN
        r := 1
        adr := rand1
        kind := opc1 - %6F
        IF rand2 = 0 THEN
          dir := 0
        ELSE
          IF SHORT_INTEGER rand2 < 0 THEN dir := -dir FI
        FI
        backup
        backup
        incvar(dir, kind, size, adr)
      ELSE
        r := 0
      FI
    FI
  END isincdec

  ! v := 0 as one code. !
  isclear PROCEDURE (size BYTE) RETURNS (r BYTE)
  LOCAL
    adr WORD
    kind BYTE
  ENTRY
    IF size = 4 THEN
      r := 0
    ELSE
      IF rand2 = 0 ANDIF opc2 = QLDC ANDIF opc1 >= QLDAWE ANDIF opc1 <= QLDAWL ANDIF rand1 <= %7FFF THEN
        r := 1
        adr := rand1
        kind := opc1 - %6F
        backup
        backup
        store_opc(kind + %56 + kind + size, adr)
        putzn(adr)
      ELSE
        r := 0
      FI
    FI
  END isclear

  ! v := v + constant as an addition to the variable. !
  isinplace PROCEDURE (size BYTE) RETURNS (r BYTE)
  LOCAL
    adr WORD
    n INTEGER
    t POBJ
    kind BYTE
  ENTRY
    IF rand1 = rand3 ANDIF opc2 = QINC ANDIF opc1 >= QLDAWE ANDIF opc1 <= QLDAWL ANDIF size <> 4 ANDIF
        (opc1 - %6F = (opc3 - %78) / 2 ORIF opc1 - %6F = opc3 - %47) THEN
      r := 1
      n := INTEGER rand2
      adr := rand1
      kind := opc1 - %6F
      backup
      backup
      backup
      IF size = 4 THEN
        t := tlong
      ELSE
        IF size = 2 THEN
          t := tword
        ELSE
          t := tbyte
        FI
      FI
      IF n < 0 THEN
        putconst(%FFFF, WORD n, t)
      ELSE
        putconst(0, WORD n, t)
      FI
      addr(kind, adr)
      IF isincdec(1, size) = 0 THEN
        IF size <> 4 THEN
          store_opc(size + %94, 0)
        ELSE
          store_ext(%3E, QADDMW, QADDMW, 0)
        FI
      FI
    ELSE
      r := 0
    FI
  END isinplace

GLOBAL

  ! The code of := += -= for a variable of the type t, whose address the last code gives. !
  assign PROCEDURE (op BYTE, t POBJ)
  LOCAL
    size BYTE
  ENTRY
    IF typesize(t)
    CASE 0 THEN
      storestruct(t^.val)
      RETURN
    CASE 1 THEN
      size := 1
    CASE 2 THEN
      size := 0
    CASE 4 THEN
      size := 4
    ELSE
      errorp(153)
    FI
    IF op
    CASE ADDTO THEN
      IF isincdec(1, size) = 0 THEN
        IF size <> 4 THEN
          store_opc(size + %94, 0)
        ELSE
          store_ext(%3E, QADDMW, QADDMW, 0)
        FI
      FI
    CASE SUBFROM THEN
      IF isincdec(%FF, size) = 0 THEN
        IF size <> 4 THEN
          store_opc(size + %96, 0)
        ELSE
          store_ext(%3E, QSUBMW, QSUBMW, 0)
        FI
      FI
    ELSE
      IF isinplace(size) = 0 ANDIF isclear(size) = 0 THEN store(typesize(t)) FI
    FI
  END assign

END genp4
