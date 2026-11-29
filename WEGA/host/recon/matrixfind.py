#!/usr/bin/env python3
"""matrixfind.py - what the switch matrix measures, found in the sources (increment 165, step 1).

Usage:
  matrixfind.py [--log DIR] [--json FILE] [VERSION ...]
        the report: the versions with their passes, the pass builds with their switches and where each acts; with
        --log the programs and modules of each version too; --json writes the same as data. VERSION: the name of a
        driver (ccv1r, sccvc ...), default all.

The log of a build (--log DIR): DIR/build.log and DIR/store of host/tools/wlog.py, DIR/install the tree of make install:
  WBIN_LOG=DIR/build.log WBIN_STORE=DIR/store CHECK_NAME=mx WEGA=... sh host/tools/checkall.sh -b
  ln -s /tmp/wega_check.mx/install DIR/install

Nothing is listed by hand; every list is computed at each run:
  - the versions: the drivers of src/cmd/cc (`make -n -B -w all old`: the build directories and their -D, the installed names
    of `install`/`oldinstall`); the pass paths each driver runs (cpp, cparse, gopt, codgen, popt, cas) from cc.c,
    evaluated with the -D of that driver;
  - the pass builds: every Makefile below src/cmd whose install rules write one of those paths; its compile lines
    (`make -n -B -w install oldinstall`) give the sources, -D, -U and -I of each build directory;
  - the switches of a pass build: every OLD_* defined while its sources are read with those -D (the conditions evaluated
    as the old cpp does: its predefined names measured on the original /lib/cpp); where one comes from (-D of the rule,
    or a #define in a header, derived when that #define stands under another switch);
  - where a switch acts: every #if/#ifdef/#ifndef/#elif that names it in a branch the pass build compiles (the PASS3 and
    ONEPASS branches of mip/ fall out of the evaluation); "defined, not used" when none; an OLD_* with a value (176)
    is a constant, not a switch;
  - the programs and modules (--log): every installed file traced back through the log by the sha1 of its contents
    (strip, ld, ar, cas, the compiler; a file a host tool changed between two calls by its path; an archive whose
    headers were set after ar by its members; a program patched after the build by the one call that wrote its name);
    a module is (the compiler that made it, its source); the members of an archive a link took are found as ld takes
    them and checked against the names of code of the program before strip.
Environment: WEGA_ROOT or WEGA (the WEGA 3.1 tree: the original /lib/cpp, usr/include), EMU (default host/z8k-emu/z8k-emu).
"""
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(HERE, '..', '..'))
SRC = os.path.join(REPO, 'src')
ROOT = os.environ.get('WEGA_ROOT') or os.environ.get('WEGA') or os.path.join(REPO, '..', 'tmp', 'wega31_root')
EMU = os.environ.get('EMU') or os.path.join(REPO, 'host', 'z8k-emu', 'z8k-emu')
PREFIX = '/@P'
STAGES = ['cpp', 'cparse', 'gopt', 'codgen', 'popt', 'cas']
SWITCH = re.compile(r'^OLD_\w+$')
SELECTOR = re.compile(r'^OLD_V\w+$')     # a version selector (OLD_V0, OLD_V1R ...): a block of switches, not a switch


def rel(p):
    return os.path.relpath(p, REPO)


# ---------------------------------------------------------------- make -n

def make_n(d, targets):
    """[(cwd, line)] of `make -n -B -w TARGETS` in d: every command line with the directory it runs in"""
    env = dict(os.environ, LC_ALL='C', LANG='C')
    r = subprocess.run(['make', '-n', '-B', '-w'] + targets + ['PREFIX=' + PREFIX], cwd=d, env=env,
                       stdout=subprocess.PIPE, stderr=subprocess.STDOUT, universal_newlines=True)
    out, stack, raw = [], [d], []
    for line in r.stdout.splitlines():
        if raw and raw[-1].endswith('\\'):
            raw[-1] = raw[-1][:-1] + '\n' + line
        else:
            raw.append(line)
    for line in raw:
        m = re.match(r"^\S*make(\[\d+\])?: (Entering|Leaving) directory [`'](.*)'$", line)
        if m:
            if m.group(2) == 'Entering':
                stack.append(m.group(3))
            elif len(stack) > 1:
                stack.pop()
            continue
        if re.match(r'^\S*make(\[\d+\])?: ', line):
            continue
        out.append((stack[-1], line))
    return out


