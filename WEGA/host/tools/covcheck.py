#!/usr/bin/env python3
"""covcheck.py COVERAGE.md INSTALL - the files checkall expects in the install tree.

Every file that src/COVERAGE.md lists as exact or partial must be in INSTALL; a missing one is printed ("missing FILE
(STATUS)") and the exit status is 1. A file of INSTALL that COVERAGE.md does not list as exact or partial is printed as "new FILE" and is no
error: coverage.py takes it in after the run (checkall.sh -b, then host/tools/coverage.py).
"""
import os
import sys

STATUS = ('exact', 'partial', 'source', 'sys3', 'todo')


def rows(path):
    """[(file, source, status)] of the tables of COVERAGE.md"""
    out = []
    for line in open(path):
        c = [x.strip() for x in line.split('|')]
        if len(c) < 4 or not c[1].startswith('`'):
            continue
        st = [x for x in c[2:] if x in STATUS]
        if not st:
            continue
        src = next((x.strip('`') for x in c[2:] if x.startswith('`src/')), None)
        out.append((c[1].strip('`'), src, st[0]))
    return out


def main():
    cov, inst = sys.argv[1], sys.argv[2]
    want = {}
    bad = 0
    for f, src, st in rows(cov):
        if st not in ('exact', 'partial'):
            continue
        want[f] = st
        if os.path.lexists(os.path.join(inst, f)):
            continue
        print('missing %s (%s in COVERAGE.md)' % (f, st))
        bad += 1
    new = []
    for dp, dn, fn in os.walk(inst):
        for x in fn:
            f = os.path.relpath(os.path.join(dp, x), inst)
            if f not in want:
                new.append(f)
    for f in sorted(new):
        print('new %s (not exact or partial in COVERAGE.md: run coverage.py)' % f)
    print('covcheck: %d expected, %d missing, %d new' % (len(want), bad, len(new)))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
