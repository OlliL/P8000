#!/usr/bin/env python3
"""basetry.py - put the forms of the base back, place by place, and keep those that do not change the object (increment 171, 1.2).

Usage: basetry.py [-n] [-j N] [-b TREE:PATH] FILE.c ...      files of src (path from WEGA/)
  -n   report only, the files stay as they are
  -m   without the comments and the layout of the base
  -M   a file with lines FILE TREE:PATH, the bases of several files
  -b   the base of the (one) file, in place of the search
Give all files of a directory together: files that fit several trees then take the base of the others.

For each file: the base (basecmp.py: the file of the trees that fits best; a function that fits better elsewhere has that base),
then every place where a function or the text between the functions differs is replaced by the text of the base: all places of a
function together, then one after the other. Each variant is compiled by the rules of the Makefile in a copy of src/cmd; when all
objects made from the file are byte-identical and there is no new warning the base stays. Places inside of #ifdef SHIPPED are left alone, so is the SCCS line.
Then comments and layout of the base (basecmp.py merge), checked by the objects again.
Output: per file the base, the places put back, and the places left, which have to be read: RECON_TMP/basetry/report/FILE.json.
"""
import difflib
import json
import multiprocessing
import os
import re
import shlex
import shutil
import signal
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import basecmp as B  # noqa: E402
import paths  # noqa: E402

WORK = os.path.join(paths.RECON_TMP, 'basetry')
ROOT = dict(B.TREES)
IDX = None


def rd(f):
    with open(f, encoding='latin1', newline='') as h:
        return h.read()


def wr(f, t):
    with open(f, 'w', encoding='latin1', newline='') as h:
        h.write(t)


