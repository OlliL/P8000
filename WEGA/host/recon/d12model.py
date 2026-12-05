#!/usr/bin/env python3
"""d12model.py - our program linked under the data layout of the old cc (D12), compared with the original data.

Usage: d12model.py [-q]      (-q: only the summary lines; D12_ONLY=mod,mod: only these modules again)

The shipped cc (cparse) puts the string literals of a function in front of the function and pads each one to an even
address. The old cc (measured on /bin/ld) puts initialised data and switch tables in
source order and all string literals of a file at the end of the file's data, unpadded (the pool starts and ends even).

The modules progcfg MODULES (without -O those in NOOPT; progcfg model_prepare(work) makes generated sources first) (in SRCDIR; the include files without extension, like mfile1, are copied too; a module
with only a .s file, cut from the original, is assembled as it is) are compiled with progcfg CC -O -S, every .s is rewritten into that layout (a
label Lnnn whose body is only .byte lines ending in a zero byte and that is referenced in the file is a string literal;
a static array has a name, so it stays), assembled with cas -u and linked by progcfg model_link(work, objs). The data
of the result is compared with the original byte for byte; the result (progcfg MODEL_OUT) is the input of a strict
comparison (strictcmp.py), because its data and bss addresses are those of the original.
"""
import difflib
import os
import re
import shutil
import subprocess
import sys

import progcfg

CFG = progcfg.load()
sys.path.insert(0, progcfg.TOOLS)
from sout import SOut  # noqa: E402

CAS = os.environ.get('CAS', os.path.join(CFG.REPO, 'host', 'cas', 'cas'))
CCHOST = os.environ.get('CCHOST', os.path.join(CFG.REPO, 'host', 'cc', 'scc' if CFG.SEG else 'cc'))


def d6tables(lines, tag='m'):
    """D6 (progcfg D6TABLES): the shipped cc writes a cpir switch as a value list and a separate target list, from one case
    on; the old cc writes the values and the targets together and compares one after the other up to 3 cases (no
    table). The value and target lists are put together at the place of the target list (the dense tables of the
    function come first in the original: clocal, defid of cparse); the lists of a switch with up
    to 3 cases go to the end of the text (the model is only compared, never run)."""
    sw = {}
    for i, l in enumerate(lines):
        if 'cpir' in l and i >= 2:
            mv = re.match(r'^\s*ld\s+r\d+,#(L\d+)\s*$', lines[i - 2])
            mn = re.match(r'^\s*ld\s+r\d+,#(\d+)\s*$', lines[i - 1])
            for k in range(i + 1, min(i + 6, len(lines))):
                mt = re.match(r'^\s*ld\s+r\d+,(L\d+)\+\d+\(r\d+\)\s*$', lines[k])
                if mt:
                    break
            if mv and mn and mt:
                sw[mv.group(1)] = (mt.group(1), int(mn.group(1)))
            elif mv and mn and any(re.match(r'^\s*ld\s+r\d+,\d+\(r\d+\)\s*$', lines[k])
                                   for k in range(i + 1, min(i + 4, len(lines)))):
                # the old codgen (OLD_D6T): the targets follow the values, addressed from the cpir pointer
                j = lines.index(mv.group(1) + ':') + 1
                while j < len(lines) and not re.match(r'^L\d+:\s*$', lines[j]):
                    j += 1
                if j < len(lines) and int(mn.group(1)) <= 3:
                    sw[mv.group(1)] = (lines[j].strip()[:-1], int(mn.group(1)))
    if not sw:
        return lines

    def block(lab):
        """the label line index and the lines of its .word list"""
        i = lines.index(lab + ':')
        j = i + 1
        while j < len(lines) and lines[j].strip().startswith('.word'):
            j += 1
        return i, j
    drop, put, tail = set(), {}, []
    for v, (t, n) in sw.items():
        vi, vj = block(v)
        ti, tj = block(t)
        drop.update(range(ti, tj))
        if n <= 3:
            drop.update(range(vi, vj))
            tail += lines[vi:vj] + lines[ti:tj]
        else:
            drop.difference_update(range(ti, tj))
            drop.update(range(vi, vj))
            put[ti] = lines[vi:vj]
    out = []
    for i, l in enumerate(lines):
        if i in put:
            out += put[i]
        if i not in drop:
            out.append(l)
    if tail:
        # a global label of its own, so that strictcmp does not count the lists to the last function
        out += ['.code', '_d6tail_%s::' % tag] + tail
    return out


def rewrite(lines):
    refs = set()
    for l in lines:
        if not re.match(r'^L\d+:', l):
            refs.update(re.findall(r'\bL\d+\b', l))
    out, pool, i, sect = [], [], 0, 'data'
    while i < len(lines):
        l = lines[i]
        s = l.strip()
        if s in ('.data', '.code'):
            sect = s[1:]
        m = re.match(r'^(L\d+):\s*$', l)
        if sect == 'data' and m and m.group(1) in refs:
            j = i + 1
            body = []
            while j < len(lines) and lines[j].lstrip().startswith('.byte'):
                body.append(lines[j])
                j += 1
            # a string literal has several bytes on a .byte line (separated by commas); an initialized char array
            # has a .byte line per element and stays where it is
            if body and re.search(r'%0\s*$', body[-1]) and (len(body) == 1 or ',' in body[0]):
                pool.append(l)
                pool.extend(body)
                if j < len(lines) and lines[j].strip() == '.even':
                    j += 1
                i = j
                continue
        out.append(l)
        i += 1
    if pool:
        out += ['.data', '.even'] + pool + ['.even']
    return out


