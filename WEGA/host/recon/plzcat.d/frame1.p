m MODULE

EXTERNAL
  g PROCEDURE (c WORD) RETURNS (r WORD)

GLOBAL
  cnt WORD

  f PROCEDURE (a WORD, b WORD) RETURNS (r WORD)
  LOCAL x WORD
        y WORD
  ENTRY
    x := a + b
    y := b
    IF x > 10 THEN
      x := g(x)
    FI
    cnt := cnt + y
    r := x
  END f
END m