def installs(d, lines):
    """{guest path: host path} of the install rules of the Makefile in d: its top-level lines that write below PREFIX,
    run by sh with cp reporting what it copies (the for loops of oldinstall expanded by the shell itself)"""
    script = [l for c, l in lines if c == d and PREFIX + '/' in l and not re.match(r'\s*cd\s.*;\s*\S*make\b', l)]
    if not script:
        return {}
    pre = 'cp() { while [ $# -gt 2 ]; do shift; done; echo "@CP $PWD $1 $2"; }\n' \
          'mkdir() { :; }\nstrip() { :; }\nchmod() { :; }\nchown() { :; }\nrm() { :; }\nln() { :; }\n'
    r = subprocess.run(['sh', '-c', pre + '\n'.join(script)], cwd=d, stdout=subprocess.PIPE,
                       stderr=subprocess.DEVNULL, universal_newlines=True)
    m = {}
    for line in r.stdout.splitlines():
        w = line.split()
        if len(w) == 4 and w[0] == '@CP' and w[3].startswith(PREFIX + '/'):
            m[w[3][len(PREFIX):]] = os.path.normpath(os.path.join(w[1], w[2]))
    return m


COMPILERS = re.compile(r'^(s?cc|s?ccv\w+)$')
GENERATED = {'y.tab.h'}          # written by yacc -d at the build: no directive of a switch in it


def compiles(lines):
    """[(cwd, compiler, [-D...], [-U...], [-I dirs], [sources])] of the compile lines (a line may hold several commands);
    a source made by yacc (`yacc X.y`, `mv y.tab.c Y.c`) is its grammar file"""
    out, gen = [], {}
    for cwd, line in lines:
        yt = os.path.join(cwd, 'y.tab.c')
        for cmd in re.split(r';|&&|\|\|', line):
            w = cmd.split()
            if w[:1] == ['yacc']:
                gen[yt] = os.path.normpath(os.path.join(cwd, w[-1]))
            elif w[:1] == ['mv'] and len(w) == 3 and os.path.join(cwd, w[1]) in gen:
                gen[os.path.normpath(os.path.join(cwd, w[2]))] = gen[os.path.join(cwd, w[1])]
            elif yt in gen and 'y.tab.c' in w and re.search(r'>\s*(\S+)\s*$', cmd):
                gen[os.path.normpath(os.path.join(cwd, re.search(r'>\s*(\S+)\s*$', cmd).group(1)))] = gen[yt]
            if len(w) < 2 or not COMPILERS.match(os.path.basename(w[0])) or '-c' not in w:
                continue
            ds = [a[2:] for a in w if a.startswith('-D')]
            us = [a[2:] for a in w if a.startswith('-U')]
            inc = [os.path.normpath(os.path.join(cwd, a[2:])) for a in w if a.startswith('-I')]
            srcs = [os.path.normpath(os.path.join(cwd, a)) for a in w[1:] if re.search(r'\.[cs]$', a)]
            srcs = [gen.get(x, x) for x in srcs]
            out.append((cwd, os.path.basename(w[0]), ds, us, inc, srcs))
    return out


# ---------------------------------------------------------------- the conditions of the old cpp

def strip_comments(text):
    """the text without /* */ comments (newlines kept), strings and character constants left alone"""
    out, i, n = [], 0, len(text)
    while i < n:
        c = text[i]
        if c == '/' and text.startswith('/*', i):
            j = text.find('*/', i + 2)
            j = n if j < 0 else j + 2
            out.append(' ' + '\n' * text.count('\n', i, j))
            i = j
        elif c in '"\'':
            j = i + 1
            while j < n and text[j] != c and text[j] != '\n':
                j += 2 if text[j] == '\\' else 1
            out.append(text[i:j + 1])
            i = j + 1
        else:
            out.append(c)
            i += 1
    return ''.join(out)


