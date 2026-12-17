#!/usr/bin/env python3
"""baserec.py - write down what basetry.py found and what was read (increment 171).

Usage: baserec.py check [PREFIX ...]      the files of bases.json against their base: functions that differ without an entry, entries
                                          where nothing differs; the groups with their functions
       baserec.py groups [-w]             the suspects by group and by the driver the Makefile compiles the source with today;
                                          -w: into the table of host/ODD_FORMS.md
       baserec.py VERDICTS FILE.c ...     the files of src as given to basetry.py; VERDICTS: a text file, one line each:
  (PROG also as DIR/STEM, sh/test, where the name alone stands for two files)
  PROG FUNC: REASON                       the places left of the function are real changes (wega)
  PROG *: REASON                          the same for every function of the program without a line of its own
  PROG nobase: -                          the base basetry.py found is another program of the same names
  PROG FUNC !GROUP | BASE | OURS | BYTES  a suspect (host/ODD_FORMS.md); FUNC is (FILE.c) for text outside of functions

PROG: the name of the program, or of the file without its suffix. Writes host/recon/bases.json (per source file the base, the
functions with another base, those without one) and the `deviations` in the findings.json of every program the function is in;
a program without findings.json gets one. Prints the functions that differ and have no line.
"""
import json
import os
import re
import subprocess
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


def findings():
    find = {}
    for p in sorted(os.listdir(COMP)):
        f = os.path.join(COMP, p, 'findings.json')
        if os.path.exists(f):
            d = json.load(open(f))
            if 'functions' in d:
                find[p] = d
    return find


def programs(find, f, own):
    """the programs whose findings.json has the functions of the file"""
    name, res = os.path.basename(f), []
    if '/cc/mip/' in f:                    # common.2.5, rdr.2.5 ...: included by the modules of these passes
        return [p for p in (('gopt',) if f.endswith('.2.4') else ('cparse', 'scparse', 'codgen', 'scodgen')) if p in find and any(k in find[p]['functions'] for k in own)]
    for p, d in find.items():
        if p.startswith('lib'):         # a library: only by its directory
            continue
        if p not in SRCDIR:
            c = os.path.join(COMP, p, 'progcfg.py')
            m = re.search(r"^SRCDIR\s*=\s*'([^']*)'", open(c).read(), re.M) if os.path.exists(c) else None
            SRCDIR[p] = os.path.normpath(m.group(1)) if m else None
        sd = SRCDIR[p]
        if sd and sd != 'src/cmd' and not os.path.normpath(f).startswith(sd + '/'):
            continue
        if os.path.dirname(f) != 'src/cmd' and os.path.exists(os.path.join(paths.REPO, 'src', 'cmd', p + '.c')):
            continue        # sh/test.c is not the program test
        fs = d['functions']
        has = [k for k in own if k in fs and os.path.basename(fs[k].get('file') or name) == name]
        # a name like main.c stands in many directories: without SRCDIR the directory must be named like the program
        if has and len(has) >= .5 * len(own) and any(os.path.basename(fs[k].get('file') or '') == name for k in has):
            res.append(p)
    return res


SRCDIR = {}


def basetry_genuine():
    import basetry
    return basetry.GENUINE


def drivers(f, seen={}):
    """the drivers the Makefile of a source calls for it (make -n), or None"""
    top, d = os.path.join(paths.REPO, 'src'), os.path.dirname(os.path.join(paths.REPO, f))
    name = os.path.basename(f)
    while not os.path.exists(os.path.join(d, 'Makefile')):
        d = os.path.dirname(d)
    one = d == os.path.join(top, 'cmd')         # the Makefile of all programs: only the object, not every directory
    for obj in ([name[:-1] + 'o'],) if one else ([], [name[:-1] + 'o']):    # not every program is in the first target
        key = (d, *obj)
        if key not in seen:
            seen[key] = subprocess.run(['make', '-C', d, '-n', '-B'] + obj, text=True, stdout=subprocess.PIPE,
                                       stderr=subprocess.DEVNULL).stdout
        res = re.findall(r'(?m)(?:^|[;&]\s*)(s?cc(?:v\w+)?)\s[^;\n]*-[cS]\s[^;\n]*?(?<![\w.])' + re.escape(name) + r'(?!\w)', seen[key])
        if res:
            break
    return ', '.join(sorted(set(res), key=lambda x: (x[0] == 's', x))) or None


