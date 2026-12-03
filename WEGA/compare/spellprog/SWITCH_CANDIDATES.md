# spellprog: candidates for a switch

| id | guessed mechanism (pass) | open witnesses | status |
|----|--------------------------|----------------|--------|
| K1 | popt (v0) `codemove`: the original moves the block of the switch head (`switch(Tolower(c))`) to the site of the jump of the true arm of the ternary, the false arm (`ld r2,0(r15); jr`) then stands behind the `jp @r2`; ours moves it at the join of the arms, so the true arm keeps `jpr` over the false arm. Order of codemove, the removal of `ld r2,r2` and the jump chain | spell `vowel` (a5e..a7c: `jr eq,%0A78` against `jr eq,%045C`-style inline arm) | candidate, trace in OLDCC_LOG.md |