class Box:
    """a copy of src/cmd, src/lib and src/uts in which objects are made"""
    def __init__(self, n):
        self.src = os.path.join(WORK, str(n), 'src')
        os.makedirs(self.src, exist_ok=True)
        for d in ('lib', 'uts'):
            if os.path.islink(os.path.join(self.src, d)):
                os.remove(os.path.join(self.src, d))
        for d in ('head', 'man'):
            if not os.path.islink(os.path.join(self.src, d)):
                os.symlink(os.path.join(paths.REPO, 'src', d), os.path.join(self.src, d))
        fs = subprocess.run(['git', 'ls-files', 'src/cmd', 'src/lib', 'src/uts'], cwd=paths.REPO, stdout=subprocess.PIPE, universal_newlines=True).stdout.split('\n')
        for f in fs:
            a, b = os.path.join(paths.REPO, f), os.path.join(self.src, '..', f)
            if f and os.path.isfile(a) and not (os.path.exists(b) and rb(a) == rb(b)):
                os.makedirs(os.path.dirname(b), exist_ok=True)
                shutil.copy(a, b)
        self.subs = {}
        self.env = dict(os.environ, RUN='wrun', PATH=paths.WBIN + ':' + os.environ['PATH'])

    def objects(self, f):
        """the objects the Makefile makes from the file"""
        d, b = os.path.split(os.path.normpath(os.path.join(self.src, '..', f)))
        while not os.path.exists(os.path.join(d, 'Makefile')):
            b = os.path.join(os.path.basename(d), b)
            d = os.path.dirname(d)
        if f.startswith('src/lib/'):
            return d, b, [re.sub(r'\.\w$', '.o', os.path.basename(f))]
        db = subprocess.run(['make', '-pnq', 'all'], cwd=d, env=self.env, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, encoding='latin1').stdout
        rules = {}
        for line in db.split('\n'):
            m = re.match(r'([^\s#:=][^:=]*):(?!=)\s*([^=]*)$', line)
            if m:
                for t in m.group(1).split():
                    rules.setdefault(t, set()).update(m.group(2).split())
        todo, seen, res = [b], {b}, []
        while todo:
            x = todo.pop()
            new = [t for t, p in rules.items() if x in p and t not in seen and re.search(r'\.[ocshy]$|\.def$', t)]
            if re.search(r'\.[cyls]$', x) and not new:
                o = re.sub(r'\.\w$', '.o', x)
                new = [t for t in (o, os.path.basename(o)) if t in rules and t not in seen][:1] or ([o] if o not in seen and '/' not in o else [])
            for t in new:
                seen.add(t)
                (res if t.endswith('.o') else todo).append(t)
        return d, b, sorted(set(res))

    def shipargs(self, d):
        """the arguments of `make shipped` (src/cmd/Makefile) for the directory, as a text for the shell"""
        mk = rd(os.path.join(self.src, 'cmd', 'Makefile')).replace('\\\n', '\n')
        flags = re.search(r'^SHIPFLAGS = (.*)$', mk, re.M).group(1)
        args = re.search(r'^SHIPCC = (.*)$', mk, re.M).group(1)
        rel = os.path.relpath(d, os.path.join(self.src, 'cmd'))
        x = 'LIBC=/lib/libc.a' if rel == '.' else ''
        for m in re.finditer(r'^\t\t([\w/|.]+)\) X=(.*) ;;', mk, re.M):
            if rel in m.group(1).split('|') or rel.split('/')[0] in m.group(1).split('|') and not x:
                x = m.group(2).strip()[1:-1].replace('\\"', '"')
        return (args + ' ' + x).replace('$(SHIPFLAGS)', flags)

    PASS = {'cc/cparse': '-DSEG', 'cc/codgen': '-DSEG', 'cc/popt': '-DSPOPT'}

    def passes(self, d, objs):
        """the passes of cc are built twice in build/nonseg and build/seg; the old versions differ only in the conditionals, which stay"""
        res = []
        seg = self.PASS[os.path.relpath(d, os.path.join(self.src, 'cmd'))]
        for b, flags in (('nonseg', ''), ('seg', 'CFLAGS="-O -I../../../../../head/oldv7 %s"' % seg)):
            o = os.path.join(d, 'build', b)
            os.makedirs(o, exist_ok=True)
            for x in objs:
                if os.path.exists(os.path.join(o, x)):
                    os.remove(os.path.join(o, x))
            rc, log = sh('make -s -f ../../Makefile %s %s' % (' '.join(objs), flags), o, self.env)
            if rc or not all(os.path.exists(os.path.join(o, x)) for x in objs):
                return None, log[-300:]
            res.append([rb(os.path.join(o, x)) for x in objs])
        self.first = True
        return res, ''

    def submakes(self, d):
        """[(directory, arguments, shipped)]: how the Makefile of a library calls itself in build/nonseg and build/seg, the library left out"""
        if d not in self.subs:
            say = os.path.join(self.src, 'submake')
            wr(say, '#!/bin/sh\npython3 -c "import sys, os, json; print(chr(1) + json.dumps([os.getcwd()] + sys.argv[1:]))" "$@"\n')
            os.chmod(say, 0o755)
            ship = re.search(r'^SHIPVARS = (.*)$', rd(os.path.join(self.src, 'lib', 'Makefile')), re.M).group(1)
            ts = sorted(set(re.findall(r'^(build/[a-z]+/[\w./-]+):', rd(os.path.join(d, 'Makefile')), re.M)))
            self.subs[d] = []
            for x in ('nonseg', 'seg', 'shipped-nonseg', 'shipped-seg'):
                os.makedirs(os.path.join(d, 'build', x), exist_ok=True)
            for extra in ('', ship):
                for t in ts:
                    out = sh('make -s %s MAKE=%s %s' % (t, say, extra), d, self.env)[1]
                    for x in re.findall(r'\x01(.*)', out):
                        w = json.loads(x)
                        keep = [y for n, y in enumerate(w[1:], 1) if '=' in y or y.startswith('-') or w[n - 1] == '-f']
                        self.subs[d].append((w[0], keep, bool(extra)))
        return self.subs[d]

    def library(self, d, objs):
        res, log = [], 'no rule'
        for n, (b, args, ship) in enumerate(self.submakes(d)):
            if self.first and n in self.first:
                res.append(None)        # this variant has no such member
                continue
            for o in objs:
                if os.path.exists(os.path.join(b, o)):
                    os.remove(os.path.join(b, o))
            rc, log = sh(' '.join(map(shlex.quote, ['make', '-s'] + args + objs)), b, self.env)
            if rc or not all(os.path.exists(os.path.join(b, o)) for o in objs):
                if self.first is not None and self.orig is not None:
                    return None, log[-300:]
                res.append(None)
                continue
            bs = [rb(os.path.join(b, o)) for o in objs]
            res.append([sorted(set(re.findall(rb'_[A-Za-z0-9_]+', x))) for x in bs] if ship else bs)
        if self.first is None:
            self.first = {n for n, x in enumerate(res) if x is None}
            if all(x is None for x, y in zip(res, self.submakes(d)) if not y[2]):
                return None, log[-300:]
        return res, ''

    def build(self, d, objs):
        """make(); self.warned: how many warnings there were"""
        del LOG[:]
        res = self.make(d, objs)
        self.warned = len(re.findall(r'(?i)warning|illegal|undeclared|required', ''.join(LOG)))
        return res

    def make(self, d, objs):
        """the bytes of the objects, and the names in those `make shipped` builds; None when they do not compile"""
        if d.startswith(os.path.join(self.src, 'lib')):
            return self.library(d, objs)
        if os.path.relpath(d, os.path.join(self.src, 'cmd')) in self.PASS:
            return self.passes(d, objs)
        res = []
        for ship in ('', self.shipargs(d)) if d.startswith(os.path.join(self.src, 'cmd')) else ('',):
            for o in objs:
                if os.path.exists(os.path.join(d, o)):
                    os.remove(os.path.join(d, o))
            rc, log = sh('make -s %s %s' % (' '.join(objs), ship), d, self.env)
            if rc or not all(os.path.exists(os.path.join(d, o)) for o in objs):
                if not ship or self.first is None:
                    if ship:
                        self.first = False
                        res.append(None)
                        continue
                    return None, log[-300:]
                if self.first is False:
                    res.append(None)
                    continue
                return None, 'shipped: ' + log[-300:]
            bs = [rb(os.path.join(d, o)) for o in objs]
            # the shipped cc may make other code of the same source: there only the names have to be the same
            res.append([sorted(set(re.findall(rb'_[A-Za-z0-9_]+', x))) for x in bs] if ship else bs)
            if not ship and self.orig is not None and res[0] != self.orig[0]:
                break       # the bytes differ already
        if self.first is None:
            self.first = True
        return res, ''


