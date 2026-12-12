#!/usr/bin/env python3
"""asorder.py - the order in which the PLZ assembler /bin/as writes the symbols of a module (a model, 2026-11-29).

Usage:
  asorder.py [-n] [-l] [--hh] [--as FILE] FILE.s [NAME ...]   the symbols of FILE.s (names with _, the labels L..; not ~L..) in
                                                  the order of first appearance, cut to 8 characters, entered into the
                                                  table of as; prints the table order (only the NAMEs when given, cut
                                                  too). -n: without the EPU names (as without -f); the default has them
                                                  (the assembler of the C compilers knew the EPU mnemonics). -l: the
                                                  names not cut (as /bin/as itself does). --hh: the table of 07/82
                                                  (old cas -HH): one name more (troff).
  The measurements and the probe script (the real /bin/as under the emulator): asorder.d/README.md.

The symbol table of as (read from /bin/as, pass 1; the code of the hash at 0x532c, the lookup at 0x5644, the step at
0x53e8, the table at 0x46f2 of the data, 2039 words):
- hash: the name with its length byte in front (count = (length & 0x7f) + 1 bytes, the length byte included); each byte b
  gives c = ((b & 0x5f) - 0xda) & 0xff (letters folded to upper case); c goes alternately into the low and the high byte of
  a word k (the low byte first), and after each byte h += k (16 bits); the slot is h % 2039;
- collisions: open addressing, the next slot is (slot + 47) % 2039; the names compare exactly (the hash folds the case:
  _bflag and _Bflag of whereis share the first slot, the second goes on; measured on the bss of /bin/whereis);
- the table starts with the permanent names of the data of as (records of 7 bytes of attributes, then the length byte,
  the name in upper case and a pad byte that makes the record even, from 0x413 of the data; 441 names, ARRAY .. PROJ),
  entered in their order; without -f the EPU ranges are left out (EPU_RANGES);
- the object lists the symbols in slot order (0 .. 2038).
Measured: 200 random names through /bin/as (without -f): the order of the model exactly; dcheck (07/82, v0): the ten
commons of the V7 source in V7 declaration order give the bss order of /etc/dcheck exactly; cpp (v0p): 47 of 57 commons
in place with the System III declaration order and the EPU names (32 without), all 57 when the names are cut to 8
characters (_bufstack is the only longer one; the 10 commons from it on followed it). /bin/as itself keeps a name of 12
characters whole (probe.sh): the names of the old compilers were cut before, where is not known (OLDCC_LOG.md,
2026-11-29).
"""
import os
import re
import struct
import sys

N = 2039
STEP = 47
# the names of the permanent table that as enters only with -f (the EPU), first and last name of each range
# two names the /bin/as of WEGA 3.1 lacks and the PLZ assembler of 1982 had (sdiff, dc; 2026-12-09, OLDCC.md D17),
# entered behind the permanent names
OLD_EXTRA = ['EXT', 'FOR']
# the table of 07/82 (old cas -HH, --hh): a name in slot 1861 more (troff 2026-12-12: not known which, TRACE has the slot)
OLD_0782 = ['TRACE']
EPU_RANGES = [('FABS', 'FLDIQ'), ('FLDTL', 'F7'), ('FEQ', 'FUN'), ('SCON', 'CMPFLG'), ('RN', 'PROJ')]
DEFAULT_AS = os.path.join(os.environ.get('WEGA_ROOT') or os.environ.get('WEGA') or '.', 'bin', 'as')	# WEGA_ROOT: the WEGA 3.1 tree


def ashash(name):
    s = [len(name)] + [ord(c) for c in name]
    n = (s[0] & 0x7f) + 1
    h = k = 0
    low = True
    for b in s[:n]:
        c = ((b & 0x5f) - 0xda) & 0xff
        k = ((k & 0xff00) | c) if low else ((k & 0x00ff) | (c << 8))
        low = not low
        h = (h + k) & 0xffff
    return h % N


def permanent(path=DEFAULT_AS, epu=True, hh=False):
    """the permanent names of as in the order of its data; without the EPU ranges when epu is False"""
    d = open(path, 'rb').read()
    tsize, dsize = struct.unpack('>HH', d[28:32])
    data = d[0x28 + tsize:0x28 + tsize + dsize]
    p, names = 0x413, []
    while True:
        L = data[p]
        if not 1 <= L <= 20:
            break
        names.append(data[p + 1:p + 1 + L].decode())
        p += 1 + L + (1 if (1 + L) % 2 == 0 else 0) + 7
    if not epu:
        out, skip = [], None
        for n in names:
            if skip is None:
                for a, b in EPU_RANGES:
                    if n == a:
                        skip = b
                        break
            if skip is None:
                out.append(n)
            elif n == skip:
                skip = None
        names = out
    return names + OLD_EXTRA + (OLD_0782 if hh else [])


def build(perm, names):
    tab = [None] * N
    for n in list(perm) + list(names):
        i = ashash(n)
        while tab[i] is not None and tab[i] != n:	# exact (_bflag and _Bflag of whereis are two)
            i = (i + STEP) % N
        if tab[i] is None:
            tab[i] = n
    return tab


def order(perm, names):
    s = set(names)
    return [n for n in build(perm, names) if n in s]


def symbols(text, cut=8):
    """the symbols in the order of first appearance; cut: the significant characters (None: all)"""
    out = []
    for m in re.finditer(r'\b_[A-Za-z_0-9]+|(?<![~\w])L\d+', text):	# ~L1, ~L2 get no slot (troff 2026-12-12)
        w = m.group(0)[:cut] if cut else m.group(0)
        if w not in out:
            out.append(w)
    return out


def main():
    a = sys.argv[1:]
    epu, path, cut, hh = True, DEFAULT_AS, 8, False
    while a[:1] in (['-n'], ['-l'], ['--hh']):
        if a[0] == '-n':
            epu = False
        elif a[0] == '--hh':
            hh = True
        else:
            cut = None
        a = a[1:]
    if a[:1] == ['--as']:
        path, a = a[1], a[2:]
    if not a:
        sys.exit(__doc__)
    names = symbols(open(a[0]).read(), cut)
    o = order(permanent(path, epu, hh), names)
    want = set(n[:cut] if cut else n for n in a[1:])
    print(' '.join(n for n in o if not want or n in want))


if __name__ == '__main__':
    main()
