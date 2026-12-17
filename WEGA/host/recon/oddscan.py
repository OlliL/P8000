#!/usr/bin/env python3
"""oddscan.py - functions with a form that looks bent for the bytes (increment 171, step 2).

Usage: oddscan.py [-v] [-b] [PREFIX ...]     the functions without a base; -b: those with one too, then only what the base has not;
                                             -v: what was found; PREFIX: files of src that begin so

Looked for in the tokens of a function, without the branches of our own switches (OLD_*, SHIPPED, TRACE):
  label       a label no goto names                 into      a goto into a block from outside of it
  castcast    a cast of a cast                      if0       if (0), while (0)
  comma       a string and a constant: ("x", 1)     mask      & 0177777 (all bits of an int)
  self        x = x                                 unused    a local that is not used (nor declared in a function of the same name elsewhere)
  gotos       three goto or more                    back      a goto back to a label (a loop without for, while)
  note        S-ODD-FORM, or a word like odd, goto, unused, guess in the note of the findings
The first two lines are nearly always ours, the others can be the authors'. It finds only what is known: a strange order or a variable too many is not seen.
"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'tools'))
sys.path.insert(0, HERE)
import paths  # noqa: E402

SURE = ('label', 'into', 'castcast', 'if0', 'comma', 'mask', 'self')
TYPES = set('register unsigned int char long short struct union float double auto void FILE daddr_t caddr_t ushort uint off_t time_t dev_t ino_t '
            'TWORD OFFSZ NODE INT STRING CHAR L_INT REG POS BOOL bool CHARSTAR'.split())
WORD = re.compile(r'\bodd\b|goto|unused|not used|unreferenced|label|source form|cause not found|guess|if \(0\)|keeps? the|forced', re.I)
IDENT = re.compile(r'[A-Za-z_]\w*$')


def branch(tk):
    """without the branches of our switches"""
    out, st = [], []
    for x in tk:
        if x[0] == '#':
            m = re.match(r'#\s*(\w+)\s*(.*)', x)
            d, a = m.groups() if m else ('', '')
            if d in ('if', 'ifdef', 'ifndef'):
                own = re.search(r'\b(OLD_\w+|SHIPPED|TRACE)\b', a)
                neg = d == 'ifndef' or d == 'if' and a.lstrip().startswith('!')
                st.append([bool(own), neg if own else True])
                continue
            if d in ('else', 'elif') and st:
                if st[-1][0]:
                    st[-1][1] = not st[-1][1]
                continue
            if d == 'endif' and st:
                st.pop()
                continue
            continue
        if all(s[1] for s in st):
            out.append(x)
    return out


def scan(tk):
    """{kind: [what]} of the tokens of a function"""
    tk, r = branch(tk), {}

    def add(k, x):
        r.setdefault(k, []).append(x)
    if '{' not in tk:
        return r
    start = tk.index('{')
    t = tk[start:]
    chain, n, lab, go, decl, at = [], 0, {}, [], [], True
    i = 0
    while i < len(t):
        x = t[i]
        if x == '{':
            n += 1
            chain.append(n)
            j = i + 1                       # the declarations of the block
            while j < len(t) and t[j] in TYPES | {'extern', 'static'}:
                e = j
                while e < len(t) and t[e] not in (';', '{', '}'):
                    e += 1
                if e >= len(t) or t[e] != ';':
                    break
                s = t[j:e]
                if not {'extern', 'static'} & set(s) and '(' not in s:
                    skip = 0
                    for a, y in enumerate(s):
                        if y in ('struct', 'union'):
                            skip = 1
                        elif skip:
                            skip = 0
                        elif y == '=':
                            break
                        elif IDENT.match(y) and y not in TYPES and (a + 1 == len(s) or s[a + 1] in (',', '[', '=')) and s[a - 1] != '[':
                            decl.append(y)
                j = e + 1
        elif x == '}':
            if chain:
                chain.pop()
        elif x == 'goto' and i + 1 < len(t):
            go.append((t[i + 1], tuple(chain), i))
        elif i + 1 < len(t) and t[i + 1] == ':' and IDENT.match(x) and x != 'default' and t[i - 1] in (';', '{', '}', ':', ')', 'else'):
            b = i - 1
            while b >= 0 and t[b] not in (';', '{', '}', 'case', '?'):
                b -= 1
            if b < 0 or t[b] not in ('case', '?'):
                lab[x] = (tuple(chain), i)
        elif x == '(' and i + 3 < len(t) and t[i + 1] in ('if', 'while'):
            pass
        if x in ('if', 'while') and t[i + 1:i + 4] == ['(', '0', ')']:
            add('if0', x + ' (0)')
        if x[0] == '"' and i + 3 < len(t) and t[i + 1] == ',' and re.match(r'\d+$', t[i + 2]) and t[i + 3] == ')' and t[i - 1] == '(' and not IDENT.match(t[i - 2]):
            add('comma', x)
        if x == '&' and i + 1 < len(t) and t[i + 1] in ('0177777', '0xffff', '0xFFFF') and t[i - 1] in (')', ']') or x == '&' and t[i + 1:i + 2] == ['0177777']:
            add('mask', ' '.join(t[i - 1:i + 2]))
        if x == '=' and i > 1 and i + 2 < len(t) and t[i - 1] == t[i + 1] and t[i + 2] == ';' and t[i - 2] in (';', '{', '}', ')'):
            add('self', t[i - 1])
        i += 1
    s = ' '.join(t)
    c = r'\( (?:(?:unsigned|int|char|long|short|struct \w+|INT|daddr_t|caddr_t) ?)+(?:\* ?)*\) '
    for m in re.finditer(c + c, s):
        if not re.match(r'\( (unsigned )?long \) \( unsigned \)|\( int \) \( char \)', m.group(0)):      # the plain way to extend without and with the sign
            add('castcast', m.group(0).strip())
    for y in decl:
        if t.count(y) == 1:
            add('unused', y)
    used = {g[0] for g in go}
    for y in lab:
        if y not in used:
            add('label', y)
    for y, ch, p in go:
        if y in lab:
            if lab[y][0] != ch[:len(lab[y][0])]:
                add('into', y)
            if lab[y][1] < p:
                add('back', y)
    if len(go) > 2:
        add('gotos', str(len(go)))
    return r


def declares(tk, name):
    """the function has a declaration with this name: a type in front of it in the same statement"""
    for i, x in enumerate(tk):
        if x == name:
            j = i
            while j and tk[j - 1] not in (';', '{', '}', ')'):
                j -= 1
            if tk[j] in TYPES | {'struct', 'static'} and '=' not in tk[j:i]:
                return True
    return False


def main():
    import json
    import basecmp as B
    import baserec as R
    av = sys.argv[1:]
    v, withbase = '-v' in av, '-b' in av
    pre = [a if a.startswith('src/') else 'src/' + a for a in av if a[0] != '-']
    find, bases, genuine = R.findings(), json.load(open(R.BASES)), R.basetry_genuine()
    idx = B.load()
    out, tot = [], 0
    files = subprocess.run(['git', 'ls-files', 'src'], cwd=paths.REPO, capture_output=True, text=True, check=True).stdout.split()
    for f in files:                     # the sources bases.json does not name have no base (gopt, cas, plz, cc.c)
        if f.endswith(('.c', '.y')) or re.search(r'/mip/\w+\.2\.\d$', f):
            bases.setdefault(f, {})
    for f, b in sorted(bases.items()):
        p = os.path.join(paths.REPO, f)
        if f.startswith('src/lib/old') or genuine.match(f) or not os.path.exists(p) or pre and not any(f.startswith(a) for a in pre):
            continue
        fs = {fn: [x[0] for x in tk] for fn, tk in B.functions(p).items() if fn[0] != '('}
        none = b.get('none') or []
        progs = R.programs(find, f, list(fs)) or [q for q in (os.path.splitext(os.path.basename(f))[0], os.path.basename(os.path.dirname(f))) if q in find]
        if f.startswith(('src/lib/', 'src/uts/')):
            progs = [q for q in (f.split('/')[2], 'uts') if q in find and f.startswith('src/uts/') == (q == 'uts')]
        for fn, tk in fs.items():
            has = b.get('base') and fn not in none
            if has and not withbase:
                continue
            e = {}
            for q in progs:
                w = find[q]['functions'].get(fn, {})
                if w and (not w.get('file') or os.path.basename(w['file']) == os.path.basename(f)):
                    e = e or w
            r = scan(tk)
            if has:
                tree, path = b.get('other', {}).get(fn, b['base']).split(' ', 1)
                base = next((x[2] for x in idx.get(fn, []) if x[0] == tree and x[1] == path), None)
                if base is None:
                    continue
                if base == tk:
                    tot += 1
                    continue
                o = scan(base)
                r = {k: x for k, x in r.items() if k != 'gotos' and len(x) > len(o.get(k, []))}
            if 'unused' in r:               # the authors' own: a function of this name in any tree declares it too
                old = [branch([y[0] if isinstance(y, tuple) else y for y in x[2]]) for x in idx.get(fn, [])]
                r['unused'] = [y for y in r['unused'] if not any(declares(o, y) for o in old)]
                if not r['unused']:
                    del r['unused']
            if 'S-ODD-FORM' in e.get('symptoms', []) or not has and WORD.search(e.get('note', '')):
                r['note'] = [e.get('note', '')[:150].replace('\n', ' ')]
            tot += 1
            if r:
                out.append((f, fn, r, has))
    kinds = {}
    for f, fn, r, has in out:
        for k in r:
            kinds[k] = kinds.get(k, 0) + 1
        sure = [k for k in SURE if k in r]
        print('%s %s%s: %s' % (f[4:], fn, ' (base)' if has else '', ', '.join(k + ('=' + '|'.join(x) if v else '') for k, x in sorted(r.items(), key=lambda q: q[0] not in SURE)) + ('' if sure else '  ?')))
    print('%d functions looked at, %d found, %d of them with a sure sign; %s' % (tot, len(out), sum(any(k in r for k in SURE) for _, _, r, _ in out),
                                                                                 ', '.join('%s %d' % x for x in sorted(kinds.items(), key=lambda q: -q[1]))))


if __name__ == '__main__':
    main()
