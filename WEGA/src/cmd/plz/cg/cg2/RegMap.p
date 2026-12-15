! RegMap.p: /usr/lib/plzcg2 0xdfac..0xe6c2 (PLZ/SYS), its data 0x9c50..0x9d8a: the registers in use; a register code
  has the group (0: R0 .. R3) in its upper and the place in the group in its lower byte !

regmap MODULE

CONSTANT
  SBYTE := 1
  SWORD := 3
  SLONG := 7
  SQUAD := %0F

TYPE
  RMAP ARRAY [4 BYTE]

EXTERNAL
  fatal PROCEDURE (BYTE)
  segment BYTE
  regsused ARRAY [256 BYTE]
  procno BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]RegMap.p%T1.1 11/05/81 12:17:56 - 87wega3.2c.%00'
  taken ARRAY [21 RMAP]  ! the registers in use: a byte for each group of four, a stack of 21 levels !
  level BYTE
  noted RMAP  ! the registers with a note (RegNote.p) !
  ! the bits by the register code (the lower byte): 1, 3 ... RLn, RHn, 2 Rn, 4 RRn, 8 RQn !
  regbits ARRAY [16 BYTE] := [0 2 3 1 %0F 8 %0C 4 %FF %20 %30 %10 %F0 %80 %C0 %40]
  ! other registers of a code: by RHIGH .. RLOHALF !
  regrel ARRAY [80 BYTE] := [0 3 0 0 0 7 2 0 0 %0B 0 0 4 %0F %0A 0 0 0 6 1 %0C 0 0 5 0 0 %0E 9 0 0 0 %0D 0 2 4 2 8 6
      4 6 0 %0A %0C %0A 8 %0E %0C %0E 0 0 3 0 2 0 7 0 4 0 %0B 0 %0A 0 %0F 0 0 0 1 0 6 0 5 0 %0C 0 9 0 %0E 0 %0D 0]
  regsizes ARRAY [16 BYTE] := [0 1 3 1 7 1 3 1 %0F 1 3 1 7 1 3 1]
  regnums ARRAY [16 BYTE] := [0 8 0 0 0 9 1 1 0 %0A 2 2 2 %0B 3 ...]
  bytetab ARRAY [16 WORD] := [0 %0202 0 2 0 %0206 0 6 0 %020A 0 %0A 0 %020E 0 %0E]

GLOBAL

  pushregs PROCEDURE
  ENTRY
    IF level >= %14 THEN fatal(151) FI
    level += 1
    taken[level][0] := taken[level - 1][0]
    taken[level][1] := taken[level - 1][1]
    taken[level][2] := taken[level - 1][2]
    taken[level][3] := taken[level - 1][3]
  END pushregs

  popregs PROCEDURE
  ENTRY
    IF level > 0 THEN
      level -= 1
    ELSE
      fatal(152)
    FI
  END popregs

  newregs PROCEDURE
  ENTRY
    IF level >= %14 THEN fatal(151) FI
    level += 1
    taken[level][0] := taken[0][0]
    taken[level][1] := taken[0][1]
    taken[level][2] := taken[0][2]
    taken[level][3] := taken[0][3]
  END newregs

  noregs PROCEDURE RETURNS (yes BYTE)
  ENTRY
    IF taken[level][0] = taken[0][0] ANDIF taken[level][1] = taken[0][1] ANDIF
        taken[level][2] = taken[0][2] ANDIF taken[level][3] = taken[0][3] THEN
      yes := 1
    ELSE
      yes := 0
    FI
  END noregs

  initregs PROCEDURE
  ENTRY
    level := 0
    taken[0][0] := 0
    taken[0][1] := 0
    taken[0][2] := 0
    IF segment = 1 THEN
      taken[0][3] := %0F - %10
    ELSE
      taken[0][3] := %30 + %C0
    FI
    noted[0] := 0
    noted[1] := 0
    noted[2] := 0
    noted[3] := 0
  END initregs

  clearnote PROCEDURE
  ENTRY
    noted[0] := 0
    noted[1] := 0
    noted[2] := 0
    noted[3] := 0
  END clearnote

INTERNAL

  regloop PROCEDURE (size BYTE, byter BYTE, not0 BYTE) RETURNS (first WORD, step WORD, grp WORD, mask BYTE)
  ENTRY
    IF size
    CASE SBYTE THEN
      first := %0F
      step := 2
    CASE SWORD THEN
      first := %0E
      step := 4
    CASE SLONG THEN
      first := %0C
      step := 8
    CASE SQUAD THEN
      first := 8
      step := 8
    FI
    IF byter = 1 THEN
      grp := 1
    ELSE
      grp := 3
    FI
    IF not0 = 1 THEN
      mask := 3
    ELSE
      mask := 0
    FI
  END regloop