class Cpp:
    """reads a source as the old cpp does, for the directives only: which branches are compiled, which names a compiled
    directive tests, which names are defined (and under which conditions)"""

    def __init__(self, defines, incdirs, stddirs):
        self.defs = dict(defines)            # name -> value (a string)
        self.inc = incdirs
        self.std = stddirs
        self.tests = []                      # (file, line, name) for each name a compiled directive tests
        self.defined = []                    # (file, line, name, [names of the enclosing conditions])
        self.missing = set()
        self.files = []
        self.active = []                     # (file, line, text) of the compiled lines that are not directives

    def find(self, name, cur, quoted):
        dirs = ([os.path.dirname(cur)] if quoted else []) + self.inc + self.std
        for d in dirs:
            p = os.path.normpath(os.path.join(d, name))
            if os.path.isfile(p):
                return p
        self.missing.add(name)
        return None

    def value(self, expr, f, n):
        names = []

        def dfn(m):
            nm = m.group(1) or m.group(2)
            names.append(nm)
            return ' 1 ' if nm in self.defs else ' 0 '
        e = re.sub(r'\bdefined\s*\(\s*(\w+)\s*\)|\bdefined\s+(\w+)', dfn, expr)

        def ident(m):
            w = m.group(0)
            if re.match(r'^\d', w):
                return str(int(w.rstrip('lL'), 0)) if re.match(r'^(0[xX][0-9a-fA-F]+|\d+)[lL]?$', w) else w
            names.append(w)
            v = self.defs.get(w)
            return str(int(v, 0)) if v is not None and re.match(r'^\s*(0[xX][0-9a-fA-F]+|\d+)\s*$', v) else \
                ('1' if v is not None and v.strip() == '' else '0')
        e = re.sub(r'\b\w+\b', ident, e)
        e = e.replace('&&', ' and ').replace('||', ' or ')
        e = re.sub(r'!(?!=)', ' not ', e)
        for nm in names:
            self.tests.append((f, n, nm))
        try:
            return bool(eval(e, {'__builtins__': {}}, {}))
        except Exception:
            raise SystemExit('%s:%d: cannot evaluate #if %s' % (rel(f), n, expr.strip()))

    def run(self, path):
        self.files.append(path)
        text = strip_comments(open(path, errors='replace').read())
        lines = text.split('\n')
        stack = []          # (compiled, a branch taken, enclosing compiled, names of the condition)
        i = 0
        while i < len(lines):
            n = i + 1
            line = lines[i]
            while line.endswith('\\') and i + 1 < len(lines):
                i += 1
                line = line[:-1] + lines[i]
            i += 1
            on = all(s[0] for s in stack)
            m = re.match(r'^\s*#\s*(\w+)\s*(.*)$', line)
            if not m:
                if on:
                    self.active.append((path, n, line))
                continue
            d, arg = m.group(1), m.group(2).strip()
            if d in ('ifdef', 'ifndef'):
                nm = re.match(r'\w*', arg).group(0)
                if on:
                    self.tests.append((path, n, nm))
                    v = (nm in self.defs) == (d == 'ifdef')
                else:
                    v = False
                stack.append([v, v, on, [nm]])
            elif d == 'if':
                v = self.value(arg, path, n) if on else False
                stack.append([v, v, on, re.findall(r'\b[A-Za-z_]\w*\b', arg)])
            elif d == 'elif':
                s = stack[-1]
                v = (not s[1]) and s[2] and self.value(arg, path, n)
                s[0] = v
                s[1] = s[1] or v
                s[3] = s[3] + re.findall(r'\b[A-Za-z_]\w*\b', arg)
            elif d == 'else':
                s = stack[-1]
                s[0] = s[2] and not s[1]
                s[1] = True
            elif d == 'endif':
                stack.pop()
            elif not on:
                continue
            elif d == 'define':
                mm = re.match(r'(\w+)(\([^)]*\))?\s*(.*)$', arg)
                if mm:
                    self.defs[mm.group(1)] = mm.group(3) if not mm.group(2) else '?'
                    self.defined.append((path, n, mm.group(1), [x for s in stack for x in s[3]]))
            elif d == 'undef':
                mm = re.match(r'(\w+)', arg)
                if mm:
                    self.defs.pop(mm.group(1), None)
            elif d == 'include':
                mm = re.match(r'"([^"]+)"|<([^>]+)>', arg)
                if mm:
                    p = self.find(mm.group(1) or mm.group(2), path, mm.group(1) is not None)
                    if p:
                        self.run(p)
        return self


