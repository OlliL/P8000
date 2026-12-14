#!/usr/bin/env python3
"""plzcases.py: the test cases of plzasmz8000 (host/PLZ, z8000/plzasm/tests/cases) from the corpus of as.

    host/tools/plzcases.py [--out DIR] [--jobs N] [--names FILE] [PATTERN]

The cases of compare/as (asgen.py; tests.txt, high.txt, shift.txt, div.txt, nest.txt; the PLZ/ASM sources of src/
as tree_NAME_l and tree_NAME_z, one step each, -f as the Makefiles, a source with #ifdef as /lib/cpp -P gives it) with one step `as ARGS`: the original /bin/as of the WEGA root runs under the emulator
(paths.py: EMU, WEGA_ROOT) in an empty directory with the input files of the case. Its result with the fixed: lines of
the case applied (the bugs of the original that the shipped build and plzasmz8000 fix, host/increments/170-plz.md
3.5; host/recon/corpusrun.py) is written to OUT/NAME (default: host/PLZ/z8000/plzasm/tests/cases, the format:
tests/README.md there):

    args      the arguments, one per line (the program name not included)
    in/       the input files
    out/      every file afterwards that is new or changed
    stdout    the standard output
    status    the exit status

Cases the check cannot take are listed in OUT/SKIPPED with the reason: more than one step, a timeout of the
original (it loops), standard error output (the emulator's
messages: a crash of the original, its stack overflow), a fixed: line that finds nothing to fix. PATTERN: only the cases whose name contains it; --names FILE:
only the cases named in FILE (one per line, as SKIPPED lists them: the name up to a colon).
"""
import argparse
import concurrent.futures
import os
import shlex
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import paths  # noqa: E402

TIMEOUT = 600


def guest_cpp(p):
    """what /lib/cpp -P of the WEGA root (no -D: the byte-identical build) gives for the source p"""
    with tempfile.TemporaryDirectory(prefix='plzcpp.') as d:
        shutil.copyfile(p, os.path.join(d, 'src.s'))
        subprocess.run([paths.EMU, '-r', paths.WEGA_ROOT, '/lib/cpp', '-P', 'src.s', 't.s'], cwd=d, check=True,
                       timeout=TIMEOUT)
        return open(os.path.join(d, 't.s'), 'rb').read()


def cases(wega):
    asdir = os.path.join(wega, 'compare', 'as')
    sys.path.insert(0, asdir)
    sys.path.insert(0, os.path.join(wega, 'host', 'recon'))
    import asgen
    import casefile
    import corpus
    for name, files, text in asgen.cases():
        lines = text.splitlines()
        yield (name, files, [l[5:].strip() for l in lines if l.startswith('step:')],
               [shlex.split(l[6:]) for l in lines if l.startswith('fixed:')])
    for p in corpus.tree_sources():
        name = 'tree_' + os.path.relpath(p, corpus.SRC).replace('/', '_')
        files = {'t.s': guest_cpp(p) if corpus.cpp_tree(p) else open(p, 'rb').read()}
        f = ' -f' if os.path.basename(p) in corpus.FLOAT else ''	# as the Makefiles assemble it
        yield name + '_l', files, ['as -u%s -l -o t.o t.s' % f], []
        yield name + '_z', files, ['as -u%s -z -o z.o t.s' % f], []
    for txt, default in (('tests.txt', 'as -u -o t.o t.s'), ('high.txt', 'as -u -l -o t.o t.s'),
                         ('shift.txt', 'as -u -l -o t.o t.s'), ('div.txt', 'as -u -l -o t.o t.s'),
                         ('nest.txt', 'as -u -l -o t.o t.s')):
        for name, files, lines, _exp in casefile.blocks(os.path.join(asdir, txt), first='t.s'):
            steps = [l[5:].strip() for l in lines if l.startswith('step:')] or [default]
            other = [l for l in lines if not l.startswith(('step:', 'expect:', 'fixed:'))]
            yield (name, files, steps + (['?' + l for l in other]),
                   [shlex.split(l[6:]) for l in lines if l.startswith('fixed:')])


def esc(t):
    """the escapes of a fixed: line (corpusrun.py _esc)"""
    return t.encode('latin-1').decode('unicode_escape').encode('latin-1')


