#!/usr/bin/env python3
"""matrixrun.py - the switch matrix of every compiler version (increment 165, steps 3 and 4).

Usage:
  matrixrun.py run --log DIR [-j N] [VERSION ...]
        each switch of each version taken out alone and every module of that version made again with that pass
        (host/recon/matrixstage.py: through the store); per switch and module the functions that are no longer those
        of the build; writes host/recon/matrix/VERSION.json. VERSION: the name of a driver (ccv1r, sccvc ...), default
        every version that has a switch.

What is measured, from host/recon/matrixfind.py (nothing by hand): the versions, the pass builds each one runs, their
switches and where each acts. A switch acts in one or more pass builds of a version; the variant takes it out of all of
them at once (owner 2026-11-29) and leaves the others as they are:
  - a switch of the -D of the rule: the compile calls of that pass build without that -D;
  - a switch defined in a header (codgen/oldcc.h): the compile calls of that pass build in a copy of the files they read,
    the header there without the line of that #define (the switches derived from it follow).
The pass binary of the variant comes out of the build graph of the log (its objects, its ld) like any other file. A pass
build that does not build without the switch ends that switch ("does not build alone", with the error).

The modules of a version: the objects that a link or an archive of the build takes in and that a compile call of that
version made (a module of ex: the object of cas behind shrink.sh), reached from an installed file; a driver that
compiles and links (ccvz -o local local.c) gives its object. Every installed file is exact (checkall), so the build is
the original: a function of a variant is "lost" when its bytes or relocations differ from the build's; its lines are
the instructions that differ (a diff of the disassembly). The data of a module are compared as one unit "(data)".

The work: first every pass variant (a pool of N), then every module with all its switches (a pool of N; the largest
module first, inside it the switches of the later pass first: popt, codgen, cparse, cas). Every stage is looked up in the
store; a run that breaks goes on where it was (the store keeps every stage and every comparison).
"""
import concurrent.futures
import difflib
import json
import os
import shutil
import sys
import threading
import time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(REPO, 'host', 'tools'))
import matrixfind       # noqa: E402
import matrixstage as ms  # noqa: E402
from sout import SOut   # noqa: E402
import z8k              # noqa: E402

OUTDIR = os.path.join(HERE, 'matrix')
STAGE_ORDER = ['cas', 'popt', 'codgen', 'cparse', 'gopt', 'cpp']


# ---------------------------------------------------------------- the variants

def tree_of(log_build):
    """the root of the tree the log was built in (the directory above src/ of its calls)"""
    for r in log_build.recs:
        if '/src/' in r['cwd']:
            return r['cwd'][:r['cwd'].index('/src/')]
    raise SystemExit('no call of the log below a src/')


def stale(tree, files):
    """the files of the git tree that differ from the tree of the log (the log must be made again)"""
    out = []
    for f in files:
        a, b = os.path.join(REPO, f), os.path.join(tree, f)
        if not os.path.isfile(b) or ms.sha_file(a) != ms.sha_file(b):
            out.append(f)
    return out


def variant_edit(store, tree, build, sw):
    """the edit of the compile calls of a pass build that takes switch sw out: a function module -> module"""
    bdir = os.path.join(tree, build['dir'])
    info = build['switches'][sw]
    if info['from'] == '-D':
        def edit(m):
            if m['cwd'] != bdir:
                return m
            return dict(m, args=[a for a in m['args'] if a != '-D' + sw and not a.startswith('-D%s=' % sw)])
        return edit
    # a copy of the files the build reads, the header without the line of the #define
    hdr, line = info['from'].rsplit(':', 1)
    key = ms.key_of({'files': {f: ms.sha_file(os.path.join(tree, f)) for f in build['files']}, 'drop': info['from']})
    v = os.path.join(store.d, 'tree', key)
    if not os.path.isdir(v):
        t = v + '.%d.%d' % (os.getpid(), threading.get_ident())
        for f in build['files']:
            if f.startswith('..'):            # a header of the root (/usr/include): the guest reads it there
                continue
            dst = os.path.join(t, f)
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copyfile(os.path.join(tree, f), dst)
        lines = open(os.path.join(t, hdr)).read().split('\n')
        if not lines[int(line) - 1].lstrip().startswith('#') or sw not in lines[int(line) - 1]:
            raise SystemExit('%s: line %s is not the #define of %s' % (hdr, line, sw))
        lines[int(line) - 1] = ''
        open(os.path.join(t, hdr), 'w').write('\n'.join(lines))
        os.makedirs(os.path.join(t, build['dir']), exist_ok=True)
        try:
            os.rename(t, v)
        except OSError:                       # another thread made the same copy first
            shutil.rmtree(t)
    vdir = os.path.join(v, build['dir'])
    os.makedirs(vdir, exist_ok=True)          # one copy serves every build of the same files (v0, v0a, v0p)

    def edit(m):
        if m['cwd'] != bdir:
            return m
        return dict(m, cwd=vdir)
    return edit


