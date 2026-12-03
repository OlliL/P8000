#!/usr/bin/env python3
"""libcmatrix.py [-o FILE]: the libc members of every reconstructed program, as two markdown tables (libc, slibc).

The programs: the rows of src/COVERAGE.md with status exact or partial whose libc column names a libc (libc-vN.a, libc.a,
-lc) or an slibc (slibc-vN.a, slibc.a). Per program the newest SCCS date of its own sources and the date of its crt0
(host/OLDCC_DATES.md), then a column per libc member with the version the program links:
  0_n    the module version NAME/0_n.o of src/lib/oldlibc (src/lib/oldslibc for slibc)
  s      the member of the shipped library (nonsegmented: built from src/lib/libc, byte-identical with /lib/libc.a;
         segmented: src/lib/libc/build/seg, or extracted with ar from the shipped /lib/slibc.a: oldslibc/tmp)
  v12/.. another object of oldslibc (a directory of its own, not a NAME/0_n.o)
  a/b    the member is in the program but its linked library does not decide (the versions that fit the bytes)
  N:     in front of the version: the position of the member in the libc part of the program (its link order)
The member columns follow the archive order of the shipped /lib/libc.a (/lib/slibc.a). Behind each table: the member
order of every library the build makes (oldlibc and oldslibc Makefiles, the shipped archive).
The members: the libc part of the original binary walked with every module version (host/recon/libcplace.py, walk), from
OWN_LIM of compare/NAME/progcfg.py when there is one. The linked library: the libc column of COVERAGE (src/lib/oldlibc
and oldslibc Makefiles: LIBvN; libc-v12, v14, v15: the shipped library with the members their rules copy in).
make -C src/lib/oldlibc and src/lib/oldslibc first. Output: host/LIBC_MEMBERS.md (or -o FILE)."""
import glob
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import libcplace as LP  # noqa: E402

TOP = LP.TOP
OLDSLIBC = os.path.join(TOP, 'src', 'lib', 'oldslibc')
SLIBCOBJ = os.path.join(TOP, 'src', 'lib', 'libc', 'build', 'seg')
COVERAGE = os.path.join(TOP, 'src', 'COVERAGE.md')
# the complete root of WEGA of this host (macOS: with getty, GETTY, init, INIT)
WROOT = subprocess.check_output(['sh', os.path.join(TOP, 'host', 'tools', 'wegaroot.sh')], universal_newlines=True).strip()


def norm(t):
    t = re.sub(r'<<\s*[0-9A-Fa-f]+\s*>>', 'S', t)
    return re.sub(r'%[0-9A-Fa-f]{1,8}\b', 'A', t)


def objs(seg):
    """[(module, version, code, normalized instructions)] of every member object of the libc (seg: slibc)."""
    out = []
    if seg:
        for p in sorted(glob.glob(OLDSLIBC + '/*/*.o')):
            d, b = p.split('/')[-2], os.path.basename(p)[:-2]
            if d == 'tmp':
                out.append((b, 's', p))
            elif re.match(r'0_\d+$', b):
                out.append((d, b, p))
            else:
                out.append((b, d, p))
        for p in sorted(glob.glob(SLIBCOBJ + '/*.o')):
            if 'crt0' not in os.path.basename(p):
                out.append((os.path.basename(p)[:-2], 's', p))
    else:
        for mod, ver, p in [(p.split('/')[-2], os.path.basename(p)[:-2], p) for p in sorted(glob.glob(LP.OLDLIBC + '/*/0_*.o'))]:
            out.append((mod, ver, p))
        for p in sorted(glob.glob(LP.LIBCOBJ + '/*.o')):
            if 'crt0' not in os.path.basename(p):
                out.append((os.path.basename(p)[:-2], 's', p))
    M = []
    for mod, ver, p in out:
        try:
            code, c = LP.load(p)
        except Exception:
            continue
        if c:
            M.append((mod, ver, code, [norm(t) for _, t in LP.zcode.insns(code, 0, c, seg)]))
    return M