def cpp_predefined():
    """the names the original /lib/cpp defines itself: the candidates are the stsym() names of its source, measured on
    the original (a probe file through /lib/cpp under the emulator)"""
    names = re.findall(r'stsym\s*\(\s*"(\w+)"', open(os.path.join(SRC, 'cmd', 'cc', 'cpp', 'cpp.c')).read())
    with tempfile.TemporaryDirectory() as t:
        with open(os.path.join(t, 'p.c'), 'w') as f:
            for i, nm in enumerate(names):
                f.write('#ifdef %s\n@%d@\n#endif\n' % (nm, i))
        r = subprocess.run(['timeout', '60', EMU, '-r', ROOT, '/lib/cpp', 'p.c'], cwd=t, stdout=subprocess.PIPE,
                           stderr=subprocess.DEVNULL, universal_newlines=True)
    got = [names[int(i)] for i in re.findall(r'@(\d+)@', r.stdout)]
    if r.returncode != 0 or not got:
        raise SystemExit('the original /lib/cpp gave no predefined name (exit %d)' % r.returncode)
    return got


# ---------------------------------------------------------------- the versions and their pass builds

def defset(ds, us, pre):
    d = {nm: '1' for nm in pre}
    for x in ds:
        k, _, v = x.partition('=')
        d[k] = v if _ else '1'
    for u in us:
        d.pop(u, None)
    return d


def driver_passes(cc_c, defs, pre, std):
    """{stage: guest path} and the -D the driver gives to cpp, from cc.c read with the driver's -D"""
    c = Cpp(defset(defs[0], defs[1], pre), defs[2], std).run(cc_c)
    txt = '\n'.join(t for _, _, t in c.active)
    seg = 'SCC' in c.defs
    txt = re.sub(r'SEG\(\s*("(?:[^"\\]|\\.)*")\s*,\s*("(?:[^"\\]|\\.)*")\s*\)', lambda m: m.group(2 if seg else 1), txt)
    st = {}
    for nm, v in re.findall(r'char\s*\*\s*(\w+)\s*=\s*"([^"]*)"\s*;', txt):
        if nm in STAGES:
            st[nm] = v
    cppd = sorted(set(re.findall(r'-D\w+(?:=\w+)?', ' '.join(re.findall(r'"([^"]*%s[^"]*)"' % r'-D', txt)))))
    return st, cppd