def run(cmd, cwd):
    try:
        r = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, timeout=120)
    except subprocess.TimeoutExpired:
        sys.exit('%s: no result after 120 s' % ' '.join(cmd))
    if r.returncode:
        sys.exit('%s: %s%s' % (' '.join(cmd), r.stdout, r.stderr))


def main():
    quiet = '-q' in sys.argv
    work = os.path.dirname(CFG.MODEL_OUT)
    # D12_ONLY=mod,mod: keep the objects of the last model and compile only these modules again (a fast loop on one function)
    only = [x for x in os.environ.get('D12_ONLY', '').split(',') if x]
    if not only or not os.path.isdir(work):
        only = []
        shutil.rmtree(work, ignore_errors=True)
        os.makedirs(work)
    srcdir = os.environ.get('D12_SRC', CFG.SRCDIR)    # D12_SRC: another copy of the sources (parallel tries)
    for f in os.listdir(srcdir):
        p = os.path.join(srcdir, f)
        if os.path.isfile(p) and not f.endswith(('.o', '.py')) and f != 'Makefile':
            shutil.copy(p, work)
    # the shared units and headers of the compiler (src/cmd/cc/mip, z8000; increment 155): into the flat work
    # directory, and the includes of "../mip/x" and "../z8000/x" made plain
    shared = [os.path.join(srcdir, '..', d) for d in ('mip', 'z8000')]
    if any(os.path.isdir(d) for d in shared):
        for d in shared:
            for f in (os.listdir(d) if os.path.isdir(d) else []):
                shutil.copy(os.path.join(d, f), work)
        for f in os.listdir(work):
            q = os.path.join(work, f)
            try:
                t = open(q, encoding='latin-1').read()
            except (IsADirectoryError, UnicodeDecodeError):
                continue
            u = t.replace('"../mip/', '"').replace('"../z8000/', '"')
            if u != t:
                open(q, 'w', encoding='latin-1').write(u)
    # the -I of the Makefile: since 2026-11-15 the stdio.h of the old programs is in src/head/oldv7 (was beside the sources)
    mk = os.path.join(CFG.SRCDIR, 'Makefile')
    if os.path.exists(mk) and 'head/oldv7' in open(mk).read() and not os.path.exists(os.path.join(work, 'stdio.h')):
        shutil.copy(os.path.join(CFG.REPO, 'src', 'head', 'oldv7', 'stdio.h'), work)
    if hasattr(CFG, 'model_prepare'):
        CFG.model_prepare(work)
    for m in CFG.MODULES:
        if only and m not in only and os.path.exists(os.path.join(work, m + '.o')):
            continue
        if not os.path.exists(os.path.join(work, m + '.c')) and os.path.exists(os.path.join(work, m + '.s')):
            # an assembler module (cut from the original): its data layout is the original's already
            run([CAS, '-u', '-o', m + '.o', m + '.s'], work)
            continue
        opt = [] if m in getattr(CFG, 'NOOPT', ()) else ['-O']
        run([CCHOST] + opt + ['-S'] + list(getattr(CFG, 'CCFLAGS', [])) + [m + '.c'], work)
        src = open(os.path.join(work, m + '.s')).read().split('\n')
        if getattr(CFG, 'D6TABLES', False):
            src = d6tables(src, m)
        if getattr(CFG, 'STATICFUNCS', False):
            # a static function gets a global label, so that strictcmp finds it (the code does not change)
            src = [re.sub(r'^(_\w+):$', r'\1::', l) if k + 1 < len(src) and src[k + 1].strip() == '{' else l
                   for k, l in enumerate(src)]
        open(os.path.join(work, m + '_old.s'), 'w').write('\n'.join(rewrite(src)) + '\n')
        # MODCAS: options of the old cas per module (-H: the PLZ symbol order, $(PLZ) = -:a-H of a rule; OLDCC.md)
        run([CAS, '-u'] + list(getattr(CFG, 'MODCAS', {}).get(m, [])) + ['-o', m + '.o', m + '_old.s'], work)
    run(CFG.model_link(work, [m + '.o' for m in CFG.MODULES]), work)
    o = SOut(open(CFG.MODEL_OUT, 'rb').read())
    g = SOut(open(os.path.join(CFG.ROOT, CFG.ORIG_BIN), 'rb').read())

    def dseg(x):
        # the first segment with data (segmented: a segment of its own, nonsegmented: segs[0])
        return next((s for s in x.segs if s['data']), x.segs[0])

    def data(x):
        for i, kind, off, size in x.section_ranges():
            if kind == 'data' and x.segs[i] is dseg(x):
                return bytes(x.image)[off:off + size]
        return b''
    a, b = data(g), data(o)
    eq = sum(1 for k in range(min(len(a), len(b))) if a[k] == b[k])
    print('data: original %d, model %d bytes; equal at the same address: %d' % (len(a), len(b), eq))
    print('code: original %d, model %d; bss: original %d, model %d' % (
        g.segs[0]['code'], o.segs[0]['code'], dseg(g)['bss'], dseg(o)['bss']))
    if quiet:
        return
    sm = difflib.SequenceMatcher(None, a, b, autojunk=False)
    try:
        for op, i1, i2, j1, j2 in sm.get_opcodes():
            if op != 'equal':
                print('%-7s orig %04x..%04x %-40r model %04x..%04x %r' % (op, i1, i2, a[i1:i2][:24], j1, j2, b[j1:j2][:24]))
    except BrokenPipeError:
        pass


if __name__ == '__main__':
    main()
