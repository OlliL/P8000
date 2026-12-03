#!/usr/bin/env python3
"""matrixrun.py - the switch matrix of every compiler version (increment 165, steps 3 and 4).

Usage:
  matrixrun.py check [--log DIR]
        no measurement: the versions, their switches (and with --log the modules) found now against the tables; a row
        whose pass builds read other sources than at its measurement is reported too
  matrixrun.py run --log DIR [-j N] [VERSION ...]
        each switch of each version taken out alone and every module of that version made again with that pass
        (host/recon/matrixstage.py: through the store); per switch and module the functions that are no longer those
        of the build; writes host/recon/matrix/VERSION.json. VERSION: the name of a driver (ccv1r, sccvc ...), default
        every version that has a switch. Writes host/OLDCC_SWITCHES_VERSION.md from it, and host/OLDCC_SWITCHES.md: every
        switch against every version (those active without a witness, those with a witness in some versions only).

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
import re
import shutil
import sys
import tempfile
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
# a variant that links but cannot run: the text of a nonsegmented program over 65280 bytes gets sg_code 0 (ld) and the pass hangs
NOROOM = {'OLD_DNR': 'the text of the vc scodgen is over 65280 bytes without it (sg_code 0): it hangs'}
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
            # a call that takes objects in: a link, ar, a script that makes an archive of its object arguments (mklib.sh:
            # it copies each member under another name first, so the member's own call is known by the script's
            # arguments only)
            takes = r['tool'] in ('ld', 'sld', 'gld', 'sldo', 'ar') or j in b.links or \
                (r['tool'] == 'sh' and r['out'] and any(x.endswith('.o') for x in r['in']))   # mklib.sh, mkar.sh (LIB1)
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
                continue
            if open(q, 'rb').read(2) == b'\xff\x65':
                # an archive whose headers were set after ar (the dates of the original): its members, each by the
                # call that wrote its contents
                import war
                for m in war.members(open(q, 'rb').read()):
                    hm = ms.sha_bytes(m['body'])
                    if hm in b.prod:
                        r, p = b.prod[hm]
                        v = version_of(b, r['i'], p)
                        if v:
                            out[(r['i'], p)] = (os.path.relpath(p, tree), v)
                        walk(r['i'], p)
                continue
            # patched after the build (local, getud: the scratch name of the original): the one call of a compiler or
            # linker that wrote a file of its name (matrixfind.py: "by name")
            c = {(r['i'], x) for r in b.recs for x in r['out'] if os.path.basename(x) == f and
                 (ms.COMPILERS.match(r['tool']) or r['tool'] in ('cc', 'scc', 'ld', 'sld', 'gld', 'sldo'))}
            if len(c) == 1:
                walk(*c.pop())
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


# ---------------------------------------------------------------- comparison of two modules

def globalize(store, h):
    """the assembler source h with every label of a name global (_delay1: -> _delay1::): the object of it has a symbol
    for every function, the static ones too (owner 2026-11-29); only for the measurement"""
    key = ms.key_of({'globalize': h})
    hit = store.get(key)
    if hit is not None:
        return hit['out']
    text = open(store.blob(h), 'rb').read()
    out = re.sub(rb'(?m)^(_\w+):(?!:)', rb'\1::', text)
    with tempfile.NamedTemporaryFile(delete=False) as f:
        f.write(out)
    try:
        g = store.put(f.name)
    finally:
        os.remove(f.name)
    store.set(key, {'out': g})
    return g


def measure_object(store, root, cas, asm, passes):
    """the object of the measurement: the assembler source asm with global labels, assembled by cas (guest path; the
    cas of the variant when passes has one: a switch of the old cas acts behind the .s)"""
    g = globalize(store, asm)
    rc, after, err = ms.run(store, root, cas, ['-u', '-o', '/tmp/m.o', '/tmp/m.s'], {'m.s': g}, passes)
    return after.get('m.o') if rc == 0 else None


def functions(data):
    """{name: lines} of each function of an object, and '(data)': its words. Normal form (owner 2026-11-29: moved data
    and moved functions are no change of the code): a word with a relocation to the module itself (text, data, bss)
    shows its kind only, a word with an external relocation its name; a relative jump or call to another function
    shows that function and the offset in it"""
    o = SOut(data)
    seg = (o.magic >> 8) == 0xE6
    syms = sorted({(y['value'], y['name']) for y in o.symbols if y['type'] & 0x1F == 2})
    out = {}
    for i, kind, off, size in o.section_ranges():
        body = bytearray(o.image[off:off + size])
        rel = o.reloc[off:off + size]
        note = {}
        for k in range(0, size - 1, 2):
            rw = (rel[k] << 8) | rel[k + 1] if k + 1 < len(rel) else 0
            if rw and not rw & 8:
                note[k] = 'r%x' % rw
                body[k] = body[k + 1] = 0
            elif rw:
                y = o.symidx.get(rw >> 4)
                note[k] = 'x%x:%s' % (rw & 0xF, y['name'] if y else rw >> 4)
        if kind == 'data':
            out['(data)'] = tuple((note.get(k), body[k], body[k + 1] if k + 1 < size else None)
                                  for k in range(0, size, 2))
            continue
        starts = [(v, n) for v, n in syms if 0 <= v < size]
        if not starts or starts[0][0] != 0:
            starts.insert(0, (0, '(text)'))
        bounds = [(v, starts[k + 1][0] if k + 1 < len(starts) else size, n) for k, (v, n) in enumerate(starts)]
        for v, e, n in bounds:
            out[n] = tuple(lines(bytes(body), v, e, seg, note, bounds))
    return out


def lines(body, lo, hi, seg, note, bounds):
    """the normal form of the instructions of body[lo:hi] (see functions())"""
    buf = z8k.Buf(body, 0)
    pc, out = lo, []
    while pc < hi:
        i = z8k.decode(buf, pc, seg)
        if not i or i.end > hi:
            out.append('.word %04x %s' % (buf.w(pc), note.get(pc, '')) if pc + 2 <= len(body) else '.byte')
            pc += 2
            continue
        ops = []
        if i.mn == 'epu':                     # a floating point instruction: its words are the instruction
            ops.append(' '.join('%04x' % w for w in i.words))
        for op in i.ops:
            if op.kind == 'rel' and lo <= op.a < hi:
                ops.append('.+%d' % (op.a - lo))      # inside the function: from its start
            elif op.kind == 'rel':
                f = next(((v, n) for v, e, n in bounds if v <= op.a < e), None)
                ops.append('%s+%d' % (f[1], op.a - f[0]) if f else '?')
            else:
                t = z8k.op_text(op, i)
                if t:
                    ops.append(t)
        x = [note[k] for k in range(i.pc, i.end, 2) if k in note]
        out.append(i.mn + ('\t' + ','.join(ops) if ops else '') + (' ' + ' '.join(x) if x else ''))
        pc = i.end
    return out


def compare(store, base, var):
    """{function: lines} of the functions of the measurement object var that differ from base in their normal form
    (a function on one side only: all its lines; the data: its differing words); cached by the two sha1"""
    key = ms.key_of({'compare': base, 'with': var, 'v': 5})
    hit = store.get(key)
    if hit is not None:
        return hit['diff']
    fa = functions(open(store.blob(base), 'rb').read())
    fb = functions(open(store.blob(var), 'rb').read())
    diff = {}
    for n in sorted(set(fa) | set(fb)):
        a, b = fa.get(n, ()), fb.get(n, ())
        if a == b:
            continue
        if n == '(data)':
            diff[n] = sum(1 for x, y in zip(a, b) if x != y) + abs(len(a) - len(b))
            continue
        sm = difflib.SequenceMatcher(None, a, b, autojunk=False)
        diff[n] = sum(max(i2 - i1, j2 - j1) for t, i1, i2, j1, j2 in sm.get_opcodes() if t != 'equal')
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
            if sw in NOROOM and B[k]['dir'].endswith('segvc'):
                return item, None, '%s: %s' % (B[k]['dir'], NOROOM[sw])
            try:
                p, e = make_variant(b, tree, B[k], sw)
            except Exception as x:          # one variant, not the run
                p, e = None, '%s: %r' % (type(x).__name__, x)
            if e:
                # no path of this machine in the data: the tree of the store is the root of the paths
                e = re.sub(r'\S*?/tree/(?:[0-9a-f]{40}|WEGA)/', '', e)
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
                ob = ov = None
                base, new = unit_asm(b, h, passes)
                cas = V[v]['stages']['cas']
                if new is not None and (new != base or cas in passes):
                    root = ms.tool_root(v, b.oldroot)
                    ob, ov = measure_object(store, root, cas, base, {}), measure_object(store, root, cas, new, passes)
                    if ob is None or ov is None:
                        new = None
            except Exception as x:          # an error of this tool: one module, not the run; not a witness
                print('error %s %s: %r' % (name, k[0], x), flush=True)
                res[k[0]] = {'(tool error)': 0}
                continue
            if new is None:                   # the module does not compile without the switch: a witness
                res[k[0]] = {'(error)': 0}
            elif ob is None or ob == ov:      # the same cas input and cas, or the same object
                res[k[0]] = {}
            else:
                res[k[0]] = compare(store, ob, ov)
        return h, name, v, res
    out = {v: {'version': v, 'switches': {}, 'modules': {}} for v in vers}
    for (sw, bl), (passes, err, vs) in variants.items():
        for v in vs:
            out[v]['switches'][sw] = {'builds': [B[x]['dir'] for x in bl], 'from': [B[x]['switches'][sw]['from'] for x in bl],
                                      'error': err, 'same_binary': passes == {} and not err,
                                      'sources': sources_key(B, bl)}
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
        write_table(d)
        lost = {}
        for mname, res in d['modules'].items():
            for sw, fns in res.items():
                lost.setdefault(sw, 0)
                lost[sw] += len(fns)
        print('%-7s %d switches, %d modules; witnesses: %s' % (v, len(d['switches']), len(d['modules']),
                                                             ' '.join('%s %d' % (s, n) for s, n in sorted(lost.items()))))
    write_overview()
    print('%.0f s' % (time.time() - t0))


def unit_asm(b, u, passes):
    """the assembler source of a module (the input of its cas), in the build and with the passes of a variant"""
    if u[0] == 'link':                        # a driver that compiles and links: its own object
        m = b.links[u[1]]
        root = ms.tool_root(m['version'], b.oldroot)
        x, y = [], []
        ms.compile_module(b.store, root, m, {}, link=[], asm=x)
        ms.compile_module(b.store, root, m, passes, link=[], asm=y)
        return (x or [None])[0], (y or [None])[0]
    return asm_of(b, u[0], u[1], {}, {}), asm_of(b, u[0], u[1], passes, {})


def asm_of(b, j, p, passes, memo):
    """the cas input behind the output p of call j: a module's from its stages, else the .s the call assembled (ex:
    ccv0a -c x.s, the x.s of shrink.sh) made again"""
    r = b.recs[j]
    if j in b.mods:
        x = []
        ms.compile_module(b.store, ms.tool_root(r['tool'], b.oldroot), b.mods[j], passes, asm=x)
        return x[0] if x else None
    for q, hi in r['in'].items():
        if q.endswith('.s'):
            src = b.source(q, hi, j)
            return hi if src is None else b.node(src[0], src[1], passes, memo)
    return None


def sources_key(B, bl):
    """the key of the sources of the pass builds bl (every file of the git tree they read): a row is stale when it moves"""
    return ms.key_of({f: ms.sha_file(os.path.join(REPO, f)) for k in sorted(bl) for f in B[k]['files'] + B[k]['sources']
                      if not f.startswith('..')})


def table_path(v):
    return os.path.join(REPO, 'host', 'OLDCC_SWITCHES_%s.md' % v)


def write_table(d):
    """host/OLDCC_SWITCHES_VERSION.md from the data of a run"""
    v = d['version']
    wit = {}
    for m, res in d['modules'].items():
        for sw, fns in res.items():
            for fn, n in fns.items():
                wit.setdefault(sw, []).append((m, fn, n))
    L = ['# The switches of %s and the functions that need them' % v, '',
         'Generated by `host/recon/matrixrun.py run` (increment 165), do not edit. What a switch does: `OLDCC.md`.', '',
         'Each switch of the pass builds of %s taken out alone (out of every pass build where it acts), every module of the '
         'version made again with that pass and compared with the build function by function. Every module is exact '
         '(checkall), so the build is the original: a function is "lost" when it differs without the switch; nothing can be '
         'gained. The comparison is on the code: a word that points into the module itself shows its kind only, a jump or '
         'call to another function its name (moved data or functions are no change); the data of a module are the row '
         '"(data)". Lines: the instructions (data: words) that differ.' % v, '',
         'Measured at commit %s on %d modules (table C).' % (d['commit'], len(d['modules'])), '',
         '## A: the switches', '', '| Switch | Pass builds | Lost functions | Data | Modules that do not compile | Lines | Note |',
         '|---|---|---|---|---|---|---|']
    for sw in sorted(d['switches']):
        x = d['switches'][sw]
        w = wit.get(sw, [])
        fn = [y for y in w if y[1] not in ('(data)', '(error)', '(tool error)')]
        dat = [y for y in w if y[1] == '(data)']
        err = [y for y in w if y[1] == '(error)']
        note = ('does not build alone: ' + x['error'].split(': ', 1)[-1][:120].replace('|', '/')) if x['error'] else \
            ('the pass binary is the same without it' if x['same_binary'] else '')
        L.append('| %s | %s | %s | %s | %s | %d | %s |' % (
            sw, ' '.join(b.split('/')[3] + ':' + b.split('/')[-1] for b in x['builds']),
            len(fn) if not x['error'] else '-', len(dat) if not x['error'] else '-', len(err) if not x['error'] else '-',
            sum(y[2] for y in fn + dat), note))
    if d.get('defined_not_used'):
        L += ['', 'Defined, not used (no branch the pass builds compile tests them): %s.' % ', '.join(d['defined_not_used'])]
    L += ['', '## B: the witnesses', '', '| Switch | Module | Function | Lines |', '|---|---|---|---|']
    for sw in sorted(wit):
        for m, fn, n in sorted(wit[sw]):
            L.append('| %s | %s | %s | %s |' % (sw, m, fn.lstrip('_') if fn.startswith('_') else fn,
                                                 'does not compile' if fn == '(error)' else n))
    L += ['', '## C: the modules of %s' % v, '', ', '.join('`%s`' % m for m in sorted(d['modules'])), '']
    with open(table_path(v), 'w') as f:
        f.write('\n'.join(L))


def cell(d, sw):
    """the witnesses of switch sw in the data d of a version: lost functions (+ data rows), 'x' does not build alone,
    '' not a switch of that version"""
    if sw not in d['switches']:
        return None
    if d['switches'][sw]['error']:
        return 'x'
    f = sum(1 for r in d['modules'].values() for n in r.get(sw, {}) if n not in ('(data)', '(error)', '(tool error)'))
    k = sum(1 for r in d['modules'].values() if '(data)' in r.get(sw, {}))
    e = sum(1 for r in d['modules'].values() if '(error)' in r.get(sw, {}))
    out = '+'.join(x for x in ('%d' % f if f else '', '%dd' % k if k else '', '%de' % e if e else '') if x)
    return out or '0'


def write_overview():
    """host/OLDCC_SWITCHES.md: every switch against every version, from host/recon/matrix/*.json"""
    D = {f[:-5]: json.load(open(os.path.join(OUTDIR, f))) for f in sorted(os.listdir(OUTDIR)) if f.endswith('.json')}
    # the columns: each version next to the one it shares the most switches with (a chain from the largest)
    left = sorted(D, key=lambda v: (-len(D[v]['switches']), v))
    order = [left.pop(0)]
    while left:
        last = set(D[order[-1]]['switches'])
        nxt = max(left, key=lambda v: (len(last & set(D[v]['switches'])), -left.index(v)))
        order.append(nxt)
        left.remove(nxt)
    sws = sorted({sw for d in D.values() for sw in d['switches']})
    rows, never, mixed = [], [], []
    for sw in sws:
        c = {v: cell(D[v], sw) for v in order}
        act = [v for v in order if c[v] is not None and c[v] != 'x']
        wit = [v for v in act if c[v] != '0']
        if act and not wit:
            never.append((sw, act))
        elif wit and len(wit) < len(act):
            mixed.append((sw, wit, [v for v in act if v not in wit]))
        rows.append('| %s | %s |' % (sw, ' | '.join(c[v] or '' for v in order)))
    L = ['# The switches of every version', '',
         'Generated by `host/recon/matrixrun.py run` (increment 165) from `host/recon/matrix/*.json`, do not edit. One row '
         'per switch, one column per version (the tables of each version: `OLDCC_SWITCHES_<VERSION>.md`). A cell: the '
         'functions that are lost without the switch, `+Nd` the modules whose data change, `+Ne` the modules that do not '
         'compile without it (the strongest witness: gopt quads2.c without `OLD_D2TC`); `0` a switch of the version '
         'without a witness; `x` its pass builds do not build without it; empty: not a switch of that version. The '
         'witnesses are those of the modules of each version (table C of its table): a 0 means "no module of this '
         'version needs it". Columns: each version next to the one it shares the most switches with.', '',
         '| Switch | %s |' % ' | '.join(order), '|---|%s' % ('---|' * len(order))] + rows
    L += ['', '## Active, but without a witness in every version that has it', '',
          '| Switch | Versions (active, no witness) |', '|---|---|']
    L += ['| %s | %s |' % (sw, ' '.join(a)) for sw, a in never]
    L += ['', '## A witness in some versions, none in others that have it too', '',
          '| Switch | Witnesses in | None in |', '|---|---|---|']
    L += ['| %s | %s | %s |' % (sw, ' '.join('%s (%s)' % (v, cell(D[v], sw)) for v in w), ' '.join(n)) for sw, w, n in mixed]
    with open(os.path.join(REPO, 'host', 'OLDCC_SWITCHES.md'), 'w') as f:
        f.write('\n'.join(L) + '\n')


def check(argv):
    """no measurement: the versions, switches and modules found now against the data of the last run"""
    log = argv[argv.index('--log') + 1] if '--log' in argv else None
    data = matrixfind.find()
    B, V = data['builds'], data['versions']
    bad = []
    vers = sorted(v for v in V if switches_of(V[v], B))
    for f in sorted(os.listdir(OUTDIR)) if os.path.isdir(OUTDIR) else []:
        if f.endswith('.json') and f[:-5] not in vers:
            bad.append('%s: no longer a version with switches' % f[:-5])
    us = None
    if log:
        store = ms.Store(more=[os.path.join(log, 'store')])
        install = os.path.realpath(os.path.join(log, 'install'))
        b = ms.Build(os.path.join(log, 'build.log'), store, os.path.join(os.path.dirname(install), 'oldroot'))
        us = units(b, install)
    for v in vers:
        p = os.path.join(OUTDIR, v + '.json')
        if not os.path.exists(p):
            bad.append('%s: not measured' % v)
            continue
        d = json.load(open(p))
        now = switches_of(V[v], B)
        for sw in sorted(set(now) - set(d['switches'])):
            bad.append('%s %s: new switch, not in the table' % (v, sw))
        for sw in sorted(set(d['switches']) - set(now)):
            bad.append('%s %s: in the table, no longer a switch' % (v, sw))
        for sw in sorted(set(now) & set(d['switches'])):
            if d['switches'][sw].get('sources') != sources_key(B, now[sw]):
                bad.append('%s %s: the sources of its pass builds changed since %s' % (v, sw, d['commit']))
        if not os.path.exists(table_path(v)):
            bad.append('%s: %s missing' % (v, os.path.basename(table_path(v))))
        if us is not None:
            mods = {n for n, x in us.values() if x == v}
            for m in sorted(mods - set(d['modules'])):
                bad.append('%s: module %s not in the table' % (v, m))
            for m in sorted(set(d['modules']) - mods):
                bad.append('%s: module %s of the table no longer built' % (v, m))
    for x in bad:
        print(x)
    print('matrix check: %s' % ('%d differences' % len(bad) if bad else 'the tables are those of the sources'))
    return 1 if bad else 0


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
    if sys.argv[1:2] == ['check']:
        sys.exit(check(sys.argv[2:]))
    sys.exit(__doc__)


if __name__ == '__main__':
    main()