def find():
    pre = cpp_predefined()
    std = [os.path.join(ROOT, 'usr', 'include')]
    ccdir = os.path.join(SRC, 'cmd', 'cc')
    dl = make_n(ccdir, ['install', 'oldinstall'])
    dinst = installs(ccdir, dl)
    dcomp = {c[0]: c for c in compiles(dl) if any(s.endswith('/cc.c') for s in c[5])}
    versions = {}
    for gp, hp in dinst.items():
        bd = os.path.dirname(hp)
        if bd not in dcomp or not gp.startswith('/bin/'):
            continue
        cw, comp, ds, us, inc, srcs = dcomp[bd]
        st, cppd = driver_passes(os.path.join(ccdir, 'cc.c'), (ds, us, inc), pre, std)
        versions[os.path.basename(gp)] = {'driver': rel(bd), 'defines': ds, 'stages': st, 'cpp_defines': cppd}
    wanted = {p for v in versions.values() for p in v['stages'].values()}
    # the Makefiles that install one of the pass paths (a word of the path in the Makefile: a cheap first filter)
    builds = {}
    for dp, dn, fn in os.walk(os.path.join(SRC, 'cmd')):
        dn[:] = [x for x in dn if x != 'build']
        if 'Makefile' not in fn:
            continue
        txt = open(os.path.join(dp, 'Makefile'), errors='replace').read()
        if not any(os.path.basename(p) in txt for p in wanted) or 'install' not in txt:
            continue
        lines = make_n(dp, ['install', 'oldinstall'] if re.search(r'^oldinstall\s*:', txt, re.M) else ['install'])
        inst = installs(dp, lines)
        comp = compiles(lines)
        for gp, hp in inst.items():
            if gp not in wanted:
                continue
            bd = os.path.dirname(hp)
            objs = [c for c in comp if c[0] == bd]
            if not objs:
                continue
            b = builds.setdefault(rel(hp), {'paths': [], 'dir': rel(bd), 'objs': objs})
            b['paths'].append(gp)
    for b in builds.values():
        b['paths'].sort()
        sw, used, files, missing, consts = {}, {}, set(), set(), set()
        for cwd, comp, ds, us, inc, srcs in b['objs']:
            for s in srcs:
                c = Cpp(defset(ds, us, pre), inc, std).run(s)
                files.update(rel(f) for f in c.files)
                missing |= c.missing
                for x in ds:
                    k = x.partition('=')[0]
                    if SWITCH.match(k) and c.defs.get(k) in ('', '1'):
                        sw.setdefault(k, {'from': '-D'})
                for f, n, nm, cond in c.defined:
                    if SWITCH.match(nm) and nm in c.defs and c.defs[nm].strip() not in ('', '1'):
                        consts.add(nm)
                    elif SWITCH.match(nm) and nm in c.defs:
                        under = sorted({x for x in cond if SWITCH.match(x) and not SELECTOR.match(x)})
                        e = sw.setdefault(nm, {'from': '%s:%d' % (rel(f), n)})
                        if under:
                            e['under'] = under
                for f, n, nm in c.tests:
                    if SWITCH.match(nm) and nm in c.defs:
                        used.setdefault(nm, set()).add('%s:%d' % (rel(f), n))
        b['compiler'] = sorted({c[1] for c in b['objs']})
        b['sources'] = sorted({rel(s) for c in b['objs'] for s in c[5]})
        b['files'] = sorted(files)
        b['missing'] = sorted(missing - GENERATED)
        b['constants'] = sorted(consts)
        b['switches'] = {k: dict(v, acts=sorted(used.get(k, ()))) for k, v in sorted(sw.items())}
        del b['objs']
    for v in versions.values():
        v['builds'] = {s: next((k for k, b in builds.items() if p in b['paths']), None) for s, p in v['stages'].items()}
    return {'predefined': pre, 'versions': versions, 'builds': builds}


# ---------------------------------------------------------------- the programs and modules of each version

sys.path.insert(0, os.path.join(REPO, 'host', 'tools'))
LINKERS = {'ld', 'sld', 'gld', 'sldo'}


def stored(store, h):
    return os.path.join(store, h[:2], h[2:])


def objsyms(data):
    """(defined external names, undefined external names, external names of code) of an object or program"""
    from sout import SOut
    o = SOut(data)
    d = {y['name'] for y in o.symbols if y['type'] & 0x20 and y['type'] & 0x1F not in (0,)}
    # undefined: value 0 (a common has its size as value; WEGA ld takes no member for it: ps, chkin)
    u = {y['name'] for y in o.symbols if y['type'] & 0x20 and y['type'] & 0x1F == 0 and y['value'] == 0}
    c = {y['name'] for y in o.symbols if y['type'] & 0x20 and y['type'] & 0x1F == 2}
    return d, u, c