def pass_binary(b, tree, build):
    """(call, path) of the binary the pass build made: the last call that wrote it"""
    p = os.path.join(tree, build['dir'], os.path.basename(build['paths'][0]))
    w = b.writes.get(p)
    if not w:
        raise SystemExit('%s: not in the log' % p)
    return w[-1][0], p


def make_variant(b, tree, build, sw):
    """{guest path: host file} of the pass build without sw, or an error text"""
    edit = variant_edit(b.store, tree, build, sw)
    b.last_error = None
    j, p = pass_binary(b, tree, build)
    h = b.recs[j]['out'][p]
    n = b.node(j, p, {}, {}, edit=edit)
    if n is None:
        return None, b.last_error or 'the pass does not build'
    if n == h:
        return {}, None                   # the same binary: the switch changes nothing in this build
    return {g: b.store.blob(n) for g in build['paths']}, None


# ---------------------------------------------------------------- the modules of a version

def units(b, install):
    """{(call, path): (name, version)} of the modules reached from the installed files: an object a link or an archive
    takes in, by the call that wrote it there; a driver that compiles and links: ('link', call)"""
    out, seen = {}, set()
    tree = tree_of(b)

    def walk(j, p):
        if (j, p) in seen:
            return
        seen.add((j, p))
        r = b.recs[j]
        if r['i'] in b.links:
            out[('link', j)] = (os.path.relpath(p, tree), r['tool'])
        for q, hi in r['in'].items():
            src = b.source(q, hi, j)
            if src is None:
                continue
            # a call that takes objects in: a link, ar, a script that makes an archive (mklib.sh: it copies each member
            # under another name first, so the member's own call is known by the script's arguments only)
            takes = r['tool'] in ('ld', 'sld', 'gld', 'sldo', 'ar') or j in b.links or \
                (r['tool'] == 'sh' and any(x.endswith('.a') for x in r['out']))
            if q.endswith('.o') and takes:
                v = version_of(b, *src)
                if v:
                    out[src] = (os.path.relpath(q, tree), v)
            walk(*src)
    for dp, dn, fn in os.walk(install):
        for f in fn:
            q = os.path.join(dp, f)
            if not os.path.isfile(q) or os.path.islink(q):
                continue
            h = ms.sha_file(q)
            if h in b.prod:
                r, p = b.prod[h]
                walk(r['i'], p)
    return out


def version_of(b, j, p, depth=0):
    """the compiler that made the output p of call j: the module call under it (through cas, sh of ex)"""
    r = b.recs[j]
    if j in b.mods:
        return r['tool']
    if depth > 6 or not (r['tool'] in ('cas', 'as', 'sh') or (ms.COMPILERS.match(r['tool']) and '-c' in r['args'])):
        return None
    for q, hi in r['in'].items():
        src = b.source(q, hi, j)
        if src:
            v = version_of(b, src[0], src[1], depth + 1)
            if v:
                return v
    return None


# ---------------------------------------------------------------- comparison of two objects

def functions(data):
    """[(name, text of the disassembly lines, bytes, relocations)] of each function of an object, and the data unit"""
    o = SOut(data)
    seg = (o.magic >> 8) == 0xE6
    syms = sorted({(y['value'], y['name']) for y in o.symbols if y['type'] & 0x1F == 2})
    out = []
    for i, kind, off, size in o.section_ranges():
        body = o.image[off:off + size]
        rel = o.reloc[off:off + size]
        if kind == 'data':
            out.append(('(data)', None, body, rel))
            continue
        starts = [(v, n) for v, n in syms if 0 <= v < size] or [(0, '(text)')]
        if starts[0][0] != 0:
            starts.insert(0, (0, '(text)'))
        for k, (v, n) in enumerate(starts):
            e = starts[k + 1][0] if k + 1 < len(starts) else size
            out.append((n, (body, v, e, seg), body[v:e], rel[v:e]))
    return out


