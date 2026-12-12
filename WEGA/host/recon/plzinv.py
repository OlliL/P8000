#!/usr/bin/env python3
"""plzinv.py - the inventory of the PLZ files of the WEGA root (increment 170, step 0.1)

    plzinv.py header     size, magic, code/data/bss, entry of each file
    plzinv.py zeus       the bytes patched against ZEUS 3.21 (P8000/tmp/zeus321_root), as runs with their text
    plzinv.py sccs       the SCCS lines (@[$]NAME VERSION DATE) of each file, in their order
    plzinv.py map        per program: the procedures of plzcg (push r14; ld r14,r15) and the system calls, as runs
    plzinv.py share A B [MIN]   the blocks of code A and B share (addresses masked; MIN instructions, default 40);
                                A and B are paths below the root (usr/bin/plzcg) or objects
"""
import difflib
import os
import re
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../tools'))
import paths  # noqa: E402
import z8k  # noqa: E402
from sout import SOut  # noqa: E402

FILES = ['bin/as', 'lib/as2', 'lib/asz2', 'lib/as2d', 'lib/asz2d', 'usr/bin/plz', 'usr/bin/plzsys', 'usr/bin/plzcg',
         'usr/bin/uimage', 'usr/lib/plzcg2', 'usr/lib/plzcg2d', 'usr/lib/plzcg3', 'usr/lib/plzcg3d', 'usr/lib/libp.a']
ZEUS = os.path.join(paths.P8000, 'tmp', 'zeus321_root')


def path(f):
    return f if os.path.exists(f) and not os.path.exists(os.path.join(paths.WEGA_ROOT, f)) else \
        os.path.join(paths.WEGA_ROOT, f)


def sout(f):
    return SOut(open(path(f), 'rb').read())


def code(f):
    a = sout(f)
    return bytes(a.image[0:a.segs[0]['code']])


def dis(f):
    c, buf, pc, out = code(f), None, 0, []
    buf = z8k.Buf(c, 0)
    while pc + 2 <= len(c):
        i = z8k.decode(buf, pc, False)
        if i is None:
            out.append((pc, '.word %02x%02x' % (c[pc], c[pc + 1])))
            pc += 2
        else:
            out.append((pc, z8k.text(i)))
            pc = i.end
    return out


def header():
    for f in FILES:
        if f.endswith('.a'):
            print('%-16s %6d archive' % (f, os.path.getsize(path(f))))
            continue
        a = sout(f)
        s = a.segs[0]
        print('%-16s %6d magic %04x code %5d data %5d bss %4d entry %04x' % (
            f, os.path.getsize(path(f)), a.magic, s['code'], s['data'], s['bss'], a.entry))


def zeus():
    for f in FILES:
        z = os.path.join(ZEUS, f)
        if not os.path.exists(z):
            print('== %s: not in ZEUS 3.21' % f)
            continue
        a, b = open(path(f), 'rb').read(), open(z, 'rb').read()
        runs = []
        for i in range(min(len(a), len(b))):
            if a[i] != b[i]:
                if runs and i - runs[-1][1] <= 8:
                    runs[-1][1] = i
                else:
                    runs.append([i, i])
        print('== %s: %d bytes in %d runs%s' % (f, sum(1 for i in range(min(len(a), len(b))) if a[i] != b[i]),
                                               len(runs), '' if len(a) == len(b) else ' (sizes differ)'))
        t = lambda x, lo, hi: x[max(0, lo):hi].decode('latin1').replace('\n', '\\n').replace('\0', '.')  # noqa: E731
        for lo, hi in runs:
            print('  %05x WEGA %-30r ZEUS %r' % (lo, t(a, lo - 6, hi + 7), t(b, lo - 6, hi + 7)))


def sccs():
    for f in FILES:
        d = open(path(f), 'rb').read().decode('latin1')
        print('== %s: %s' % (f, '; '.join('%s %s %s' % m for m in
                                         re.findall(r'@\[\$\]([^\t\0]+)\t([0-9.]+) ([0-9/]+)', d))))


def kmap():
    for f in ('bin/as', 'lib/as2', 'lib/asz2', 'usr/bin/plzsys', 'usr/bin/plzcg', 'usr/lib/plzcg2', 'usr/lib/plzcg3',
              'usr/bin/plz', 'usr/bin/uimage'):
        L, runs = dis(f), []
        for k, (a, t) in enumerate(L):
            kind = None
            if t.startswith('push\t@r15,r14') and k + 1 < len(L) and L[k + 1][1].startswith('ld\tr14,r15'):
                kind = 'PLZ'
            elif t.startswith('sc\t'):
                kind = 'sc'
            if kind:
                if runs and runs[-1][2] == kind:
                    runs[-1][1] = a
                    runs[-1][3] += 1
                else:
                    runs.append([a, a, kind, 1])
        print('== %s (code %x): %s' % (f, len(code(f)), ', '.join('%04x..%04x %s %d' % tuple(r) for r in runs)))


def share(a, b, n=40):
    la, lb = dis(a), dis(b)
    ta = [re.sub(r'%[0-9A-F]{4}', 'A', t) for _, t in la]
    tb = [re.sub(r'%[0-9A-F]{4}', 'A', t) for _, t in lb]
    for m in difflib.SequenceMatcher(None, ta, tb, autojunk=False).get_matching_blocks():
        if m.size >= n:
            print('%04x..%04x == %04x..%04x (%d instructions)' % (la[m.a][0], la[m.a + m.size - 1][0],
                                                                lb[m.b][0], lb[m.b + m.size - 1][0], m.size))


def main():
    c = sys.argv[1] if len(sys.argv) > 1 else ''
    if c == 'header':
        header()
    elif c == 'zeus':
        zeus()
    elif c == 'sccs':
        sccs()
    elif c == 'map':
        kmap()
    elif c == 'share' and len(sys.argv) >= 4:
        share(sys.argv[2], sys.argv[3], int(sys.argv[4]) if len(sys.argv) > 4 else 40)
    else:
        sys.exit(__doc__)


if __name__ == '__main__':
    main()