def walk(path, M, seg, start):
    gc, cg = LP.load(path)
    A = list(LP.zcode.insns(gc, 0, cg, seg))
    addr = [a for a, _ in A]
    NA = [norm(t) for _, t in A]
    i = 0 if start is None else next((k for k, a in enumerate(addr) if a >= start), len(A))
    rows = []
    while i < len(A):
        hits = [((len(code), sum(x == y for x, y in zip(gc[addr[i]:addr[i] + len(code)], code))), mod, ver, len(N))
                for mod, ver, code, N in M if N and NA[i:i + len(N)] == N]
        if not hits:
            rows.append(None)
            i += 1
            continue
        key = max(h[0] for h in hits)
        top = [h for h in hits if h[0] == key]
        mods = {}	# every module of the best fit: equal code under two names (index and strchr)
        for h in hits:
            if h[0][0] == key[0] and h[1] in {t[1] for t in top}:
                mods.setdefault(h[1], set()).add(h[2])
        rows.append((addr[i], mods, None, key[0]))
        i += top[0][3]
    if start is None:
        k0, run = 0, 0
        for k, r in enumerate(rows):
            run = run + 1 if r is None else 0
            if run >= LP.GAPRUN:
                k0 = k + 1
        k = next((k for k in range(k0, len(rows)) if rows[k] and rows[k][3] >= 32), len(rows))
        while k > k0 and rows[k - 1]:
            k -= 1
        rows = rows[k:]
    return [r for r in rows if r and not set(r[1]) & set(LP.SKIP)]


def libs_nonseg():
    libs = {k: dict(v) for k, v in LP.libraries().items()}
    mk = open(os.path.join(LP.OLDLIBC, 'Makefile')).read()
    for m in re.finditer(r'^\.\./libc-(v\d+)\.a:.*\n((?:\t.*\n)+)', mk, re.M):	# the shipped library with copied members
        for c in re.finditer(r'cp (\w+)/(0_\d+)\.o v\d+\.d/', m.group(2)):
            if m.group(1) in libs:
                libs[m.group(1)][c.group(1)] = c.group(2)
    for L in libs.values():
        for k, v in L.items():
            if v == 'libc' or v.startswith('v') or v == 'libc.a':
                L[k] = 's' if v in ('libc', 'libc.a') else v
    libs['libc'] = libs.pop('libc.a')
    return libs


def libs_seg():
    mk = open(os.path.join(OLDSLIBC, 'Makefile')).read().replace('\\\n', ' ')
    libs = {}
    for m in re.finditer(r'^LIBv(\d+)\s*=(.*)$', mk, re.M):
        L = {}
        for t in m.group(2).split():
            if not t.endswith('.o'):
                continue
            d, b = t.split('/')[-2:] if '/' in t else ('', t)
            b = b[:-2]
            if d == 'tmp' or d.startswith('..'):
                L[b] = 's'
            elif re.match(r'0_\d+$', b):
                L[d] = b
            else:
                L[b] = d
        libs['v' + m.group(1)] = L
    libs['libc'] = {}		# the shipped slibc.a: every member shipped
    return libs


def shipped_order(seg):
    """the member names of the shipped /lib/libc.a or /lib/slibc.a in archive order"""
    arch = os.path.join(WROOT, 'lib', 'slibc.a' if seg else 'libc.a')
    return [m['name'].strip()[:-2] for m in LP.war.members(open(arch, 'rb').read()) if m['name'].strip().endswith('.o')]


def lib_orders(seg):
    """{library: [(member, version)]} in the order of the archive the build makes (the Makefile lists; the shipped one)"""
    out = {}
    if seg:
        mk = open(os.path.join(OLDSLIBC, 'Makefile')).read().replace('\\\n', ' ')
        for m in re.finditer(r'^LIBv(\d+)\s*=(.*)$', mk, re.M):
            L = []
            for t in m.group(2).split():
                if not t.endswith('.o'):
                    continue
                d, b = t.split('/')[-2:] if '/' in t else ('', t)
                b = b[:-2]
                L.append((b, 's') if d == 'tmp' or d.startswith('..') else (d, b) if re.match(r'0_\d+$', b) else (b, d))
            out['slibc-v' + m.group(1)] = L
        out['slibc (shipped)'] = [(n, 's') for n in shipped_order(True)]
    else:
        for k, L in LP.libraries().items():
            name = 'libc (shipped)' if k == 'libc.a' else 'libc-' + k
            out[name] = [(n, 's' if v in ('libc', 'libc.a') else v) for n, v in L]
        mk = open(os.path.join(LP.OLDLIBC, 'Makefile')).read()
        for m in re.finditer(r'^\.\./libc-(v\d+)\.a:.*\n((?:\t.*\n)+)', mk, re.M):
            rep = dict(re.findall(r'cp (\w+)/(0_\d+)\.o v\d+\.d/', m.group(2)))
            name = 'libc-' + m.group(1)
            if rep and name in out:
                out[name] = [(n, rep.get(n, v)) for n, v in out[name]]
    key = lambda k: (0, int(re.search(r'v(\d+)', k).group(1))) if re.search(r'v\d+', k) else (1, 0)
    return [(k, out[k]) for k in sorted(out, key=key)]