LOG = []        # what the compilers said since the last Box.build


def sh(cmd, d, env, limit=30):
    """(status, output); a broken source can send the old cparse into an endless loop: it is killed after the limit"""
    p = subprocess.Popen(cmd, shell=True, cwd=d, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                         encoding='latin1', start_new_session=True)
    try:
        out = p.communicate(timeout=limit)[0]
        LOG.append(out)
        return p.returncode, out
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL)
        p.communicate()
        return 1, 'time limit'


def rb(f):
    with open(f, 'rb') as h:
        return h.read()


NEAR, DIRS, FORCE = {}, {}, {}


def nearest(f):
    """{function: candidates} and {(tree, path): sum of the distances} of a file; computed once"""
    if f not in NEAR:
        raw, _ = B.raw(rd(os.path.join(paths.REPO, f)))
        src = B.split([(x[0], n) for n, x in enumerate(raw)], os.path.basename(f))
        near, total = {}, {}
        size = {fn: len(t) for fn, t in src.items()}
        for fn, tk in src.items():
            near[fn] = B.ranked(tk, IDX.get(fn, []), f in FORCE and FORCE[f][0] in B.LATE)
            for d, _, tree, p in near[fn]:
                v = total.setdefault((tree, p), {})
                v[fn] = min(d, v.get(fn, 10**9))
        NEAR[f] = near, {k: sum(min(v.get(fn, 10**9), size[fn]) for fn in src) for k, v in total.items()}, sum(size.values())
    return NEAR[f]