def programs(log, store, install):
    """{installed path: {'modules': [(version, source)], 'libs': [...], 'check': ...}} from the build log of wlog.py:
    each installed file traced back by the sha1 of its contents (strip, ld, ar, cas, the compiler); the members an archive
    gives to a link are found as ld takes them (members that define an undefined name, the archive read again while it
    gives more), checked against the names of code of the program"""
    import war
    recs = [json.loads(l) for l in open(log)]
    prod, writes = {}, {}
    for i, r in enumerate(recs):
        r['i'] = i
        for p, h in r['out'].items():
            prod.setdefault(h, r)
            writes.setdefault(p, []).append((i, h))
    memo = {}

    def made(p, h, i):
        """the sha1 by which an input (p, h) of call i is traced: h, or when no call wrote h (a host tool changed the file
        between two calls: shrink.sh on x.s of ex) what the last call before i wrote to p"""
        if h in prod:
            return h
        w = [x for x in writes.get(p, []) if x[0] < i]
        return w[-1][1] if w else h

    def compiled(r):
        """the modules a compiler call made itself: (version, source path)"""
        return [(r['tool'], p) for p in r['in'] if re.search(r'\.[cy]$', p)]

    def trace(h):
        """[(version, source)] of the code in the file of sha1 h, [archives (sha1)] it was linked with"""
        if h in memo:
            return memo[h]
        memo[h] = ([], [])
        r = prod.get(h)
        mods, libs = [], []
        if r is None:
            pass
        elif COMPILERS.match(r['tool']):
            mods += compiled(r)
            for p, hi in r['in'].items():
                if p.endswith('.s'):                # the output of a -S before (ex: ccv0a -S x.c, shrink.sh, ccv0a -c x.s)
                    mods += trace(made(p, hi, r['i']))[0]
                elif re.search(r'\.[oa]$', p):
                    m, l = linked_in(r, p, hi)
                    mods += m
                    libs += l
        elif r['tool'] in LINKERS:
            for p, hi in r['in'].items():
                m, l = linked_in(r, p, hi)
                mods += m
                libs += l
        else:                                   # cas, strip, ar: their inputs
            for p, hi in r['in'].items():
                hi = made(p, hi, r['i'])
                if hi != h:
                    m, l = trace(hi)
                    mods += m
                    libs += l
        memo[h] = (mods, libs)
        return memo[h]

    def linked_in(r, p, hi):
        """the modules of an input p of a link; a module whose source the build removed (x.c of ex) is named by p"""
        if p.endswith('.a'):
            return [], [hi]
        m, l = trace(made(p, hi, r['i']))
        return [(v, x if os.path.exists(x) else p) for v, x in m], l

    out = {}
    for dp, dn, fn in os.walk(install):
        for f in fn:
            q = os.path.join(dp, f)
            if os.path.islink(q) or not os.path.isfile(q):
                continue
            h = sha_file(q)
            g = '/' + os.path.relpath(q, install)
            how = 'sha1'
            data = open(q, 'rb').read(2)
            if h not in prod and data == b'\xff\x65':
                # an archive whose headers were set after ar (the dates of the original): its members
                mods = []
                for m in war.members(open(q, 'rb').read()):
                    mods += trace(hashlib.sha1(m['body']).hexdigest())[0]
                if mods:
                    out[g] = {'modules': sorted(set(mods)), 'libs': [], 'how': 'members'}
                continue
            if h not in prod and data[:2] not in (b'\xe6\x07', b'\xe6\x11', b'\xe6\x05', b'\xe7\x07', b'\xe7\x11', b'\xe7\x05'):
                continue
            if h not in prod:
                # patched after the build (getud: the name of a scratch file): the one call that wrote a file of its name
                c = [hh for hh, r in prod.items() for pp, x in r['out'].items()
                     if x == hh and os.path.basename(pp) == f and (COMPILERS.match(r['tool']) or r['tool'] in LINKERS)]
                if len(set(c)) != 1:
                    out[g] = {'modules': [], 'libs': [], 'how': 'untraced'}
                    continue
                h, how = c[0], 'name'
            mods, libs = trace(h)
            e = {'modules': sorted(set(mods)), 'libs': libs, 'how': how}
            if libs:
                e.update(link_members(prod, h, store, trace, war))
            out[g] = e
    return out


def sha_file(p):
    with open(p, 'rb') as f:
        return hashlib.sha1(f.read()).hexdigest()


