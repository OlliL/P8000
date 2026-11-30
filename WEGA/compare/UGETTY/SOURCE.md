# UGETTY: the source

`/etc/UGETTY` of WEGA is `/etc/getty` (`@[$]getty.c	2.5  01/03/84 08:13:27 - 87wega3.2`, the same size) with 16 bytes
changed: the 8 calls of puts and putchr (calr) in main and getname are nop (%8D07). It is a getty that writes nothing:
no prompt, no echo of erase and kill, no echo of the name, no newline before /etc/login. Measured 2026-11-30 (cmp -l).

The rebuild (owner 2026-11-30): `src/cmd/getty.c` has the 8 calls inside `#ifndef UGETTY`. The byte-identical build makes
UGETTY from the linked getty with `src/cmd/ugetty.sh` (dd, echo, cmp: it runs on WEGA too), which first checks that the 16
bytes at the offsets are the 8 calls of that getty and fails otherwise; the shipped build ($(SHIP) set) compiles getty.c
with -DUGETTY, since its code lies elsewhere. Byte-identical, measured 2026-11-30.

The corpus: the cases of the getty corpus (`corpus.py`); the output, UGETTY's only difference, is not seen under z8k-emu
(increment 175).
