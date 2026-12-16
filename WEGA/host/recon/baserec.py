#!/usr/bin/env python3
"""baserec.py - write down what basetry.py found and what was read (increment 171).

Usage: baserec.py VERDICTS FILE.c ...     the files of src as given to basetry.py; VERDICTS: a text file, one line each:
  PROG FUNC: REASON                       the places left of the function are real changes (wega)
  PROG *: REASON                          the same for every function of the program without a line of its own
  PROG FUNC !GROUP | BASE | OURS | BYTES  a suspect (host/ODD_FORMS.md); FUNC is (FILE.c) for text outside of functions

PROG: the name of the program, or of the file without its suffix. Writes host/recon/bases.json (per source file the base, the
functions with another base, those without one) and the `deviations` in the findings.json of every program the function is in;
a program without findings.json gets one. Prints the functions that differ and have no line.
"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'tools'))
import paths  # noqa: E402

BASES = os.path.join(HERE, 'bases.json')
COMP = os.path.join(paths.REPO, 'compare')


def coverage():
    """{name of the program: (file in the root, compiler)}"""
    res, d = {}, ''
    for line in open(os.path.join(paths.REPO, 'src', 'COVERAGE.md')):
        m = re.match(r'## (.*)', line)
        if m:
            d = '' if m.group(1) == 'root' else m.group(1)
        c = [x.strip().strip('`') for x in line.split('|')]
        if len(c) > 6 and c[4] in ('exact', 'partial'):
            res.setdefault(c[1].split('/')[-1], ('/' + (c[1] if c[1].startswith(d) else os.path.join(d, c[1])), c[5]))
    return res


def main():
    lines = {}
    for line in open(sys.argv[1]):
        line = line.rstrip('\n')
        if not line.strip():
            continue
        prog, rest = line.split(' ', 1)
        m = re.match(r'(\S+) !(G-[A-Z0-9-]+) \| (.*) \| (.*) \| (.*)$', rest)
        if m:
            x = {'base': m.group(3), 'ours': m.group(4), 'verdict': 'suspect', 'bytes': m.group(5), 'group': m.group(2)}
            lines.setdefault((prog, m.group(1)), []).append(x)
        else:
            fn, reason = rest.split(': ', 1)
            lines.setdefault((prog, fn), []).insert(0, {'verdict': 'wega', 'reason': reason})
    bases = json.load(open(BASES)) if os.path.exists(BASES) else {}
    find = {}
    for p in os.listdir(COMP):
        f = os.path.join(COMP, p, 'findings.json')
        if os.path.exists(f):
            d = json.load(open(f))
            if 'functions' in d:
                find[p] = d
    cov, dirty, used = coverage(), set(), set()
    for f in sys.argv[2:]:
        rep = json.load(open(os.path.join(paths.RECON_TMP, 'basetry', 'report', f.replace('/', '_') + '.json')))
        name, stem = os.path.basename(f), os.path.splitext(os.path.basename(f))[0]
        bases[f] = {'base': rep.get('base')}
        for k in ('other', 'none'):
            if rep.get(k):
                bases[f][k] = rep[k]
        if not rep.get('base'):
            bases[f].pop('none', None)
            continue
        left = {}
        for x in rep['left']:
            left[x[0]] = left.get(x[0], 0) + 1
        for fn in rep['none']:
            left.setdefault(fn, 0)
        # the programs the file belongs to
        own = [k for k in rep['equal'] + list(left) if k[0] != '(']
        has = lambda d, k: k in d['functions'] and os.path.basename(d['functions'][k].get('file') or name) == name
        progs = [p for p, d in find.items() if any(os.path.basename(v.get('file') or '') == name for v in d['functions'].values())
                 and own and sum(has(d, k) for k in own) >= .7 * len(own)]
        if len(progs) > 1 and stem in progs and os.path.dirname(f) == 'src/cmd':
            progs = [stem]
        if not progs and stem in find:
            progs = [stem]
        if not progs and os.path.dirname(f) == 'src/cmd' and left:
            b, c = cov.get(stem, ('?', '?'))
            find[stem] = {'schema': 'functions: name -> file, status; only those that differ from the base (increment 171).', 'compiler': c, 'binary': b, 'functions': {}}
            progs = [stem]
        for fn, n in left.items():
            key = [k for k in ((p, fn) for p in [stem] + progs) if k in lines] or [k for k in ((p, '*') for p in [stem] + progs) if k in lines]
            if key:
                used.add(key[0])
                dev = [dict(x) for x in lines[key[0]]]
            elif any(find[p]['functions'].get(fn, {}).get('deviations') for p in progs):
                continue        # written before
            elif fn in rep['none']:
                dev = [{'verdict': 'wega', 'reason': 'not in the base'}]
            else:
                if fn[0] != '(':
                    print('no line: %s %s (%s)' % (stem, fn, ' '.join(progs)))
                continue
            for p in progs:
                fs = find[p]['functions']
                v = fs.get(fn)
                if v is None:
                    if fn[0] != '(' and len(fs) and any('orig' in x for x in fs.values()):
                        continue        # this program does not have the function
                    v = fs[fn] = {'file': name, 'status': 'exact'}
                v['deviations'] = dev
                dirty.add(p)
        for fn in rep['equal']:
            for p in progs:
                if find[p]['functions'].get(fn, {}).pop('deviations', None):
                    dirty.add(p)
        if not progs and left:
            print('no program: %s' % f)
    for p in dirty:
        os.makedirs(os.path.join(COMP, p), exist_ok=True)
        with open(os.path.join(COMP, p, 'findings.json'), 'w') as h:
            json.dump(find[p], h, indent=1)
            h.write('\n')
    with open(BASES, 'w') as h:
        json.dump(dict(sorted(bases.items())), h, indent=1)
        h.write('\n')
    for k in sorted(set(lines) - used):
        print('line not used: %s %s' % k)
    print('%d files, %d programs written' % (len(sys.argv) - 2, len(dirty)))


if __name__ == '__main__':
    main()