BEGIN, END = '<!-- baserec.py groups: begin -->', '<!-- baserec.py groups: end -->'


def groups(write):
    import contextlib
    import io
    with contextlib.redirect_stdout(io.StringIO()):
        group = check([])
    res, total = [], {}
    for g, fs in group.items():
        by = {}
        for x in fs:
            f, fn = x.rsplit(' ', 1)
            path = f if f.startswith('src/') else 'src/cmd/' + f
            by.setdefault(drivers(path) or '?', []).append('%s %s' % (re.sub(r'^(src/lib/|src/)', '', f), fn))
        res.append((len(fs), g, by))
        for d, v in by.items():
            total[d] = total.get(d, 0) + len(v)
    out = ['| Group | Driver | Functions | Where |', '|---|---|---:|---|']
    for n, g, by in sorted(res, key=lambda x: (-x[0], x[1])):
        for i, (d, v) in enumerate(sorted(by.items(), key=lambda x: (-len(x[1]), x[0]))):
            files = {}
            for x in v:
                f, fn = x.rsplit(' ', 1)
                files.setdefault(f, []).append(fn)
            out.append('| %s | `%s` | %d | %s |' % ('%s (%d)' % (g, n) if not i else '', d, len(v),
                                                    '; '.join('%s %s' % (f, ', '.join(x)) for f, x in files.items())))
    out += ['', 'By driver: ' + ', '.join('`%s` %d' % x for x in sorted(total.items(), key=lambda x: (-x[1], x[0])))
            + '; together %d.' % sum(total.values())]
    if not write:
        return print('\n'.join(out))
    p = os.path.join(HERE, '..', 'ODD_FORMS.md')
    t = open(p).read()
    a, b = t.index(BEGIN) + len(BEGIN), t.index(END)
    open(p, 'w').write(t[:a] + '\n' + '\n'.join(out) + '\n' + t[b:])


def check(args):
    import basecmp as B
    idx, find = B.load(), findings()
    n, group, odd = {'equal': 0, 'wega': 0, 'no base': 0}, {}, 0
    for f, b in json.load(open(BASES)).items():
        if args and not any(f.startswith(a) for a in args):
            continue
        fs = {fn: tk for fn, tk in B.functions(os.path.join(paths.REPO, f)).items() if fn[0] != '('}
        if not b.get('base'):
            n['no base'] += len(fs)
            continue
        stem, up = os.path.splitext(os.path.basename(f))[0], os.path.basename(os.path.dirname(f))
        progs = programs(find, f, list(fs)) or [p for p in (stem, up) if p in find]
        if f.startswith(('src/lib/', 'src/uts/')):
            if basetry_genuine().match(f):
                n['developers'] = n.get('developers', 0) + len(fs)
                continue
            progs = [p for p in (f.split('/')[2], 'uts') if p in find and f.startswith('src/uts/') == (p == 'uts')]
        if stem in progs and os.path.dirname(f) == 'src/cmd':
            progs = [stem]
        for fn, tk in fs.items():
            tree, path = b.get('other', {}).get(fn, b['base']).split(' ', 1)
            same = [x[0] for x in tk] in [x[2] for x in idx.get(fn, []) if x[0] == tree and x[1] == path]
            dev = []
            for p in progs:
                v = find[p]['functions'].get(fn) or find[p]['functions'].get('ls' + fn, {})     # ls has its printf as lsprintf
                if v.get('file') and os.path.basename(v['file']) != os.path.basename(f) and '/cc/mip/' not in f:
                    continue
                dev = dev or v.get('deviations', [])
            n['equal'] += same
            if not same and not any(fn in find[p]['functions'] or 'ls' + fn in find[p]['functions'] for p in progs) and any(
                    'orig' in x for p in progs for x in find[p]['functions'].values()):
                n['ours'] = n.get('ours', 0) + 1        # a function of a switch or of SHIPPED: the original has none
                continue
            if same == bool(dev) and 'SHIPPED' not in ' '.join(x[0] for x in tk):
                odd += 1
                print('%s %s: %s (%s)' % (f, fn, 'equal to the base, but with an entry' if same else 'differs, no entry', ' '.join(progs)))
            if dev and not same:
                sus = {x['group'] for x in dev if x['verdict'] == 'suspect'}
                n['wega'] += not sus
                for g in sus:
                    group.setdefault(g, []).append('%s %s' % (f.replace('src/cmd/', ''), fn))
    print('%s; %d functions without a right entry' % (', '.join('%s %d' % x for x in n.items()), odd))
    for g, fs in sorted(group.items(), key=lambda x: -len(x[1])):
        print('  %-16s %3d  %s' % (g, len(fs), ', '.join(fs)))
    return group


