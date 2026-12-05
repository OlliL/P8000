# cref against System III

`/usr/bin/cref` of WEGA against `cmd/cref/dr.c`, `put.c`, `acts.c` of System III. Measured 2026-12-05 (byte-identical).

## WEGA's own

- The SCCS lines `@[$]dr.c 1.2`, `put.c 1.1`, `acts.c 1.2`, all `11/18/83` (the first data of each module).
- C only: the flags `-a`, `-c`, `-e` are gone (no atab, etab, aign, eign in /usr/lib/cref; the usage still names
  them), `ctab` and `cign` are the defaults, and `main` sets `cflag = 1` behind the flags.
- The temporary files are `/tmp/crt0a` .. `/tmp/crt4a` (System III `/usr/tmp/...`): the letter that is counted up is
  `tmp[N][9]` instead of `[13]`.
