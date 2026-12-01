# diffh: the source

`/usr/lib/diffh` of WEGA (SCCS `@[$]diffh.c	1.3 01/26/83 11:01:01 - 87wega3.2`, crt0 3.1 01/26/83): `src/cmd/diffh.c`
is System III's diffh.c with the WEGA sccsid in front and the changes of its version 1.3, found from the code: an exit
status (1 when the files differ), output() without a value (each caller returns 1), cmp without the debug print and
`int debug` (findings.json). Built by ccv1, libc-v4, the old crt0. Byte-identical. The corpus: `tests.txt` (16 cases).
