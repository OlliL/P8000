! Apply.p: /usr/lib/plzcg2 0x29f2..0x2f46 (PLZ/SYS), its data 0x60f0..0x61ea: an instruction into the temporary file;
  what it does to the notes of the registers !

apply MODULE

CONSTANT
  IADD := 0
  TNONE := 0
  IAND := 1
  MIMM := 1
  SBYTE := 1
  TABS := 1
  IBIT := 2
  MREG := 2
  ICALL := 3
  MIR := 3
  ICLR := 4
  MDA := 4
  ICOM := 5
  MX := 5
  TLAB := 5
  ICP := 6
  MBA := 6
  ICPI := 7
  MBX := 7
  IDEC := 8
  MSTK := 8
  IDIV := 9
  MLAB := 9
  IEXTS := %0A
  IINC := %0B
  IJP := %0C
  MCC := %0C
  IJR := %0D
  ILD := %0E
  ILDA := %0F
  ILDRI := %10
  ILDI := %11
  ILDK := %12
  ILDM := %13
  IMULT := %14
  INEG := %15
  INOP := %16
  IOR := %17
  IPOP := %18
  IPUSH := %19
  IPUSHI := %1A
  IRET := %1B
  ISLA := %1C
  ISLL := %1D
  ISRA := %1E
  ISRL := %1F
  IST := %20
  ISTI := %21
  ISTM := %22
  ISUB := %23
  ITEST := %24
  IXOR := %25
  ICPIR := %26
  ISJP := %27
  ICASE := %28
  ILABEL := %29
  IDJNZ := %2A
  ILDIR := %2B
  ICPSIR := %2C
  ISTMT := %2D
  ISTMS := %33
  ILDMS := %34

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]

EXTERNAL
  puttb PROCEDURE (BYTE)
  puttw PROCEDURE (WORD)
  dmode PROCEDURE (PDESC) RETURNS (BYTE)
  dtag PROCEDURE (PDESC) RETURNS (BYTE)
  doff PROCEDURE (PDESC) RETURNS (WORD)
  dbase PROCEDURE (PDESC) RETURNS (WORD)
  dreg PROCEDURE (PDESC) RETURNS (WORD)
  dindex PROCEDURE (PDESC) RETURNS (WORD)
  datag PROCEDURE (PDESC) RETURNS (BYTE)
  dval PROCEDURE (PDESC) RETURNS (WORD)
  fixbx PROCEDURE (PDESC)
  markproc PROCEDURE (WORD)
  regnum PROCEDURE (WORD) RETURNS (BYTE)
  forgetall PROCEDURE
  remember PROCEDURE (WORD PDESC)
  forgetreg PROCEDURE (WORD)
  forgetvar PROCEDURE (PDESC)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Apply.p%T1.1 11/05/81 12:04:27 - 87wega3.2c.%00'

