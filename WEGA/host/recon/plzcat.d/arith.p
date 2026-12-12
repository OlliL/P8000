m MODULE
GLOBAL
  a b c WORD
  i j k INTEGER
  x y z BYTE
  s t SHORT_INTEGER
  l1 l2 l3 LONG
  w PROCEDURE
  ENTRY
    a := b + c
    a := b - c
    a := b * c
    a := b / c
    a := b MOD c
    a := b AND c
    a := b OR c
    a := b XOR c
    a := NOT b
    a := - b
    a += 1
    a -= c
    a := b + 1
    a := b * 4
    a := b / 2
    a := 0
  END w
  n PROCEDURE
  ENTRY
    i := j * k
    i := j / k
    i := j MOD k
    i := ABS j
    i := - j
  END n
  bt PROCEDURE
  ENTRY
    x := y + z
    x := y * z
    x := y / z
    s := t / s
    x := 0
    x += 1
  END bt
  lg PROCEDURE
  ENTRY
    l1 := l2 + l3
    l1 := l2 * l3
    l1 := l2 / l3
    l1 := 0
    l1 := LONG a
  END lg
  cv PROCEDURE
  ENTRY
    a := WORD x
    i := INTEGER s
    x := BYTE a
    s := SHORT_INTEGER i
    i := INTEGER a
  END cv
END m
