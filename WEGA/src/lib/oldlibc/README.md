# oldlibc - the libraries of the time of the old programs

The shipped library (`/lib/libc.a`, sources in `../libc`) is not the only libc inside the original programs: each was linked from a
libc of its time. `make` builds them as `../libc-vN.a`; the Makefile names per library its members in the order of the original
programs, and for each module how it is made:

    <module>/0_<n>.c     a source for this version; the Makefile also uses sources of ../libc with another compiler
    <module>/<module>.c  a System III source (a module without its own 0_n.c)
    <module>/0_<n>.s     assembler (cas syntax), where a compiler we do not have made the module, or it was assembler in the original;
                         a 0_<n>.c beside it is a draft

The version numbers are invented (`0_1`, `0_2`, ...); the same bytes have the same number. What each version holds and why: `host/KNOWLEDGE.md`, "oldlibc".
A program finds its library with `host/recon/libc.py walk`. `host/recon/libc.py fit -a` measures which source and compiler give which of the
.s, `host/recon/libc.py fit` tries one source. How a library was found: the members of programs whose versions and order do not conflict.

## State

130 of 143 modules from C. Which program uses which library: `host/KNOWLEDGE.md`, "The libraries of the old programs".

## Open

The 13 `.s`, waiting for a compiler or a source form (`host/recon/libc.py fit`, `libc.py fit -a`; what was tried:
`host/OLDCC_LOG.md`):

- With v1q (size): `doprnt` 0_1.
- With v0: `doprnt` 0_3 (`_align` exact with `OLD_D3K2`, `_doprnt` open; `.extern __fltuse` as the compiler writes it for code with double, zmprint 2026-12-09), `ctime` 0_2 (v0 with the `OLD_D2Q` of v0p: `ld r6,0(r15); ldl rr6,@r6` in gmtime, `n` in r6 of ct_numb; rr2 for rr0 in localtime, asctime; the
  same ctime is in at, cron, calprog and 12 more).
- Libc of the passes: `malloc` 0_3 (a parameter reloaded at a label, the order of `q+temp-1`), `cnvt` 0_2 (`-val` of a long
  parameter from memory, one witness), `doprnt` 0_5, 0_7 (`_align` exact with `OLD_D3K2`; `ap = argp` reloads, the order of a double
  argument), `fltioc` 0_1.
- Others: `swap` 0_1, `malloc` 0_4, `doprnt` 0_8 (0_1 with a smaller frame in `_strout`, libc-v10).
- Assembler in the original, these stay `.s`: `open` 0_1, `ecvt` 0_1.
- Cut from a program (`libc.py cut` of git b0d50b5f^), no compiler or source form found yet: `ftell` 0_3, `fdopen` 0_3 (lp_nf; libc-v4, libc-v9), `ctime` 0_3 (lp; libc-v17); `fseek` 0_4 (acctwtmp), `fltioc` 0_2, `ecvt` 0_2, `pow10` 0_1 (acctcon2), `ctime` 0_4 (`_tzname` made symbolic), `getenv` 0_3, `calloc` 0_4, `mktemp` 0_3 (wtmpfix), `fgets` 0_3 (fwtmp), `fgets` 0_4 (checkeq: 0_3 with a frame word more; libc-v3, 2026-12-05), `strncmp` 0_2 (acctdusg), `freopen` 0_2 (acctcms), `atoi` 0_4, `getpwent` 0_3 (acctprc1), `ftell` 0_4 (wtmpfix) (libc-v10; the same bytes in the other acct programs, 2026-12-02); `fltioc` 0_3 (acctcon1; libc-v9); `fltioc` 0_4 (units: 0_2 with a frame word more in every function; libc-v3, 2026-12-05); `fltioc` 0_5 (pack: 0_1 with `__fltuse` a ret of its own and two reloads less; libc-v1, 2026-12-06); `crypt` 0_2 (makekey: setkey 218 bytes, no compiler gives the sizes; libc-v1, 2026-12-02); `popen` 0_3 (awk: 0_1 with frames of 22 and 26 bytes for 14; libc-v6, 2026-12-07).