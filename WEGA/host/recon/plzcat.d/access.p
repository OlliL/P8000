m MODULE
TYPE
  R RECORD [f1 BYTE f2 WORD f3 ^R]
  PR ^R
GLOBAL
  aw ARRAY [10 WORD]
  ab ARRAY [10 BYTE]
  a2 ARRAY [4 5 WORD]
  r R
  ar ARRAY [5 R]
  p PR
  pw ^WORD
  pb ^BYTE
  w WORD
  b BYTE
  ix WORD
  ib BYTE
  f PROCEDURE (q PR)
  LOCAL lw ARRAY [4 WORD]
        lr R
  ENTRY
    w := aw[3]
    w := aw[ix]
    w := aw[ib]
    b := ab[ix]
    w := a2[ix 2]
    w := a2[ix ix]
    w := r.f2
    b := r.f1
    w := ar[ix].f2
    w := p^.f2
    w := q^.f2
    w := q^.f3^.f2
    w := pw^
    b := pb^
    pw := #aw[ix]
    pb := INC pb
    pw := INC pw
    p := #r
    w := lw[ix]
    w := lr.f2
    aw[ix] := w
    p^.f2 := w
  END f
END m
