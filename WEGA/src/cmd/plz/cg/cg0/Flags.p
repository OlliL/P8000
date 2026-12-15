! Flags.p: /usr/bin/plzcg 0x044a..0x053c (PLZ/SYS), its data 0x0382..0x04ea: the options and what depends on the
  processor !

flags MODULE

CONSTANT
  SWORD := 3
  SLONG := 7

TYPE
  PB ^BYTE
  PLNK ^LNK
  LNK RECORD [pos WORD next PLNK]
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PLTAB ^LTAB
  LTAB RECORD [pos WORD next PLTAB n BYTE tab PTAB]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Flags.p%T1.1 11/05/81 11:40:27 - 87wega3.2c.%00'

GLOBAL
  segment BYTE  ! 1: code for the Z8001 (segmented), 0: Z8002 !
  adrsize BYTE  ! the size of an address: SWORD or SLONG !
  idxsize BYTE  ! the size of an index !
  memmask BYTE  ! the alignment of the records of pass 3 !
  adrlen BYTE  ! the bytes of an address in an instruction: 2 or 4 !

INTERNAL
  wordlen BYTE

GLOBAL
  parmbase WORD  ! the offset of the first parameter on the stack behind the saved frame pointer !
  regfp WORD  ! the frame pointer RR12 or R14, as the register codes of RegMap.p !
  regfpo WORD  ! its offset half: R13 or R14 !
  regsp WORD  ! the stack pointer RR14 or R15 !
  regspo WORD  ! its offset half R15 !

INTERNAL
  numfp BYTE
  numfpo BYTE
  numsp BYTE
  numspo BYTE

GLOBAL
  hasprocs WORD  ! 0: a module without procedures !
  modbyte BYTE
  modhead PB  ! the rest of the head of the module !
  optlist BYTE  ! -l: the listing !
  opttree BYTE  ! -t: the trees into the listing !
  optshare BYTE  ! -s: shared !
  optverb BYTE  ! -v: messages !
  optdebug BYTE  ! -d: the debug file !
  closing BYTE  ! 1: errors of the files are ignored !
  newz BYTE  ! 1: Z code of plzsys 4 !
  datapos WORD  ! the places of the two RSECT records in the object file !
  codepos WORD
  linetabs PLTAB  ! the tables of the statement numbers (record RCASE, types %52 and %62) !
  globprocs PLNK  ! the places of the RGLOB records of procedures: their addresses come in pass 3 !
  regsused ARRAY [256 BYTE]  ! by procedure: 1: it changes a register of the groups 2 and 3, so these are saved !
  procno BYTE

GLOBAL

  ! seg: 1 for the Z8001. !
  setproc PROCEDURE (seg BYTE)
  ENTRY
    segment := seg
    IF segment = 1 THEN
      adrsize := SLONG
      idxsize := SWORD
      adrlen := 4
      wordlen := 2
      parmbase := 8
      regfp := %0304
      regfpo := %0306
      regsp := %030C
      regspo := %030E
      numfp := %0C
      numfpo := %0D
      numsp := %0E
      numspo := %0F
    ELSE
      adrsize := SWORD
      idxsize := SWORD
      adrlen := 2
      wordlen := 2
      parmbase := 4
      regfp := %030A
      regfpo := %030A
      regsp := %030E
      regspo := %030E
      numfp := %0E
      numfpo := %0E
      numsp := %0F
      numspo := %0F
    FI
    closing := 0
    IF 2
    CASE 2 THEN
      memmask := 3
    CASE 4 THEN
      memmask := 7
    FI
  END setproc

END flags