def link_members(prod, h, store, trace, war):
    """the archive members a link took (as ld takes them) and their modules; the names of code of the program check it"""
    r = prod[h]
    while r['tool'] not in LINKERS and not (COMPILERS.match(r['tool']) and '-c' not in r['args']):
        nxt = [hi for hi in r['in'].values() if hi in prod]
        if not nxt:
            return {}
        r = prod[nxt[0]]
    undef, defd, code, mods, taken = set(), set(), set(), [], []
    ins = list(r['in'].items())
    # the guest's files (/lib/crt0.o, -lc): read in the root of WEGA, in the order of the arguments
    order = []
    for a in r['args']:
        g = os.path.join(ROOT, 'lib', 'lib%s.a' % a[2:]) if a.startswith('-l') else \
            (os.path.join(ROOT, a[1:]) if a.startswith('/') else None)
        if g and os.path.isfile(g):
            order.append((g, None))
        else:
            order += [(p, hi) for p, hi in ins if p.endswith('/' + os.path.basename(a)) or p == a]
    drv = COMPILERS.match(r['tool']) is not None
    if drv:
        # the driver links itself: crt0 of its own, the objects it compiled (not in the log), libc of the root last
        # (cc.c: libs); the undefined names are those of the program itself (each name it has, no more)
        order.append((os.path.join(ROOT, 'lib', 'slibc.a' if r['tool'].startswith('scc') else 'libc.a'), None))
        ph0 = next(iter(r['out'].values()), None)
        if ph0 and os.path.exists(stored(store, ph0)):
            pd = objsyms(open(stored(store, ph0), 'rb').read())
            undef = set(pd[0])
    for p, hi in order:
        if hi is None:
            data = open(p, 'rb').read()
        elif os.path.exists(stored(store, hi)):
            data = open(stored(store, hi), 'rb').read()
        else:
            continue
        if p.endswith('.a'):
            ms = [(m['name'], m['body']) for m in war.members(data) if m['name'] != '__.SYMDEF']
            got = set()
            more = True
            while more:
                more = False
                for i, (nm, body) in enumerate(ms):
                    if i in got:
                        continue
                    try:
                        d, u, c = objsyms(body)
                    except ValueError:
                        continue
                    if d & undef and not (drv and c - undef):
                        got.add(i)
                        more = True
                        defd |= d
                        undef = (undef | (set() if drv else u)) - defd
                        code |= c
                        taken.append('%s(%s)' % ('ROOT/' + os.path.relpath(p, ROOT) if hi is None else os.path.basename(p), nm))
                        mods += trace(hashlib.sha1(body).hexdigest())[0]
        else:
            try:
                d, u, c = objsyms(data)
            except ValueError:
                continue
            defd |= d
            undef = (undef | u) - defd
            code |= c
    # the check: the names of code of the program (its symbols before strip) are those of the objects and members taken
    ph = next((hi for p, hi in r['out'].items()), None)
    pc = objsyms(open(stored(store, ph), 'rb').read())[2] if ph and os.path.exists(stored(store, ph)) else None
    if drv and pc and not code - pc:
        code |= pc               # the code of the objects the driver compiled itself (not in the log)
    chk = 'no symbols' if not pc else ('ok' if pc == code else
                                       'program only: %s; taken only: %s' % (' '.join(sorted(pc - code)[:5]),
                                                                            ' '.join(sorted(code - pc)[:5])))
    return {'members': taken, 'lib_modules': sorted(set(mods)), 'check': chk}


# ---------------------------------------------------------------- report

def acts_in(files, hdrs):
    """the places of a switch outside the headers that define switches (there it only derives another one)"""
    return [x for x in files if x.rsplit(':', 1)[0] not in hdrs]