def main():
    if sys.argv[1] == 'check':
        check(sys.argv[2:])
        return
    if sys.argv[1] == 'groups':
        return groups('-w' in sys.argv[2:])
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
    find = findings()
    cov, dirty, used = coverage(), set(), set()
    import basecmp as B
    idx, cache = B.load(), {}

    def tokens(f):
        if f not in cache:
            cache[f] = {k: [x[0] for x in v] for k, v in B.functions(os.path.join(paths.REPO, f)).items()}
        return cache[f]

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
        # places basetry.py passes over (a conditional of another build) make a function look equal
        for fn in list(rep['equal']) + [x[0] for x in rep['back'] if x[0] not in left and x[0] not in rep['equal']]:
            tree, path = rep.get('other', {}).get(fn, rep['base']).split(' ', 1)
            if fn[0] != '(' and tokens(f).get(fn) not in [x[2] for x in idx.get(fn, []) if x[0] == tree and x[1] == path]:
                if fn in rep['equal']:
                    rep['equal'].remove(fn)
                if 'SHIPPED' not in ' '.join(tokens(f).get(fn, [])):
                    left[fn] = 1
        own = [k for k in rep['equal'] + list(left) if k[0] != '(']
        area = f.split('/')[2] if f.startswith('src/lib/') else 'uts' if f.startswith('src/uts/') else None
        if area and area not in find and rep.get('base'):
            j = os.path.join(COMP, area, 'findings.json')
            d = json.load(open(j)) if os.path.exists(j) else {'schema': 'functions: name -> file, status; only those that differ from the base (increment 171).',
                                                              'compiler': {'libc': 'ccvl, sccvl', 'uts': 'scc'}.get(area, '?'), 'binary': area}
            d['functions'] = {}
            find[area] = d
        progs = programs(find, f, own)
        if area:
            progs = [area]
        if len(progs) > 1 and stem in progs and os.path.dirname(f) == 'src/cmd':
            progs = [stem]
        if not progs and stem in find:
            progs = [stem]
        if not rep.get('base') or (stem, 'nobase') in lines:
            used.add((stem, 'nobase'))
            bases[f] = {'base': None}
            continue
        up = os.path.basename(os.path.dirname(f))
        if not progs and left and up != 'cmd':       # a program of several files without findings.json, or none that names the file
            progs = [x for x in (stem, up) if x in find][:1]
            stem2 = stem if stem in cov else up
        else:
            stem2 = stem
        if not progs and left and stem2 in cov:
            stem, old = stem2, stem
            b, c = cov[stem]
            find[stem] = {'schema': 'functions: name -> file, status; only those that differ from the base (increment 171).', 'compiler': c, 'binary': b, 'functions': {}}
            progs = [stem]
            stem = old
        for fn, n in left.items():
            who = [up + '/' + stem, stem] + progs
            key = [k for k in ((p, fn) for p in who) if k in lines] or [k for k in ((p, '*') for p in who) if k in lines]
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
                    if len(progs) > 1 and fn[0] != '(' and len(fs) and any('orig' in x for x in fs.values()):
                        continue        # this program does not have the function
                    v = fs[fn] = {'file': f.split('/', 3)[3] if area else name, 'status': 'exact'}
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
    rest = sorted(set(lines) - used)
    if rest:
        print('%d lines not used: %s' % (len(rest), ', '.join('%s %s' % k for k in rest[:8])))
    print('%d files, %d programs written' % (len(sys.argv) - 2, len(dirty)))


if __name__ == '__main__':
    main()