INTERNAL

  ! After the instruction: which registers no longer hold what is noted. !
  effects PROCEDURE (op BYTE, o1 PDESC, o2 PDESC, o3 PDESC, o4 PDESC)
  ENTRY
    IF op
    CASE IADD IAND IDIV IMULT IOR ISUB IXOR IEXTS ISLA ISLL ISRA ISRL THEN
      forgetreg(dreg(o1))
    CASE ICLR ICOM IDEC IINC INEG ITEST THEN
      IF dmode(o1) = MREG THEN
        forgetreg(dreg(o1))
      ELSE
        forgetvar(o1)
      FI
    CASE ILABEL ICALL IRET THEN
      forgetall
    CASE IBIT ICP ICPI IJP IJR INOP ICASE ISTMT THEN
    CASE ILD THEN
      forgetreg(dreg(o1))
      remember(dreg(o1), o2)
    CASE ILDA ILDRI ILDI ILDK THEN
      forgetreg(dreg(o1))
    CASE ISTI THEN
      forgetvar(o1)
    CASE ILDM THEN
      forgetall
    CASE ISTM THEN
      forgetall
    CASE IPOP THEN
      forgetreg(dreg(o1))
    CASE IPUSH IPUSHI THEN
    CASE IST THEN
      forgetvar(o1)
      remember(dreg(o2), o1)
    CASE ICPIR THEN
      forgetreg(dbase(o2))
      forgetreg(dreg(o3))
    CASE ISJP THEN
      forgetreg(dreg(o1))
      forgetreg(dbase(o2))
      forgetreg(dreg(o3))
    CASE IDJNZ THEN
      forgetreg(dreg(o1))
    CASE ILDIR ICPSIR THEN
      forgetreg(dbase(o1))
      forgetreg(dbase(o2))
      forgetreg(dreg(o3))
    ELSE
      forgetall
    FI
  END effects

  putvalue PROCEDURE (o PDESC)
  LOCAL
    tag BYTE
    base WORD
  ENTRY
    tag := dtag(o)
    puttb(tag)
    IF tag <> TNONE THEN puttw(doff(o)) FI
    base := 0
    IF datag(o)
    CASE TABS THEN
      puttb(1)
      puttw(dval(o) + base)
    CASE TLAB THEN
      puttb(5)
      puttw(dval(o))
    ELSE
      IF base <> 0 THEN
        puttb(1)
        puttw(base)
      ELSE
        puttb(0)
      FI
    FI
  END putvalue

  putopnd PROCEDURE (o PDESC)
  LOCAL
    mode BYTE
  ENTRY
    IF o <> NIL THEN
      mode := dmode(o)
      IF mode = MSTK THEN mode := MIR FI
      puttb(mode)
      IF mode
      CASE MIR MBA MBX THEN
        puttb(regnum(dbase(o)))
      FI
      IF mode
      CASE MREG THEN
        puttb(regnum(dreg(o)))
      FI
      IF mode
      CASE MX MBX THEN
        puttb(regnum(dindex(o)))
      FI
      IF mode
      CASE MIMM MDA MX MBA MLAB MCC THEN
        putvalue(o)
      FI
    FI
  END putopnd

  ! R8 .. R15 changed: the procedure saves them. !
  markused PROCEDURE (op BYTE, o PDESC, size BYTE)
  ENTRY
    IF op <> ISTMS ANDIF op <> ILDMS ANDIF dmode(o) = MREG ANDIF size <> SBYTE THEN markproc(dreg(o)) FI
  END markused

GLOBAL

  ! The instruction op.size o1,o2. !
  gen2 PROCEDURE (op BYTE, size BYTE, o1 PDESC, o2 PDESC)
  ENTRY
    fixbx(o1)
    markused(op, o1, size)
    fixbx(o2)
    puttb(BYTE %FF)
    puttb(op)
    puttb(size)
    putopnd(o1)
    putopnd(o2)
    effects(op, o1, o2, NIL, NIL)
  END gen2

  gen4 PROCEDURE (op BYTE, size BYTE, o1 PDESC, o2 PDESC, o3 PDESC, o4 PDESC)
  ENTRY
    fixbx(o1)
    markused(op, o1, size)
    fixbx(o2)
    fixbx(o3)
    fixbx(o4)
    puttb(BYTE %FF)
    puttb(op)
    puttb(size)
    putopnd(o1)
    putopnd(o2)
    putopnd(o3)
    putopnd(o4)
    effects(op, o1, o2, o3, o4)
  END gen4

  ! Without a change of the notes (entry, parameters). !
  gen2raw PROCEDURE (op BYTE, size BYTE, o1 PDESC, o2 PDESC)
  ENTRY
    fixbx(o1)
    markused(op, o1, size)
    fixbx(o2)
    puttb(BYTE %FF)
    puttb(op)
    puttb(size)
    putopnd(o1)
    putopnd(o2)
  END gen2raw

  gen4raw PROCEDURE (op BYTE, size BYTE, o1 PDESC, o2 PDESC, o3 PDESC, o4 PDESC)
  ENTRY
    fixbx(o1)
    markused(op, o1, size)
    fixbx(o2)
    fixbx(o3)
    fixbx(o4)
    puttb(BYTE %FF)
    puttb(op)
    puttb(size)
    putopnd(o1)
    putopnd(o2)
    putopnd(o3)
    putopnd(o4)
  END gen4raw

END apply