def order_table(seg):
    out = ['| Library | members in archive order (position:member version) |', '|---|---|']
    for name, L in lib_orders(seg):
        out.append('| %s | %s |' % (name, ', '.join('%d:%s %s' % (k + 1, n, v) for k, (n, v) in enumerate(L))))
    return out


def linked(col, seg):
    """the libraries of the COVERAGE libc column, in link order: 'vN' or 'libc' (the shipped one)"""
    out = []
    for t in re.split(r'[,\s]+', col):
        m = re.match(r'(s?)libc-(v\d+)\.a$', t)
        if m and bool(m.group(1)) == seg:
            out.append(m.group(2))
        elif t in (('slibc.a',) if seg else ('libc.a', '-lc', 'libc')):
            out.append('libc')
    return out


def progcfg(rel):
    for p in glob.glob(os.path.join(TOP, 'compare', '*', 'progcfg.py')):
        t = open(p).read()
        if re.search(r"^ORIG\s*=\s*'%s'" % re.escape(rel), t, re.M):
            m = re.search(r'^OWN_LIM\s*=\s*(0x[0-9a-fA-F]+|\d+)', t, re.M)
            if m:
                return int(m.group(1), 0)
    return None


def dates(rel):
    for line in open(os.path.join(TOP, 'host', 'OLDCC_DATES.md')):
        c = [x.strip() for x in line.split('|')]
        if len(c) > 4 and c[1] == rel:
            crt0 = re.search(r'\d\d/\d\d/\d\d', c[3])
            src = re.findall(r'\d\d/\d\d/\d\d', c[4])
            key = lambda d: (int(d[6:]), int(d[:2]), int(d[3:5]))
            return (max(src, key=key) if src else '-'), (crt0.group(0) if crt0 else '-')
    return '?', '?'


def programs():
    out, seen = [], {}
    for line in open(COVERAGE):
        c = [x.strip() for x in line.split('|')]
        if len(c) < 7 or not c[1].startswith('`') or c[4] not in ('exact', 'partial'):
            continue
        m = re.match(r'binary (E\w+)', c[2])
        if not m:
            continue
        seg = m.group(1)[1] == '6'
        rel = c[1].strip('`')
        ino = os.stat(os.path.join(WROOT, rel)).st_ino
        if not linked(c[6], seg):
            continue
        if ino in seen:		# a hard link of a program already listed (INIT, GETTY): one row, the lower-case name
            k = seen[ino]
            if os.path.basename(out[k][0]).isupper() and not os.path.basename(rel).isupper():
                out[k] = (rel, seg, c[4], c[5], c[6])
            continue
        seen[ino] = len(out)
        out.append((rel, seg, c[4], c[5], c[6]))
    return out