def report(data, only):
    w = sys.stdout.write
    w('predefined by /lib/cpp (measured): %s\n\n' % ' '.join(data['predefined']))
    B = data['builds']
    for name in sorted(data['versions']):
        if only and name not in only:
            continue
        v = data['versions'][name]
        w('%s  (driver %s, %s)\n' % (name, v['driver'], ' '.join('-D' + d for d in v['defines'])))
        if v['cpp_defines']:
            w('  to cpp: %s\n' % ' '.join(v['cpp_defines']))
        for s in STAGES:
            if s in v['stages']:
                b = v['builds'][s]
                w('  %-7s %-18s %s\n' % (s, v['stages'][s], ('build ' + B[b]['dir']) if b else 'no build found'))
    w('\n')
    seen = sorted({b for name, v in data['versions'].items() if not only or name in only for b in v['builds'].values() if b})
    for k in seen:
        b = B[k]
        users = sorted(n for n, v in data['versions'].items() if k in v['builds'].values())
        hdrs = {s['from'].rsplit(':', 1)[0] for s in b['switches'].values() if s['from'] != '-D'}
        w('%s  (%s; compiled by %s; used by %s)\n' % (b['dir'], ' '.join(b['paths']), ' '.join(b['compiler']), ' '.join(users)))
        if b['missing']:
            w('  headers not found: %s\n' % ' '.join(b['missing']))
        unused, sel = [], []
        for nm, s in b['switches'].items():
            places = acts_in(s['acts'], hdrs)
            if SELECTOR.match(nm):
                sel.append('%s (%d places)' % (nm, len(places)))
                continue
            if not places:
                unused.append(nm)
                continue
            fl = sorted({p.rsplit(':', 1)[0] for p in places})
            w('  %-9s %-32s %3d places  %s%s\n' % (nm, s['from'], len(places), ' '.join(os.path.basename(x) for x in fl),
                                                  ('  (under %s)' % ' '.join(s['under'])) if 'under' in s else ''))
        if sel:
            w('  version selectors: %s\n' % ', '.join(sel))
        if unused:
            w('  defined, not used: %s\n' % ' '.join(unused))
        if b['constants']:
            w('  constants (a value, not a switch): %s\n' % ' '.join(b['constants']))
        w('\n')


def report_programs(data, only, src):
    """per version: the installed files that hold code of it (their own modules or library members), its modules"""
    w = sys.stdout.write
    P = data['programs']
    vers = sorted({t for e in P.values() for t, _ in e['modules'] + [tuple(x) for x in e.get('lib_modules', [])]})
    bad = sorted(k for k, e in P.items() if e.get('check', 'ok') != 'ok')
    w('programs and libraries (build log %s): %d installed files (%s); link check failed: %s\n\n' % (
        data['log'], len(P), ', '.join('%d by %s' % (sum(1 for e in P.values() if e['how'] == h), h)
                                       for h in ('sha1', 'members', 'name')), ' '.join(bad) or 'none'))
    un = sorted(k for k, e in P.items() if e['how'] == 'untraced')
    if un:
        w('programs not traced (changed after the build by a tool outside the log): %s\n\n' % ' '.join(un))
    for v in vers:
        if only and v not in only:
            continue
        own = sorted(k for k, e in P.items() if any(t == v for t, _ in e['modules']))
        lib = sorted(k for k, e in P.items() if k not in own and any(t == v for t, _ in e.get('lib_modules', [])))
        mods = sorted({m for e in P.values() for t, m in e['modules'] + [tuple(x) for x in e.get('lib_modules', [])] if t == v})
        w('%s: %d modules; %d files with own modules: %s\n' % (v, len(mods), len(own), ' '.join(own)))
        if lib:
            w('  %d more through library members: %s\n' % (len(lib), ' '.join(lib)))
        dirs = {}
        for m in mods:
            dirs.setdefault(os.path.dirname(os.path.relpath(m, src)), []).append(os.path.basename(m))
        for d in sorted(dirs):
            w('  %s: %s\n' % (d, ' '.join(sorted(dirs[d]))))
        w('\n')


def main():
    args = sys.argv[1:]
    out = log = None
    while args[:1] in (['--json'], ['--log']):
        if args[0] == '--json':
            out = args[1]
        else:
            log = args[1]
        args = args[2:]
    data = find()
    if log:
        # the log dir of a build: build.log and store/ of wlog.py, install/ (the tree of make install); src: the copy built
        data['log'] = log
        data['programs'] = programs(os.path.join(log, 'build.log'), os.path.join(log, 'store'), os.path.join(log, 'install'))
    if out:
        with open(out, 'w') as f:
            json.dump(data, f, indent=1, sort_keys=True)
    report(data, set(args))
    if log:
        src = os.path.commonpath([m for e in data['programs'].values() for _, m in e['modules']] or ['/'])
        report_programs(data, set(args), src)


if __name__ == '__main__':
    main()