def directories(files):
    """{directory of ours: (tree, directory) that fits best for all its files together}"""
    by = {}
    for f in files:
        by.setdefault(os.path.dirname(f), []).append(f)
    for d, fs in by.items():
        if len(fs) < 3 or d == 'src/cmd':
            continue
        sums = {}
        for f in fs:
            _, score, size = nearest(f)
            for (tree, p), x in score.items():
                k = tree, os.path.dirname(p)
                sums.setdefault(k, {})
                sums[k][f] = min(x, sums[k].get(f, size))
        tot = {k: sum(v.get(f, nearest(f)[2]) for f in fs) for k, v in sums.items()}
        if tot:
            DIRS[d] = min(tot, key=lambda k: (tot[k], B.ORDER[k[0]], k[1]))


def base_of(f):
    """(tree, path) of the file that fits best as a whole, {function: candidates} for all"""
    near, score, size = nearest(f)
    if f in FORCE:
        return FORCE[f], near
    if not score:
        return None, near
    best = min(score, key=lambda k: (score[k], B.ORDER[k[0]], k[1]))
    if score[best] > .8 * size:
        return None, near
    d = DIRS.get(os.path.dirname(f))        # nearly as good, but from the directory the other files come from
    if d:
        same = [k for k in score if (k[0], os.path.dirname(k[1])) == d and score[k] <= score[best] + max(12, .02 * size)]
        if same:
            best = min(same, key=lambda k: (score[k], k[1]))
    return best, near


def locked(f):
    """SHIPPED and every name set with -D in the Makefiles of the directory, of src/cmd or of host: a conditional on it belongs to another build"""
    d, ms = os.path.dirname(f), []
    while d.startswith('src/'):
        ms.append(d + '/*')
        d = os.path.dirname(d)
    out = subprocess.run(['git', 'ls-files'] + [":(glob)" + m for m in ms] + ['host/*'], cwd=paths.REPO, stdout=subprocess.PIPE, encoding='latin1').stdout.split('\n')
    names = {'SHIPPED'}
    for m in out:
        if re.search(r'Makefile|\.(sh|mk)$', m):
            names |= set(re.findall(r'-D([A-Za-z_][A-Za-z0-9_]*)', rd(os.path.join(paths.REPO, m))))
    return re.compile(r'\b(%s)\b' % '|'.join(sorted(names - {'void'})))


# the sources the WEGA developers handed over (increments/171-odd-forms.md): they are the originals, nothing is put back there
GENUINE = re.compile(r'src/(uts/conf/|uts/dev/(bio|blockdev|chardev|cpu2|dump|fd|lp|md|mt|siok|ttydev|ud)\.c|uts/sys/(machdep|main|prf|rdwri|timer|trap)\.c|'
                     r'cmd/(dump|dumpdir|getud|putud|restor|tar)\.c|cmd/(BOOT0|copydisk|format|verify|doscopy|pburn|standalone|fse)/)')
LOCK = None
NOMERGE = False


def shipped(raw):
    """the numbers of the tokens inside of a conditional on one of these names"""
    res, stack = set(), []
    for n, x in enumerate(raw):
        if x[0].startswith('#if'):
            stack.append(bool(LOCK.search(x[0])))
        if any(stack) or x[0][0] == '#' and LOCK.search(x[0]):
            res.add(n)
        if x[0].startswith('#endif') and stack:
            stack.pop()
    return res