def disasm(spec):
    body, lo, hi, seg = spec
    buf = z8k.Buf(body, 0)
    pc, lines = lo, []
    while pc < hi:
        i = z8k.decode(buf, pc, seg)
        if not i or i.end > hi:
            lines.append('.word %04x' % buf.w(pc) if pc + 2 <= len(body) else '.byte')
            pc += 2
            continue
        lines.append(z8k.text(i))
        pc = i.end
    return lines


def compare(store, base, var):
    """{function: lines} of the functions of the object var that differ from base (a function missing on one side:
    all its lines); cached in the store by the two sha1"""
    key = ms.key_of({'compare': base, 'with': var})
    hit = store.get(key)
    if hit is not None:
        return hit['diff']
    fa = {n: x for n, *x in functions(open(store.blob(base), 'rb').read())}
    fb = {n: x for n, *x in functions(open(store.blob(var), 'rb').read())}
    diff = {}
    for n in sorted(set(fa) | set(fb)):
        a, b = fa.get(n), fb.get(n)
        if a and b and a[1] == b[1] and a[2] == b[2]:
            continue
        if n == '(data)' or not a or not b:
            spec = (a or b)[0]
            diff[n] = len(disasm(spec)) if spec else max(len((a or b)[1]), 1) // 2
            continue
        la, lb = disasm(a[0]), disasm(b[0])
        sm = difflib.SequenceMatcher(None, la, lb, autojunk=False)
        k = sum(max(i2 - i1, j2 - j1) for t, i1, i2, j1, j2 in sm.get_opcodes() if t != 'equal')
        diff[n] = k or 1                  # the same instructions, other relocations or bytes: one line
    store.set(key, {'diff': diff})
    return diff


# ---------------------------------------------------------------- the run

