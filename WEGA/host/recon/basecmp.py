#!/usr/bin/env python3
"""basecmp.py - the base of our sources (increment 171, 1.1): every function of a program against the function of the same name in
all sources at hand, without comments and layout.

Usage: basecmp.py index                    read the candidate trees again (else the index of the last time, RECON_TMP/basecmp.pkl)
       basecmp.py rank NAME|DIR|FILE ...   the directories that fit best as a whole, then per function the best candidates
       basecmp.py rank -a NAME             all functions (else only those where the base of the program is not among the best)
       basecmp.py diff NAME FUNC [TREE]    the differences of one function to its best candidate (or the best one of TREE);
                                           FUNC `all`: of every function that is not equal
       basecmp.py check [PREFIX ...]       the files of bases.json (baserec.py) against their base: functions that differ without an
                                           entry in the "deviations" of a findings.json, entries where nothing differs; the groups
       basecmp.py merge OURS BASE          our file with the comments and the layout of BASE wherever the code is the same, to stdout;
                                           the tokens stay ours (checked); comments of ours that go are listed on stderr

The distance: tokens deleted plus tokens inserted. Text outside of functions counts as a function `(FILE)`. Trees in the order of
the owner for a tie (System III, V7, BSD, Plexus, System V; of BSD the oldest first). A small distance to the source ours was
copied from says nothing about the original: what counts are the places where the candidates differ and the bytes decide.
"""
import difflib
import json
import os
import pickle
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'tools'))
import paths  # noqa: E402

T, U = os.path.join(paths.P8000, 'tmp'), paths.UNIX_ARCHIVE
TREES = [('sys3', T + '/sys3')] + [(n, os.path.join(U, n)) for n in (
    'V7', 'V7addenda', 'V6', 'PWB1', '32V', 'V7M', '1BSD', '2BSD', '3BSD', '4BSD', '4.1cBSD', '2.9BSD', '4.2BSD', 'AUSAM', 'SRI-NOSC')] + [
    ('plexus', T + '/plexus'), ('zeus321', T + '/zeus321_root/usr/src'), ('sysv-pdp11', T + '/sysv/sysv-pdp11_usr'),
    ('sysvr2-vax', T + '/sysv/sysvr2-vax')]