def work(f, box, dry):
    global LOCK
    LOCK = locked(f)
    raw, end = B.raw(rd(os.path.join(paths.REPO, f)))
    name = os.path.basename(f)
    num = [(x[0], n) for n, x in enumerate(raw)]
    src = B.split(num, name)
    base, near = base_of(f)
    rep = {'file': f, 'base': base and '%s %s' % base, 'equal': [], 'back': [], 'left': [], 'none': [], 'other': {}}
    d, b, objs = box.objects(f)
    rep['objects'] = objs
    box.first = box.orig = None     # first: does the shipped build of these objects work at all
    place = os.path.join(d, b)
    keep = shipped(raw)

    def text(t):
        res, last = [], ''
        for x in t:
            if not x[2] and re.match(r'\w', x[1]) and re.search(r'\w$', last):
                res.append(' ')         # return(x) without its parentheses
            res.append(x[2] + x[1])
            last = x[1]
        return ''.join(res) + end

    orig = None
    cache = {}
    out = dict(enumerate([[x] for x in raw]))      # number of our token -> the tokens that stand there now

    def variant(change):
        t = []
        for n in range(len(raw) + 1):
            if n in change:
                t += change[n]
            if n < len(raw):
                t += out[n] if not any(a <= n < z for a, z in change.get('cut', ())) else []
        wr(place, text(t))
        return box.build(d, objs)

    for fn, tk in src.items():
        r = near[fn]
        if fn[0] == '(' and base and not any((x[2], x[3]) == base for x in r):       # our file has another name than its base
            r = B.ranked([(x[0],) for x in tk], [x for x in IDX.get('(%s)' % os.path.basename(base[1]), []) if (x[0], x[1]) == base])
        mine = [x for x in r if base and (x[2], x[3]) == base]
        if not r or not base:        # no base for the file: step 2 of 171
            if fn[0] != '(':
                rep['none'].append(fn)
            continue
        use = mine[0] if mine and mine[0][0] <= max(2 * r[0][0], r[0][0] + 12) else r[0]
        if fn[0] == '(' and not mine:
            continue
        if use[0] > .7 * (len(tk) + 1) and fn[0] != '(':      # another function of the same name
            rep['none'].append(fn)
            continue
        if not mine or use[:1] != mine[0][:1]:
            rep['other'][fn] = '%s %s' % use[2:4]
        if use[0] == 0:
            rep['equal'].append(fn)
            continue
        key = use[2:4]
        if key not in cache:
            br, _ = B.raw(rd(os.path.join(ROOT[key[0]], key[1])))
            cache[key] = br, B.split([(x[0], n) for n, x in enumerate(br)], os.path.basename(key[1]))
        br, bs = cache[key]
        bt = [n for _, n in bs.get(fn, bs.get('(%s)' % os.path.basename(key[1]), []))]
        at = [n for _, n in tk]
        ops = [o for o in difflib.SequenceMatcher(None, [br[n][0] for n in bt], [raw[n][0] for n in at], autojunk=False).get_opcodes() if o[0] != 'equal']
        hunks = []
        for _, i, j, k, l in ops:
            ours, theirs = [raw[n][0] for n in at[k:l]], [br[n][0] for n in bt[i:j]]
            pos = at[k] if k < len(at) else (at[-1] + 1 if at else 0)
            if any(t[0] == '#' and LOCK.search(t) or re.search(r'"@\[\$\]|"@\(#\)', t) for t in ours + theirs) or pos in keep or set(at[k:l]) & keep:
                if any(t[0] == '#' and LOCK.search(t) for t in ours) or pos in keep or set(at[k:l]) & keep:
                    if 'SHIPPED' not in ' '.join(x[0] for x in raw[max(0, pos - 300):pos + len(ours)]):
                        rep['left'].append((fn, ' '.join(theirs)[:700], ' '.join(ours)[:700], 'locked', raw_line(raw, pos)))
                    continue
                if any(re.search(r'"@\[\$\]|"@\(#\)', t) for t in ours + theirs):
                    continue
            # our tokens outside of the function between the first and the last of the place stay out of it
            cond = [t for t in ours if re.match(r'#(if|else|elif|endif)', t)]
            if cond or not whole(theirs) or not whole(ours):       # a part of a conditional on its own makes no sense
                parts = True
            else:
                parts = False
            if not ours and theirs[0] == '|':     # a flag that stands elsewhere in ours: it would be there twice
                theirs_only = True
            else:
                theirs_only = False
            hunks.append({'pos': pos, 'skip': theirs_only or parts, 'part': parts, 'cut': [(n, n + 1) for n in at[k:l]], 'new': [br[n] for n in bt[i:j]],
                          'base': ' '.join(theirs), 'ours': ' '.join(ours)})
        if not hunks:
            if not any(x[0] == fn for x in rep['left']):
                rep['equal'].append(fn)
            continue
        if orig is None:
            wr(place, text([x for n in range(len(raw)) for x in out[n]]))
            orig, err = box.build(d, objs)
            if orig is None:
                rep['error'] = err
                return rep
            box.orig = orig
            warned = box.warned
            rep['shipped'] = sorted(box.first) if isinstance(box.first, set) else box.first

        def lines(ch):
            """a token that went at the start of a line leaves its line break to what stands there now"""
            gone = {n for a, z in ch['cut'] for n in range(a, z)}
            for n in sorted(gone):
                if n - 1 in gone or not out[n]:
                    continue
                new = next((ch[p] for p in (n,) if ch.get(p)), None)
                if new:
                    if '/*' not in new[0][2] and new[0][0][0] != '#' and ('\n' in out[n][0][2] or not new[0][2]):       # the depth of our line
                        new[0] = new[0][:2] + (out[n][0][2],)
                    continue
                m = n
                while m in gone:
                    m += 1
                if m < len(raw) and out[m] and '/*' in out[n][0][2] and '/*' not in out[m][0][2]:
                    out[m] = [out[m][0][:2] + (out[n][0][2],)] + out[m][1:]         # a comment in front of what goes stays
                    continue
                if m < len(raw) and out[m] and m not in ch and not out[m][0][2] and out[n][0][2].strip(' ') == '':
                    out[m] = [out[m][0][:2] + (out[n][0][2],)] + out[m][1:]         # the blank in front of a cast
                if m < len(raw) and out[m] and m not in ch and out[m][0][0][0] != '#' and '\n' in out[n][0][2] and '\n' not in out[m][0][2]:
                    out[m] = [out[m][0][:2] + (out[n][0][2],)] + out[m][1:]

        def attempt(hs, every=False):
            if any(h['skip'] for h in hs) and not every:
                for h in hs:
                    h.setdefault('res', 'bytes differ')
                return False
            ch = {'cut': [c for h in hs for c in h['cut']]}
            for h in hs:
                ch.setdefault(h['pos'], [])
                ch[h['pos']] = ch[h['pos']] + h['new']
            got, err = variant(ch)
            if got == orig and box.warned > warned:       # the type differs here (unsigned char *_ptr, a pointer of 32 bit): the cast or the declaration is needed
                for h in hs:
                    h['res'] = 'warning'
                return False
            if got == orig:
                lines(ch)
                for a, z in ch.pop('cut'):
                    out[a] = []
                for n, t in ch.items():
                    if n < len(raw):
                        out[n] = t + out[n]
                    else:
                        out[n - 1] = out[n - 1] + t
                return True
            for h in hs:
                h['res'] = 'no object' if got is None else 'bytes differ'
            return False

        if not any(h['skip'] and not h['part'] for h in hunks) and attempt(hunks, True):
            rep['back'] += [(fn, h['base'][:300], h['ours'][:300]) for h in hunks]
            continue
        left = hunks
        if len(hunks) > 1:
            left = []
            for h in hunks:
                (rep['back'].append((fn, h['base'][:300], h['ours'][:300])) if attempt([h]) else left.append(h))
            for width in range(2, 7 if len(left) < 40 else 3):       # a place can need its neighbours (a brace, a name)
                n = 0
                while n + width <= len(left):
                    w = left[n:n + width]
                    if sum(h['res'] == 'no object' for h in w) >= width - 1 and attempt(w):
                        rep['back'] += [(fn, h['base'][:300], h['ours'][:300]) for h in w]
                        del left[n:n + width]
                    else:
                        n += 1
            brackets = [h for h in left if re.fullmatch(r'[][(){} ]*', h['base'] + h['ours'])]
            if len(brackets) > 1 and attempt(brackets):         # a pair of parentheses with other places between them
                rep['back'] += [(fn, h['base'], h['ours']) for h in brackets]
                left = [h for h in left if h not in brackets]
        rep['left'] += [(fn, h['base'][:700], h['ours'][:700], h['res'], raw_line(raw, h['pos'])) for h in left]
    t = text([x for n in range(len(raw)) for x in out[n]])
    if orig is None:
        wr(place, t)
        orig, err = box.build(d, objs)
    size = sum(len(x) for x in src.values())
    if base and orig is not None and not NOMERGE and nearest(f)[1].get(base, size) <= .25 * size:        # in a file changed more than that a comment of the base can be wrong
        bp = os.path.join(ROOT[base[0]], base[1])
        tmp = os.path.join(box.src, 'merge.tmp')
        wr(tmp, t)
        r = subprocess.run([sys.executable, os.path.join(HERE, 'basecmp.py'), 'merge', tmp, bp], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        if not r.returncode:
            m = r.stdout.decode('latin1')
            lines_of = lambda x: sum(1 for y in difflib.unified_diff(rd(bp).split('\n'), x.split('\n'), n=0) if y[0] in '+-')
            rep['diff'] = [lines_of(rd(os.path.join(paths.REPO, f))), lines_of(t), lines_of(m)]
            if rep['diff'][2] < rep['diff'][1]:
                rep['comments'] = r.stderr.decode('latin1')
                t = m
    wr(place, t)
    got, err = box.build(d, objs)
    if got is None or got != orig:
        rep['error'] = 'the result differs: ' + err
        wr(place, rd(os.path.join(paths.REPO, f)))
        return rep
    if not dry and t != rd(os.path.join(paths.REPO, f)):
        wr(os.path.join(paths.REPO, f), t)
        rep['written'] = True
    return rep


def whole(ts):
    """are the conditionals in these tokens complete, each #if with its #endif"""
    n = 0
    for t in ts:
        if t.startswith('#if'):
            n += 1
        elif re.match(r'#(else|elif|endif)', t) and not n:
            return False
        elif t.startswith('#endif'):
            n -= 1
    return not n


def raw_line(raw, n):
    return 1 + sum(x[2].count('\n') + x[1].count('\n') for x in raw[:n + 1])


def start(ids):
    global BOX
    BOX = Box(ids.get())


def one(arg):
    try:
        return work(arg[0], BOX, arg[1])
    except Exception as e:
        return {'file': arg[0], 'error': repr(e)}


def main():
    global IDX, NOMERGE
    args, jobs = sys.argv[1:], 4
    dry = '-n' in args
    if '-j' in args:
        jobs = int(args[args.index('-j') + 1])
        del args[args.index('-j'):args.index('-j') + 2]
    if '-m' in args:
        NOMERGE = True
        args.remove('-m')
    if '-M' in args:
        n = args.index('-M')
        for line in open(args[n + 1]):
            x, y = line.split()
            FORCE[x] = tuple(y.split(':', 1))
        del args[n:n + 2]
    if '-b' in args:
        n = args.index('-b')
        FORCE[args[-1]] = tuple(args[n + 1].split(':', 1))
        del args[n:n + 2]
    files = [a for a in args if a != '-n' and not GENUINE.match(a)]
    if not files:
        sys.exit(__doc__)
    IDX = B.load()
    directories(files)
    os.makedirs(os.path.join(WORK, 'report'), exist_ok=True)
    ids = multiprocessing.Queue()
    for n in range(jobs):
        ids.put(n)
    with ProcessPoolExecutor(jobs, mp_context=multiprocessing.get_context('fork'), initializer=start, initargs=(ids,)) as ex:
        for rep in ex.map(one, [(f, dry) for f in files]):
            with open(os.path.join(WORK, 'report', rep['file'].replace('/', '_') + '.json'), 'w') as h:
                json.dump(rep, h, indent=1)
            if 'error' in rep:
                print('%s: ERROR %s' % (rep['file'], rep['error'][:300]))
            if 'base' in rep:
                print('%s: %s; equal %d, none %d, back %d, left %d%s%s' % (rep['file'], rep['base'], len(rep['equal']), len(rep['none']), len(rep['back']),
                      len(rep['left']), '; diff %d %d %d' % tuple(rep['diff']) if 'diff' in rep else '', ' *' if rep.get('written') else ''), flush=True)


if __name__ == '__main__':
    main()
