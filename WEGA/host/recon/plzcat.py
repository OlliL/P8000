#!/usr/bin/env python3
"""plzcat.py - the code pattern catalogue of plzcg (increment 170, step 0.3)

    plzcat.py [-o OPTS] [NAME ...]    compile host/recon/plzcat.d/NAME.p (default: all) with the original plzsys,
                                       plzcg -l and uimage of the root; print per module the source and the listing
                                       of plzcg (symbolic: L local, G global, E external, P code); OPTS go to plzsys

The work is done in RECON_TMP/plzcat (relative paths: the guest sees the working directory, nothing is written into
the root).
"""
import os
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../tools'))
import paths  # noqa: E402

D = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'plzcat.d')
W = os.path.join(paths.RECON_TMP, 'plzcat')


def run(*a):
    p = subprocess.run([paths.EMU, '-r', paths.WEGA_ROOT] + list(a), cwd=W, stdout=subprocess.PIPE,
                       stderr=subprocess.STDOUT, universal_newlines=True, timeout=120)
    return p.returncode, p.stdout


def one(name, opts):
    for f in os.listdir(W):
        os.unlink(os.path.join(W, f))
    shutil.copy(os.path.join(D, name + '.p'), os.path.join(W, 'm.p'))
    rc, out = run('/usr/bin/plzsys', *(opts + ['-e', 'm.p']))
    if rc or not os.path.exists(os.path.join(W, 'm.z')):
        err = open(os.path.join(W, 'm.e')).read() if os.path.exists(os.path.join(W, 'm.e')) else out
        return 'plzsys failed:\n' + err
    rc, out = run('/usr/bin/plzcg', '-l', 'm.z')
    if rc or not os.path.exists(os.path.join(W, 't.out')):
        return 'plzcg failed:\n' + out
    lst = open(os.path.join(W, 'm.l')).read().splitlines()
    i = next((k for k, l in enumerate(lst) if l.startswith('Procedure')), 0)
    return '\n'.join(l for l in lst[i:] if l.strip() and l.strip() != 'End of Listing')


def main():
    a, opts = sys.argv[1:], []
    if a[:1] == ['-o']:
        opts, a = a[1].split(), a[2:]
    os.makedirs(W, exist_ok=True)
    names = a or sorted(f[:-2] for f in os.listdir(D) if f.endswith('.p'))
    for n in names:
        print('=' * 20, n)
        print(open(os.path.join(D, n + '.p')).read().rstrip())
        print('-' * 20)
        print(one(n, opts))


if __name__ == '__main__':
    main()