def table(rows, seg, libs, M):
    res, members = [], []
    orders = dict(lib_orders(seg))
    for rel, _, status, cc, col in rows:
        path = os.path.join(WROOT, rel)
        L = [libs.get(x, {}) for x in linked(col, seg)]
        shipped = 'libc' in linked(col, seg)
        got = {}
        names = linked(col, seg)
        first = names[0] if names else 'libc'
        lname = ('slibc' if seg else 'libc') + ('-' + first if first != 'libc' else ' (shipped)')
        rank = {m: k for k, (m, _) in enumerate(orders.get(lname, []))}
        last = -1
        for _, mods, _, _ in walk(path, M, seg, progcfg(rel)):
            # equal code under two names (index, strchr): the one of the linked library that lies behind the member
            # before it in the archive order
            cand = [m for m in sorted(mods) if m in rank]
            behind = sorted((rank[m], m) for m in cand if rank[m] > last)
            if behind:
                mod = behind[0][1]
            elif cand:
                mod = cand[0]
            else:
                mod = next((m for l in L for m in sorted(mods) if m in l), None) or \
                    next((m for m in sorted(mods) if m in shipped_order(seg)), sorted(mods)[0])
            if mod in rank:
                last = max(last, rank[mod])
            vers = mods[mod]
            if mod in got:
                continue
            v = next((l[mod] for l in L if mod in l), None)
            if v is None and shipped:
                v = 's'
            if v is None or (v not in vers and not (v == 's' and 's' in vers)):
                v = '/'.join(sorted(vers))
            got[mod] = '%d:%s' % (len(got) + 1, v)
            if mod not in members:
                members.append(mod)
        src, crt0 = dates(rel)
        res.append((rel, src, crt0, status, cc, col, got))
    rank = {m: k for k, m in enumerate(shipped_order(seg))}
    members.sort(key=lambda m: (rank.get(m, len(rank)), m))
    key = lambda d: (int(d[6:]), int(d[:2]), int(d[3:5])) if re.match(r'\d\d/\d\d/\d\d$', d) else (99, 0, 0)
    # no crt0 date but sources date: at the top; neither: at the end; then crt0 date, sources date, compiler, library
    miss = lambda r: 2 if key(r[2])[0] == 99 and key(r[1])[0] == 99 else (0 if key(r[2])[0] == 99 else 1)
    res.sort(key=lambda r: (miss(r), key(r[2]), key(r[1]), r[4], r[5], r[0]))
    head = ['Program', 'sources', 'crt0', 'status', 'cc', 'library'] + members
    out = ['| ' + ' | '.join(head) + ' |', '|' + '---|' * len(head)]
    for rel, src, crt0, status, cc, col, got in res:
        out.append('| ' + ' | '.join([rel, src, crt0, status, cc, col] + [got.get(m, '') for m in members]) + ' |')
    return out


def main():
    a = sys.argv[1:]
    dest = os.path.join(TOP, 'host', 'LIBC_MEMBERS.md')
    if a[:1] == ['-o']:
        dest = a[1]
    P = programs()
    txt = ['# The libc members of the reconstructed programs (generated)', '',
           'Generated by `host/recon/libcmatrix.py` from `src/COVERAGE.md`, `host/OLDCC_DATES.md`, the original binaries and',
           'the library Makefiles; do not edit by hand. Per program: the newest SCCS date of its own sources, the crt0 stamp, the',
           'status, the compiler and the libraries of the build, then per member the version linked: `0_n` the module version',
           'of src/lib/oldlibc (oldslibc), `s` the member of the shipped library (built from src/lib/libc, or extracted from',
           '/lib/slibc.a with ar), `v12` an object of its own in oldslibc, `a/b` the versions that fit where the linked library',
           'does not decide; the number in front is the position of the member in the program\'s libc part (its link order).',
           'The member columns stand in the order of the shipped archive (/lib/libc.a, /lib/slibc.a), members it lacks at the',
           'end. Programs sorted by: those without a crt0 date but with a sources date first, those with neither last, the rest by',
           'crt0 date; then in every group by sources date, compiler and library. Behind each table the member order of every',
           'library the build makes.', '',
           '## libc (nonsegmented)', '']
    txt += table([p for p in P if not p[1]], False, libs_nonseg(), objs(False))
    txt += ['', '### The libraries of the build (libc)', '']
    txt += order_table(False)
    txt += ['', '## slibc (segmented)', '']
    txt += table([p for p in P if p[1]], True, libs_seg(), objs(True))
    txt += ['', '### The libraries of the build (slibc)', '']
    txt += order_table(True)
    open(dest, 'w').write('\n'.join(txt) + '\n')
    print('%s: %d libc, %d slibc programs' % (dest, sum(not p[1] for p in P), sum(p[1] for p in P)))


if __name__ == '__main__':
    main()
