#!/usr/bin/env python3
"""plzcmp.py - compare a built PLZ program or object with the original, procedure by procedure (increment 170)

    plzcmp.py [-v|-a] ORIG[@LO-HI] NEW[@LO-HI]

ORIG and NEW are s.out files (a program or an object; a path below the root, as bin/as, or a file). @LO-HI (hex) limits
the code compared (default: all of it). Both are cut into PLZ procedures at their prologue `push @r15,r14; ld r14,r15`
(the code before the first prologue is one block of its own), the pieces paired in their order, and their instructions
compared with addresses and immediates of 4 hex digits masked (not the frame offsets, `%FFxx(r14)`, nor the record offsets, `rN(#%00xx)`). One line per piece: index, the address in ORIG and NEW,
OK or DIFF n (instructions that differ) or MISSING; then the totals. -v: the first differing lines of each DIFF; -a: all of them.
"""
import difflib
import os
import re
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../tools'))
import paths  # noqa: E402
import z8k  # noqa: E402
from sout import SOut  # noqa: E402


def load(spec):
    f, lo, hi = spec, None, None
    m = re.match(r'^(.*)@([0-9a-fA-F]+)-([0-9a-fA-F]+)$', spec)
    if m:
        f, lo, hi = m.group(1), int(m.group(2), 16), int(m.group(3), 16)
    p = f if os.path.exists(f) else os.path.join(paths.WEGA_ROOT, f)
    a = SOut(open(p, 'rb').read())
    code = bytes(a.image[0:a.segs[0]['code']])
    lo, hi = lo or 0, hi or len(code)
    buf, pc, out = z8k.Buf(code, 0), lo, []
    while pc + 2 <= hi:
        i = z8k.decode(buf, pc, False)
        if i is None:
            out.append((pc, '.word %02x%02x' % (code[pc], code[pc + 1])))
            pc += 2
        else:
            out.append((pc, z8k.text(i)))
            pc = i.end
    return out


def pieces(ins):
    """[(start address, [masked text])] cut at every PLZ prologue"""
    res = []
    for k, (a, t) in enumerate(ins):
        if not res or (t.startswith('push\t@r15,r14') and k + 1 < len(ins) and ins[k + 1][1] == 'ld\tr14,r15'):
            res.append((a, []))
        res[-1][1].append(re.sub(r'(?<!\(#)%[0-9A-F]{4}\b(?!\(r14\))', 'A', t))
    return res


def main():
    a = sys.argv[1:]
    v = '-v' in a or '-a' in a
    n = None if '-a' in a else 12
    a = [x for x in a if x not in ('-v', '-a')]
    if len(a) != 2:
        sys.exit(__doc__)
    po, pn = pieces(load(a[0])), pieces(load(a[1]))
    ok = diff = miss = 0
    for k in range(max(len(po), len(pn))):
        if k >= len(po) or k >= len(pn):
            o = '%04x' % po[k][0] if k < len(po) else '-'
            n = '%04x' % pn[k][0] if k < len(pn) else '-'
            print('%3d %5s %5s MISSING' % (k, o, n))
            miss += 1
            continue
        (ao, to), (an, tn) = po[k], pn[k]
        if to == tn:
            print('%3d %04x %04x OK' % (k, ao, an))
            ok += 1
            continue
        d = [l for l in difflib.unified_diff(to, tn, lineterm='', n=0) if l[:1] in '+-' and l[:3] not in ('---', '+++')]
        print('%3d %04x %04x DIFF %d' % (k, ao, an, len(d)))
        diff += 1
        if v:
            for l in d[:n]:
                print('      ' + l)
    print('total %d: OK %d, DIFF %d, MISSING %d' % (max(len(po), len(pn)), ok, diff, miss))


if __name__ == '__main__':
    main()