def apply_fixed(fixed, rc, out, err, files):
    """the fixed: lines on the result: output on the text of the step as corpusrun.py writes it ('step 0 as:
    exit=N', the standard output, '-- stderr' and the standard error), file on the files afterwards (file PATH ''
    'NEW': a file the original did not write); (rc, out, err, files, [the lines that fix nothing])"""
    head = b'step 0 as: exit=%d\n' % rc
    text = head + out + (b'-- stderr\n' + err if err else b'')
    stale = []
    for f in fixed:
        if f[0] == 'file' and f[2] == '':
            if f[1] in files:
                stale.append(' '.join(f))
            else:
                files[f[1]] = esc(f[3])
    for f in fixed:
        if f[0] == 'file' and f[2] == '':
            continue
        if f[0] == 'output':
            old, new = esc(f[1]), esc(f[2])
            if old not in text:
                stale.append(' '.join(f))
            text = text.replace(old, new)
        elif f[2] == 'zero':
            a, b = int(f[3]), int(f[4])
            d = files.get(f[1])
            if d is None or len(d) < b or not any(d[a:b]):
                stale.append(' '.join(f))
            else:
                files[f[1]] = d[:a] + bytes(b - a) + d[b:]
        else:
            old, new = esc(f[2]), esc(f[3])
            d = files.get(f[1])
            if d is None or old not in d:
                stale.append(' '.join(f))
            else:
                files[f[1]] = d.replace(old, new)
    first, _, out = text.partition(b'\n')
    out, _, err = out.partition(b'-- stderr\n')
    rc = int(first.rsplit(b'=', 1)[1])
    return rc, out, err, files, stale


def data(v):
    return v if isinstance(v, bytes) else v.encode('latin-1')


def snapshot(d):
    out = {}
    for fn in sorted(os.listdir(d)):
        p = os.path.join(d, fn)
        if os.path.isfile(p):
            out[fn] = open(p, 'rb').read()
    return out


def run(case, emu, root, out):
    name, files, steps, fixed = case
    if len(steps) != 1 or not steps[0].startswith('as '):
        return name, 'steps: ' + ' | '.join(steps)
    args = shlex.split(steps[0])[1:]
    with tempfile.TemporaryDirectory(prefix='mkcases.') as d:
        for fn, v in files.items():
            with open(os.path.join(d, fn), 'wb') as f:
                f.write(data(v))
        before = snapshot(d)
        try:
            p = subprocess.run([emu, '-r', root, '-0', 'as', '/bin/as'] + args, cwd=d, stdout=subprocess.PIPE,
                               stderr=subprocess.PIPE, timeout=TIMEOUT)
        except subprocess.TimeoutExpired:
            return name, 'timeout of the original (%d s)' % TIMEOUT
        after = snapshot(d)
        rc, stdout, err, after, stale = apply_fixed(fixed, p.returncode, p.stdout, p.stderr, after)
        if stale:
            return name, 'fixed: finds nothing: ' + '; '.join(stale)[:120]
        if rc < 0 or err:	# the emulator reports a signal of the guest on its standard error
            return name, 'status %d, standard error: %s' % (rc, err.decode('latin-1').strip()[:80])
        c = os.path.join(out, name)
        shutil.rmtree(c, ignore_errors=True)
        os.makedirs(os.path.join(c, 'in'))
        os.makedirs(os.path.join(c, 'out'))
        for fn, v in before.items():
            open(os.path.join(c, 'in', fn), 'wb').write(v)
        for fn, v in after.items():
            if before.get(fn) != v:
                open(os.path.join(c, 'out', fn), 'wb').write(v)
        gone = [fn for fn in before if fn not in after]
        if gone:
            shutil.rmtree(c)
            return name, 'removes its input ' + ' '.join(gone)
        open(os.path.join(c, 'args'), 'w').write(''.join(a + '\n' for a in args))
        open(os.path.join(c, 'stdout'), 'wb').write(stdout)
        open(os.path.join(c, 'status'), 'w').write('%d\n' % rc)
    return name, None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--out', default=os.path.join(paths.REPO, 'host', 'PLZ', 'z8000', 'plzasm', 'tests', 'cases'))
    ap.add_argument('--jobs', type=int, default=4)
    ap.add_argument('--names')
    ap.add_argument('pattern', nargs='?', default='')
    a = ap.parse_args()
    wega = paths.REPO
    emu = paths.EMU
    root = paths.WEGA_ROOT
    os.makedirs(a.out, exist_ok=True)
    names = {l.split(':')[0].strip() for l in open(a.names)} if a.names else None
    cs = [c for c in cases(wega) if a.pattern in c[0] and (names is None or c[0] in names)]
    skipped = []
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as ex:
        for name, why in ex.map(lambda c: run(c, emu, root, a.out), cs):
            if why:
                skipped.append('%s: %s' % (name, why))
    if not a.pattern and not names:
        open(os.path.join(a.out, 'SKIPPED'), 'w').write(''.join(s + '\n' for s in sorted(skipped)))
    print('%d cases, %d written, %d skipped' % (len(cs), len(cs) - len(skipped), len(skipped)))
    for s in skipped:
        print('  skipped ' + s)


if __name__ == '__main__':
    main()
