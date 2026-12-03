# spellprog: the source

`/usr/lib/spell` of WEGA (SCCS `@[$]spell.c	1.1  07/23/82 22:12:50 - 87wega3.2`) is V7's `spell.c` (printf, fprintf), not
System III's `spellprog.c` (fwrite): `src/cmd/spell/spell.c` is V7's file from the unix-history-archive
(`V7/usr/src/cmd/spell/spell.c`, owner 2026-12-01), the WEGA sccsid in front of the include; `spell.h` is System III's
(without `-Dsmall` the same as V7's). Built by ccv0 with the old cas order (-:a-H), libc-v1, the old crt0 (`src/cmd/spell/Makefile`).
The compare directory is `spellprog`: `compare/spell` is the corpus of the script /usr/bin/spell.

Byte-identical (checkall). Odd source forms (findings.json): `s` (nested `if` instead of `&&`), `an` (`return(0)` in braces), `ily`
(an unused label); the rest follows from the rules of ccv0 (`OLD_D3K` for `ize`, `y_to_e`, `bility`, `skipv`; `OLD_D6S` for
`vowel`, `OLDCC.md`). libc-v1 has tolower/0_2 alone in place of toupper/0_1 (owner 2026-12-01).
The corpus: `tests.txt` (10 cases).
