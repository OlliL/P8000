#!/usr/bin/env python3
"""plzdata.py - the data of a PLZ program as PLZ/ASM declarations (increment 170)

    plzdata.py [-s] [-n NAME] PROGRAM LO HI

Prints declarations of BYTE arrays that give the bytes LO..HI (hex) of the data of PROGRAM (a path below the root, as
bin/as, or a file) when assembled by as: consecutive BYTE arrays follow each other without a pad. Printable runs become
strings ('...', at most 60 characters: longer ones are error 230 of as), the other bytes lists of byte constants
(16 a line: a string in a list is error 120), runs of 32 or more zero bytes an array without initial value. The names
are NAME1, NAME2, ... (default d). -s: the permanent symbol table of as (records of 7 bytes of attributes, the length,
the name, a pad byte; host/recon/asorder.py): one record a line, the name as characters.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../tools'))
import paths  # noqa: E402
from sout import SOut  # noqa: E402


def cbyte(c):
    if 0x41 <= c <= 0x5a or 0x61 <= c <= 0x7a or 0x30 <= c <= 0x39 or c in b'_$.':
        return "'%c'" % c
    return '%%%02X' % c


def sbyte(c):
    if c == 0x0d:
        return '%R'
    if c == 9:
        return '%T'
    if c == 0:
        return '%00'
    if c == 0x27:
        return '%Q'
    if c == 0x25:
        return '%%'
    return chr(c)


def printable(c):
    return 32 <= c < 127 or c in (9, 13)


def generic(d, lo, name):
    out, i, k = [], 0, 1
    while i < len(d):
        j = i
        while j < len(d) and d[j] == 0:
            j += 1
        if j - i >= 32:
            out.append('%s%d ARRAY [%d BYTE]' % (name, k, j - i))
            k, i = k + 1, j
            continue
        j = i
        while j < len(d) and printable(d[j]) and j - i < 60:
            j += 1
        if j - i >= 4:
            if j < len(d) and d[j] == 0:
                j += 1
            out.append("%s%d ARRAY [* BYTE] := '%s'" % (name, k, ''.join(sbyte(c) for c in d[i:j])))
            k, i = k + 1, j
            continue
        j = i + 1
        while j < len(d) and j - i < 16 and not (printable(d[j]) and all(printable(c) for c in d[j:j + 4])) and \
                not (d[j:j + 32] == bytes(32)):
            j += 1
        out.append('%s%d ARRAY [* BYTE] := [%s]' % (name, k, ' '.join('%%%02X' % c for c in d[i:j])))
        k, i = k + 1, j
    return out


def symtab(d, lo, name):
    out, p, k = [], 0, 1
    while p + 8 <= len(d):
        L = d[p + 7]
        if not 1 <= L <= 20:
            break
        n = 8 + L
        if (lo + p + 8 + L) % 2:
            n += 1
        out.append('%s%d ARRAY [* BYTE] := [%s]' % (name, k, ' '.join(
            ['%%%02X' % c for c in d[p:p + 8]] + [cbyte(c) for c in d[p + 8:p + 8 + L]] +
            ['%%%02X' % c for c in d[p + 8 + L:p + n]])))
        p, k = p + n, k + 1
    return out, p


def main(argv):
    rec, name = False, 'd'
    while argv and argv[0].startswith('-'):
        if argv[0] == '-s':
            rec = True
            argv = argv[1:]
        elif argv[0] == '-n':
            name, argv = argv[1], argv[2:]
        else:
            sys.exit(__doc__)
    if len(argv) != 3:
        sys.exit(__doc__)
    f = argv[0] if os.path.exists(argv[0]) else os.path.join(paths.WEGA_ROOT, argv[0])
    s = SOut(open(f, 'rb').read())
    data = s.image[s.segs[0]['code']:]
    lo, hi = int(argv[1], 16), int(argv[2], 16)
    d = data[lo:hi]
    if rec:
        out, p = symtab(d, lo, name)
        out += generic(d[p:], lo + p, name + 'x')
    else:
        out = generic(d, lo, name)
    print('\n'.join(out))


if __name__ == '__main__':
    main(sys.argv[1:])
