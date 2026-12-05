#!/usr/bin/env python3
"""seglstcmp.py - masked comparison per function of a segmented program with ONE code segment (yacc), on the listings
of host/tools/sdis.py -l (segcmp.py needs progcfg CODESEGS and named findings).

Usage: seglstcmp.py ORIG.lst NEW.lst NEW.nm FINDINGS.json [-v FUNC]

  ORIG.lst, NEW.lst  `sdis.py -l` of the original and of our stripped build; only the code segment is read (the listing
                     goes on with the data segment under the same addresses: they must not be mixed)
  NEW.nm             `nm -n` of our unstripped build (guest nm), the text symbols (" T ")
  FINDINGS.json      the function starts of the original (own_table_seg2.py: proven and candidate starts, "SEG:OFFSET")

Each of our functions up to _fopen (the first libc member) is matched to the nearest candidate start of the original
whose first 6 masked instructions are the same; then the function is compared masked (hex operands of 3+ digits,
labels, segment prefixes). Prints the number of functions and the ones that differ (instructions); -v FUNC prints
the differing blocks of FUNC. Writes NEW.lst.map.json (name -> original start). Used 2026-12-05 for yacc.
"""
import re, json, sys, difflib


def lst(p):
    d = {}
    seen = 0
    for l in open(p, encoding='latin-1'):
        if 'segment table entry' in l:
            seen += 1
            if seen > 1:
                break
        m = re.match(r'^([0-9a-f]{4}) [0-9a-f ]+\t(.*)$', l.rstrip('\n'))
        if m:
            d[int(m.group(1), 16)] = re.sub(r'%[0-9A-F]{3,8}', 'X', re.sub(r'L0t_[0-9a-f]+', 'L',
                                            re.sub(r'<<\d+>>', '', m.group(2))))
    return d


def main(argv):
    if len(argv) < 5:
        sys.exit(__doc__)
    o = lst(argv[1]); n = lst(argv[2])
    oa = sorted(o); na = sorted(n)
    oi = {a: i for i, a in enumerate(oa)}
    F = json.load(open(argv[4]))
    cands = sorted(int(v['orig'].split(':')[-1], 16) for v in F['functions'].values())
    syms = [(int(l.split()[0].split(':')[-1], 16), l.split()[2].lstrip('_')) for l in open(argv[3]) if ' T ' in l]
    lim = [a for a, s in syms if s == 'fopen'][0]
    show = argv[6] if len(argv) > 6 and argv[5] == '-v' else None
    res = []; mp = {}
    for i, (a, s) in enumerate(syms):
        if a >= lim:
            break
        end = syms[i + 1][0]
        ns = [n[x] for x in na if a <= x < end]
        best = None
        for c in sorted(cands, key=lambda c: abs(c - a)):
            if abs(c - a) > 0x800:
                break
            if c in oi and [o[x] for x in oa[oi[c]:oi[c] + 6]] == ns[:6]:
                best = c
                break
        if best is None:
            res.append((s, 'nomap'))
            continue
        mp[s] = best
        os_ = [o[x] for x in oa[oi[best]:oi[best] + len(ns)]]
        ops = difflib.SequenceMatcher(None, os_, ns, autojunk=False).get_opcodes()
        res.append((s, sum(max(i2 - i1, j2 - j1) for t, i1, i2, j1, j2 in ops if t != 'equal')))
        if s == show:
            for t, i1, i2, j1, j2 in ops:
                if t != 'equal':
                    print(t, os_[i1:i2], '|', ns[j1:j2])
    bad = [r for r in res if r[1] != 0]
    print(len(res), 'own functions,', len(res) - len(bad), 'masked equal;', bad)
    json.dump(mp, open(argv[2] + '.map.json', 'w'))


if __name__ == '__main__':
    main(sys.argv)