GLOBAL

  ! A free register; the first time one without a note. !
  findreg PROCEDURE (size BYTE, byter BYTE, not0 BYTE) RETURNS (reg WORD)
  LOCAL
    first WORD
    step WORD
    grp WORD
    mask BYTE
    m BYTE
    pass BYTE
  ENTRY
    pass := 1
    DO
      first, step, grp, mask := regloop(size, byter, not0)
      DO
        reg := first
        m := taken[level][grp]
        IF grp = 0 THEN m := m OR mask FI
        IF pass = 1 THEN m := noted[grp] OR m FI
        DO
          IF INTEGER reg <= 0 THEN EXIT FI
          IF regbits[reg] AND m = 0 THEN
            reg += grp * %0100
            RETURN
          FI
          reg -= step
        OD
        IF grp <= 0 THEN EXIT FI
        grp -= 1
      OD
      IF pass <> 1 THEN EXIT FI
      pass := 0
    OD
    reg := 0
  END findreg

  isfreereg PROCEDURE (reg WORD) RETURNS (yes BYTE)
  LOCAL
    grp BYTE
    k BYTE
  ENTRY
    grp := BYTE (reg / %0100)
    k := BYTE reg
    IF taken[level][grp] AND regbits[k] = 0 THEN
      yes := 1
    ELSE
      yes := 0
    FI
  END isfreereg

  usereg PROCEDURE (reg WORD, outer BYTE)
  LOCAL
    grp BYTE
    k BYTE
    n BYTE
  ENTRY
    grp := BYTE (reg / %0100)
    k := BYTE reg
    n := level
    IF outer = 1 THEN n := n - 1 FI
    taken[n][grp] := taken[n][grp] OR regbits[k]
  END usereg

  markproc PROCEDURE (reg WORD)
  LOCAL
    grp BYTE
  ENTRY
    grp := BYTE (reg / %0100)
    IF grp = 2 ORIF grp = 3 THEN regsused[procno] := 1 FI
  END markproc

  freereg PROCEDURE (reg WORD)
  LOCAL
    grp BYTE
    k BYTE
  ENTRY
    grp := BYTE (reg / %0100)
    k := BYTE reg
    taken[level][grp] := taken[level][grp] AND (NOT regbits[k])
  END freereg

  notereg PROCEDURE (reg WORD)
  LOCAL
    grp BYTE
    k BYTE
  ENTRY
    grp := BYTE (reg / %0100)
    k := BYTE reg
    noted[grp] := noted[grp] OR regbits[k]
  END notereg

  unnote PROCEDURE (reg WORD)
  LOCAL
    grp BYTE
    k BYTE
  ENTRY
    grp := BYTE (reg / %0100)
    k := BYTE reg
    noted[grp] := noted[grp] AND (NOT regbits[k])
  END unnote

  related PROCEDURE (reg WORD, rel BYTE) RETURNS (r WORD)
  LOCAL
    grp WORD
    k BYTE
  ENTRY
    grp := reg AND %FF00
    k := BYTE reg
    r := WORD regrel[k + rel]
    IF r <> 0 THEN r += grp FI
  END related

  regsize PROCEDURE (reg WORD) RETURNS (size BYTE)
  LOCAL
    grp BYTE
    k BYTE
  ENTRY
    grp := BYTE (reg / %0100)
    k := BYTE reg
    size := regsizes[k]
  END regsize

  regnum PROCEDURE (reg WORD) RETURNS (r BYTE)
  LOCAL
    grp BYTE
    k BYTE
  ENTRY
    grp := BYTE (reg / %0100)
    k := BYTE reg
    r := regnums[k] + 4 * grp
  END regnum

  sharebits PROCEDURE (r1 WORD, r2 WORD) RETURNS (yes BYTE)
  LOCAL
    g1 BYTE
    g2 BYTE
    k1 BYTE
    k2 BYTE
  ENTRY
    yes := 0
    g1 := BYTE (r1 / %0100)
    g2 := BYTE (r2 / %0100)
    IF g1 = g2 THEN
      k1 := BYTE r1
      k2 := BYTE r2
      IF regbits[k1] AND regbits[k2] <> 0 THEN yes := 1 FI
    FI
  END sharebits

  bytereg PROCEDURE (n WORD) RETURNS (reg WORD)
  LOCAL
    k BYTE
    grp BYTE
  ENTRY
    k := BYTE n
    grp := BYTE (n / %0100)
    reg := bytetab[k]
    reg += WORD grp * %0100
  END bytereg

  ishigh PROCEDURE (reg WORD) RETURNS (yes BYTE)
  LOCAL
    k BYTE
  ENTRY
    yes := 0
    k := BYTE reg
    k -= k / 4 * 4
    IF k = 3 THEN yes := 1 FI
  END ishigh

END regmap