ORDER = {n: i for i, (n, _) in enumerate(TREES)}
INDEX = os.path.join(paths.RECON_TMP, 'basecmp.pkl')
TOKEN = re.compile(r'"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'|[A-Za-z_]\w*|\d[\w.]*|<<=|>>=|[-+*/%&|^=!<>]=|&&|\|\||<<|>>|->|\+\+|--|\S')
KEYWORDS = {'if', 'while', 'for', 'switch', 'return', 'sizeof', 'defined'}


def tokens(text):
    """[(token, line)] without comments; a preprocessor line is one token"""
    text = re.sub(r'"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'|/\*.*?\*/',
                  lambda m: m.group(0) if m.group(0)[0] != '/' else ' ' + '\n' * m.group(0).count('\n'), text, flags=re.S)
    out = []
    for n, line in enumerate(text.split('\n'), 1):
        if line.startswith('#'):
            out.append((re.sub(r'\s+', ' ', line.replace('# ', '#')).strip(), n))
        else:
            out += [(t, n) for t in TOKEN.findall(line)]
    return out


def functions(path):
    """{name: [(token, line)]}; what is outside of functions under (FILE)"""
    with open(path, encoding='latin1') as f:
        return split(tokens(f.read()), os.path.basename(path))


def split(tk, file):
    """the tokens (tuples, the token first) by function"""
    res, rest, i, n = {}, [], 0, len(tk)
    while i < n:
        t = tk[i][0]
        if t == '{':       # a block at file level that is no function: an initialiser, a structure, the action of a rule
            j = close(tk, i)
            rest += tk[i:j]
            i = j
            continue
        if re.match(r'[A-Za-z_]\w*$', t) and t not in KEYWORDS and i + 1 < n and tk[i + 1][0] == '(':
            j, depth = i + 1, 0
            while j < n:
                depth += (tk[j][0] == '(') - (tk[j][0] == ')')
                j += 1
                if not depth:
                    break
            k = j           # the declarations of the parameters
            while k < n and tk[k][0] not in ('{', '=', '}') and not (tk[k][0] == ';' and k == j) and tk[k][0] != '(' and k - j < 200:
                k += 1
            plain = all(x[0] == ')' or x[0] == '(' or x[0] == ',' or x[0][0].isalpha() or x[0][0] == '_' for x in tk[i + 1:j])
            if k < n and tk[k][0] == '{' and plain and (k == j or tk[k - 1][0] == ';' or tk[k - 1][0].startswith('#')):
                e = close(tk, k)
                b = i       # the type in front of the name
                while b > 0 and rest and tk[b - 1][0] not in (';', '}') and tk[b - 1][0][0] not in '#%' and tk[b - 1] == rest[-1]:
                    b -= 1
                    rest.pop()
                res[t] = tk[b:e]
                i = e
                continue
        rest.append(tk[i])
        i += 1
    res['(%s)' % file] = unmarked(rest)
    return res


def unmarked(rest):
    """without the lines of a version control: static char sccsid[] = "@(#)..."; """
    out, stmt = [], []
    for x in rest:
        stmt.append(x)
        if x[0] == ';' or x[0][0] == '#':
            if not any(re.match(r'"(@\(#\)|@\[\$\]|\$Header|\$Id)', y[0]) for y in stmt) and stmt[0][0] not in ('#ifndef lint',):
                out += stmt
            stmt = []
    return out + stmt


def close(tk, i):
    """behind the brace that closes tk[i]; the two halves of an #ifdef are counted once"""
    depth, stack = 0, []
    while i < len(tk):
        t = tk[i][0]
        if t.startswith('#if'):
            stack.append(depth)
        elif t.startswith('#else') and stack:
            depth = stack[-1]
        elif t.startswith('#endif') and stack:
            stack.pop()
        depth += (t == '{') - (t == '}')
        i += 1
        if not depth:
            return i
    return i


def build():
    idx = {}
    for name, root in TREES:
        cnt = 0
        for dp, dirs, files in os.walk(root):
            for f in files:
                if not re.search(r'\.[cylh]$', f):
                    continue
                p = os.path.join(dp, f)
                try:
                    fs = functions(p)
                except OSError:
                    continue
                cnt += 1
                for fn, tk in fs.items():
                    idx.setdefault(fn, []).append((name, os.path.relpath(p, root), [x[0] for x in tk]))
        print(name, cnt, 'files', file=sys.stderr)
    os.makedirs(os.path.dirname(INDEX), exist_ok=True)
    with open(INDEX, 'wb') as f:
        pickle.dump(idx, f)
    return idx


def load():
    return pickle.load(open(INDEX, 'rb')) if os.path.exists(INDEX) else build()


def ours(arg):
    if not os.path.exists(arg):
        os.environ['RECON_PROG'] = arg
        import progcfg
        cfg = progcfg.load()
        d = os.path.join(paths.REPO, cfg.SRCDIR)
        arg = d if os.path.basename(os.path.normpath(d)) != 'cmd' else os.path.join(d, arg + '.c')
    fs = [arg]
    if os.path.isdir(arg):
        fs = [os.path.join(arg, f) for f in subprocess.run(['git', '-C', arg, 'ls-files', '.'], stdout=subprocess.PIPE, universal_newlines=True).stdout.split()]
    res = {}
    for f in fs:
        if re.search(r'\.[cylh]$', f):
            res.update(functions(f))
    return res


def distance(a, b, limit=10**9):
    if a == b:
        return 0
    m = difflib.SequenceMatcher(None, a, b, autojunk=False)
    if len(a) + len(b) - m.quick_ratio() * (len(a) + len(b)) > limit:
        return None
    return len(a) + len(b) - 2 * sum(x.size for x in m.get_matching_blocks())


def ranked(tk, cands):
    a, res, best = [x[0] for x in tk], [], 10**9
    seen = {}
    for tree, p, b in sorted(cands, key=lambda c: abs(len(c[2]) - len(a))):
        key = tuple(b)
        if key not in seen:
            seen[key] = distance(a, b, max(best * 2, 60))
        d = seen[key]
        if d is not None:
            best = min(best, d)
            res.append((d, ORDER[tree], tree, p))
    return sorted(res)


def rank(args):
    every = '-a' in args
    idx = load()
    for arg in [a for a in args if a != '-a']:
        src = ours(arg)
        res = {fn: ranked(tk, idx.get(fn, [])) for fn, tk in src.items()}
        dirs = {}
        for fn, r in res.items():
            for d, o, tree, p in r:
                k = (o, tree, os.path.dirname(p))
                dirs.setdefault(k, {})
                dirs[k][fn] = min(d, dirs[k].get(fn, 10**9))
        total = {k: sum(min(v.get(fn, 10**9), len(tk)) for fn, tk in src.items()) for k, v in dirs.items()}
        size = sum(len(t) for t in src.values())
        top = sorted(total, key=lambda k: (total[k], k))[:6]
        print('== %s: %d functions, %d tokens' % (arg, len(src), size))
        for k in top:
            print('  %6d  %s %s (%d functions)' % (total[k], k[1], k[2], len(dirs[k])))
        base = top[0] if top else None
        for fn, tk in src.items():
            r = res[fn]
            mine = dirs[base].get(fn) if base else None
            if not r:
                print('  %-14s %5d tokens: no candidate' % (fn, len(tk)))
                continue
            if not every and mine == r[0][0]:
                continue
            first, out = r[0][0], []
            for d, o, tree, p in r:
                if d == first and tree not in [x.split(':')[0] for x in out]:
                    out.append(tree + ':' + p)
            print('  %-14s %5d tokens: %d %s | base: %s' % (fn, len(tk), first, ' '.join(out[:3]) + (' +%d' % (len(out) - 3) if len(out) > 3 else ''), mine))


def show(args):
    idx, src = load(), ours(args[0])
    for fn in (list(src) if args[1] == 'all' else [args[1]]):
        tk = src[fn]
        cands = [c for c in idx.get(fn, []) if len(args) < 3 or c[0] == args[2]]
        r = ranked(tk, cands)
        if not r:
            print('== %s: no candidate, %d tokens' % (fn, len(tk)))
            continue
        d, _, tree, p = r[0]
        if args[1] == 'all' and not d:
            continue
        b = [c for c in cands if c[0] == tree and c[1] == p][0][2]
        a = [x[0] for x in tk]
        print('== %s %d of %d tokens: %s %s' % (fn, d, len(tk), tree, p))
        for op, i, j, k, l in difflib.SequenceMatcher(None, b, a, autojunk=False).get_opcodes():
            if op != 'equal':
                print('  line %d: base [%s] ours [%s]' % (tk[min(k, len(tk) - 1)][1], ' '.join(b[i:j]), ' '.join(a[k:l])))


def check(args):
    idx, comp = load(), os.path.join(paths.REPO, 'compare')
    bases = json.load(open(os.path.join(HERE, 'bases.json')))
    devs = {}
    for p in os.listdir(comp):
        f = os.path.join(comp, p, 'findings.json')
        for fn, v in (json.load(open(f)).get('functions', {}) if os.path.exists(f) else {}).items():
            if v.get('deviations'):
                devs.setdefault((os.path.basename(v.get('file') or p + '.c'), fn), []).append((p, v['deviations']))
    n = {'equal': 0, 'wega': 0, 'no base': 0}
    group, odd = {}, 0
    for f, b in bases.items():
        if args and not any(f.startswith(a) for a in args):
            continue
        name = os.path.basename(f)
        for fn, tk in functions(os.path.join(paths.REPO, f)).items():
            if fn[0] == '(':
                continue
            if not b.get('base'):
                n['no base'] += 1
                continue
            tree, path = b.get('other', {}).get(fn, b['base']).split(' ', 1)
            same = [x[0] for x in tk] in [x[2] for x in idx.get(fn, []) if x[0] == tree and x[1] == path]
            dev = devs.get((name, fn)) or devs.get((name, 'ls' + fn), [])     # ls has its printf under the name lsprintf
            n['equal'] += same
            if same == bool(dev) and 'SHIPPED' not in ' '.join(x[0] for x in tk):
                odd += 1
                print('%s %s: %s' % (f, fn, 'equal to the base, but with an entry' if same else 'differs, no entry'))
            if dev and not same:
                sus = {x['group'] for x in dev[0][1] if x['verdict'] == 'suspect'}
                n['wega'] += not sus
                for g in sus:
                    group.setdefault(g, []).append('%s %s' % (name, fn))
    print('%d files: %s; %d functions without a right entry' % (len(bases), ', '.join('%s %d' % x for x in n.items()), odd))
    for g, fs in sorted(group.items(), key=lambda x: -len(x[1])):
        print('  %-16s %3d  %s' % (g, len(fs), ', '.join(fs)))


RAW = re.compile(r'(?P<ws>\s+)|(?P<com>/\*.*?\*/)|(?P<str>"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\')|(?P<tok>[A-Za-z_]\w*|\d[\w.]*|<<=|>>=|[-+*/%&|^=!<>]=|&&|\|\||<<|>>|->|\+\+|--|.)', re.S)
PRE = re.compile(r'#(?:\\\n|/\*.*?\*/|[^\n])*', re.S)


def raw(text):
    """[(token, text of the token, what stands in front of it)], the rest behind the last one"""
    out, i, pre = [], 0, ''
    while i < len(text):
        if text[i] == '#' and (i == 0 or text[i - 1] == '\n'):
            m = PRE.match(text, i)
            key = re.sub(r'\s+', ' ', re.sub(r'/\*.*?\*/', ' ', m.group(0), flags=re.S)).strip().replace('# ', '#')
            out.append((key, m.group(0), pre))
            pre = ''
        else:
            m = RAW.match(text, i)
            if m.lastgroup in ('ws', 'com'):
                pre += m.group(0)
            else:
                out.append((m.group(0), m.group(0), pre))
                pre = ''
        i = m.end()
    return out, pre


RUN = 12     # tokens


def indent(pre):
    """the column of the token when it starts a line, else None"""
    return len(re.sub(r'/\*.*?\*/', '', pre, flags=re.S).rsplit('\n', 1)[1].expandtabs(8)) if '\n' in pre else None


def tail(pre):
    """the part of the space that belongs to the line before: a comment behind the code"""
    m = re.match(r'[ \t]*/\*[^\n]*?\*/(?=[ \t]*\n)', pre)
    return m.group(0) if m else ''


def merge(args):
    (a, enda), (b, endb) = [raw(open(f, encoding='latin1').read()) for f in args]
    out, lost, missing = [], [], []
    ops = difflib.SequenceMatcher(None, [x[0] for x in b], [x[0] for x in a], autojunk=False).get_opcodes()
    changed = False
    for op, i, j, k, l in ops:
        if op == 'equal':
            for n in range(j - i):
                pa, pb = a[k + n][2], b[i + n][2]
                # a short equal run between changes is chance; a line of another depth keeps our layout
                take = j - i >= RUN and indent(pa) == indent(pb) and not (n == 0 and changed and '/*' not in pb)
                # a comment behind the code of a line stays when the line is another one, a comment of ours where the base has none
                if take and '/*' in pb.split('\n')[0]:
                    m = n
                    while m > 0 and '\n' not in b[i + m - 1][2]:
                        m -= 1
                    take = m > 0
                if take and '/*' in pa and '/*' not in pb:
                    take = False
                pre = pb if take else pa
                if take and n == 0 and changed and not pb.startswith('\n') and '\n' in pa:
                    pre = '\n' + pb.lstrip(' \t')
                if '/*' in pa and take and pa.split() != pb.split():
                    lost += [(c, pb) for c in re.findall(r'/\*.*?\*/', pa, re.S) if c not in pb]
                if '/*' in pb and not take:
                    missing += re.findall(r'/\*.*?\*/', pb, re.S)
                out.append(pre + (b[i + n][1] if take else a[k + n][1]))
            changed = False
        else:
            out += [x[2] + x[1] for x in a[k:l]]
            changed = True
    text = ''.join(out) + (enda if changed else endb)
    if [x[0] for x in raw(text)[0]] != [x[0] for x in a]:
        sys.exit('merge: the tokens changed')
    sys.stdout.buffer.write(text.encode('latin1'))
    for c, new in lost:
        print('comment of ours: %s\n  now: %s' % (' '.join(c.split())[:150], ' '.join(new.split())[:150]), file=sys.stderr)
    for c in missing:
        print('comment of the base not taken:', ' '.join(c.split())[:150], file=sys.stderr)


if __name__ == '__main__':
    if len(sys.argv) < 2 or sys.argv[1] not in ('index', 'rank', 'diff', 'merge', 'check'):
        sys.exit(__doc__)
    {'index': lambda a: build(), 'rank': rank, 'diff': show, 'merge': merge, 'check': check}[sys.argv[1]](sys.argv[2:])