def run(argv):
    log, jobs, only = None, os.cpu_count() or 2, set()
    while argv:
        a = argv.pop(0)
        if a == '--log':
            log = argv.pop(0)
        elif a == '-j':
            jobs = int(argv.pop(0))
        else:
            only.add(a)
    if not log:
        sys.exit('run: --log DIR')
    t0 = time.time()
    install = os.path.realpath(os.path.join(log, 'install'))
    oldroot = os.environ.get('OLDROOT') or os.path.join(os.path.dirname(install), 'oldroot')
    store = ms.Store(more=[os.path.join(log, 'store')])
    b = ms.Build(os.path.join(log, 'build.log'), store, oldroot)
    tree = tree_of(b)
    data = matrixfind.find()
    B, V = data['builds'], data['versions']
    files = sorted(f for f in {f for x in B.values() for f in x['files'] + x['sources']} if not f.startswith('..'))
    st = stale(tree, files)
    if st:
        sys.exit('the build log is older than the sources (%s ...): make it again' % ' '.join(st[:3]))
    vers = sorted(v for v in V if (not only or v in only) and switches_of(V[v], B))
    # the switches: (switch) -> [pass builds of the version where it acts]
    want = {}
    for v in vers:
        for sw, bl in switches_of(V[v], B).items():
            want.setdefault((sw, tuple(sorted(bl))), set()).add(v)
    print('%d versions, %d switch variants' % (len(vers), len(want)), flush=True)

    def build_one(item):
        (sw, bl), _ = item
        passes = {}
        for k in bl:
            try:
                p, e = make_variant(b, tree, B[k], sw)
            except Exception as x:          # one variant, not the run
                p, e = None, '%s: %r' % (type(x).__name__, x)
            if e:
                return item, None, '%s: %s' % (B[k]['dir'], e)
            passes.update(p)
        return item, passes, None
    variants = {}
    with concurrent.futures.ThreadPoolExecutor(jobs) as ex:
        for (key, vs), passes, err in ex.map(build_one, sorted(want.items())):
            variants[key] = (passes, err, vs)
    print('variants built: %d (%d do not build alone) %.0f s' % (len(variants), sum(1 for x in variants.values() if x[1]),
                                                                time.time() - t0), flush=True)
    for (sw, bl), (passes, err, vs) in sorted(variants.items()):
        if err:
            print('  %s does not build alone: %s' % (sw, err[:300]), flush=True)
    us = units(b, install)
    work = {}
    for h, (name, v) in us.items():
        if v not in vers:
            continue
        sws = [k for k, (p, e, vs) in variants.items() if v in vs and not e]
        if sws:
            work[h] = (name, v, sorted(sws, key=lambda k: min(STAGE_ORDER.index(B[x]['stage']) for x in k[1])))
    print('modules: %d' % len(work), flush=True)

    def size(u):
        if u[0] == 'link':
            return 0
        p = store.blob(b.recs[u[0]]['out'][u[1]])
        return os.path.getsize(p) if p else 0

    def measure(item):
        h, (name, v, sws) = item
        res = {}
        for k in sws:
            passes = variants[k][0]
            if not passes:
                res[k[0]] = {}
                continue
            try:
                base, new = unit_objects(b, h, passes)
            except Exception as x:          # one module, not the run
                print('error %s %s: %r' % (name, k[0], x), flush=True)
                base, new = None, None
            if new is None:
                res[k[0]] = {'(error)': 0}
            elif new == base:
                res[k[0]] = {}
            else:
                res[k[0]] = compare(store, base, new)
        return h, name, v, res
    out = {v: {'version': v, 'switches': {}, 'modules': {}} for v in vers}
    for (sw, bl), (passes, err, vs) in variants.items():
        for v in vs:
            out[v]['switches'][sw] = {'builds': [B[x]['dir'] for x in bl], 'from': [B[x]['switches'][sw]['from'] for x in bl],
                                      'error': err, 'same_binary': passes == {} and not err}
    with concurrent.futures.ThreadPoolExecutor(jobs) as ex:
        for h, name, v, res in ex.map(measure, sorted(work.items(), key=lambda x: -size(x[0]))):
            out[v]['modules'][name] = res
    os.makedirs(OUTDIR, exist_ok=True)
    commit = os.popen('git -C %s rev-parse --short HEAD' % REPO).read().strip()
    for v, d in out.items():
        d['commit'] = commit
        d['defined_not_used'] = sorted(unused_of(V[v], B))
        with open(os.path.join(OUTDIR, v + '.json'), 'w') as f:
            json.dump(d, f, indent=1, sort_keys=True)
        lost = {}
        for mname, res in d['modules'].items():
            for sw, fns in res.items():
                lost.setdefault(sw, 0)
                lost[sw] += len(fns)
        print('%-7s %d switches, %d modules; witnesses: %s' % (v, len(d['switches']), len(d['modules']),
                                                             ' '.join('%s %d' % (s, n) for s, n in sorted(lost.items()))))
    print('%.0f s' % (time.time() - t0))


def unit_objects(b, u, passes):
    """the object of a module in the build and with the passes of a variant (sha1, sha1 or None)"""
    if u[0] == 'link':                        # a driver that compiles and links: its own object
        m = b.links[u[1]]
        root = ms.tool_root(m['version'], b.oldroot)
        base = ms.compile_module(b.store, root, m, {}, link=[])[1]
        new = ms.compile_module(b.store, root, m, passes, link=[])[1]
        return base, new
    j, p = u
    return b.recs[j]['out'][p], b.node(j, p, passes, {})


def switches_of(ver, B):
    """{switch: [pass builds of the version where it acts]}, not the selectors, derived switches, constants"""
    out = {}
    for stage, k in ver['builds'].items():
        if not k:
            continue
        x = B[k]
        x['stage'] = stage
        hdrs = {s['from'].rsplit(':', 1)[0] for s in x['switches'].values() if s['from'] != '-D'}
        for sw, s in x['switches'].items():
            if matrixfind.SELECTOR.match(sw) or 'under' in s:
                continue
            if matrixfind.acts_in(s['acts'], hdrs):
                out.setdefault(sw, []).append(k)
    return out


def unused_of(ver, B):
    out = set()
    for stage, k in ver['builds'].items():
        if not k:
            continue
        x = B[k]
        hdrs = {s['from'].rsplit(':', 1)[0] for s in x['switches'].values() if s['from'] != '-D'}
        for sw, s in x['switches'].items():
            if not matrixfind.SELECTOR.match(sw) and not matrixfind.acts_in(s['acts'], hdrs):
                out.add(sw)
    return out


def main():
    if sys.argv[1:2] == ['run']:
        return run(sys.argv[2:])
    sys.exit(__doc__)


if __name__ == '__main__':
    main()
