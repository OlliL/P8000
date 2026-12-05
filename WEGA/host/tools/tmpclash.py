#!/usr/bin/env python3
"""tmpclash.py LOG: clashes of guest temporary files in a Z8K_TMPLOG of z8k-emu (host/z8k-emu/sys.c, tmplog).

Every process belongs to the tree of the guest process it was forked from (lines "fork child PID"); a tree starts with a
"start" line. A clash: a file below /tmp is created (creat) by one tree while another tree has it created and not yet
removed, or opened by a tree that did not create it while another tree holds it (one that is still alive: a later step of a case
may read the file an earlier step left). Also lists the guest pids that two
trees alive at the same time have got from getpid (the cause of a clash of names like /tmp/cc.<pid>.x).
Prints one line per finding and a summary line.
"""
import sys
from collections import defaultdict


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    parent = defaultdict(list)      # host pid -> [(time, parent pid or 0 for the start of a tree)]: host pids are used again
    life = {}                       # tree -> [first time, last time]
    live = {}                       # path -> (tree, time of creat)
    gpids = defaultdict(list)       # guest pid -> [(tree, time)]
    clashes = 0
    n = 0

    def tree(pid, t):
        # the tree of this incarnation of the host pid at time t: the latest fork or start of it (the child may log a
        # moment before its parent logs the fork); a tree is (root pid, time of its start)
        while True:
            h = [e for e in parent.get(pid, ()) if e[0] <= t + 0.05]
            if not h:
                return (pid, 0.0)
            tf, par = max(h)
            if not par:
                return (pid, tf)
            pid, t = par, tf

    lines = [l.split() for l in open(sys.argv[1], errors='replace')]
    tmpdir = {}                     # tree -> the host directory of its guest /tmp (the "tmp DIR" of its start line): the names
    for f in lines:                 # and the guest pids of trees with different ones do not clash
        if len(f) >= 9 and f[2] == 'start' and f[-2] == 'tmp':
            tmpdir.setdefault((int(f[1]), float(f[0])), f[-1])
    lines.sort(key=lambda f: float(f[0]) if f else 0)
    for f in lines:
        if len(f) >= 5 and f[2] == 'fork':
            parent[int(f[4])].append((float(f[0]), int(f[1])))
        elif len(f) >= 3 and f[2] == 'start':
            parent[int(f[1])].append((float(f[0]), 0))
    for f in lines:
        if len(f) >= 3:
            t = float(f[0])
            life.setdefault(tree(int(f[1]), t), [t, t])[1] = t
    for f in lines:
        if len(f) < 3:
            continue
        n += 1
        t, pid, ev = float(f[0]), int(f[1]), f[2]
        tr = tree(pid, t)
        if ev == 'getpid' and len(f) >= 5:
            gpids[(tmpdir.get(tr, ''), f[4])].append((tr, t))
        elif ev == 'creat' and len(f) >= 4 and f[-1] != '->' and not f[-1].startswith('-'):
            path = f[3]
            if not path.startswith('/tmp/'):
                continue
            path = tmpdir.get(tr, '') + path
            # a file that a finished tree left (a later step of a case writes it again) is no clash
            if path in live and live[path][0] != tr and life[live[path][0]][1] >= t:
                o, ot = live[path]
                print('clash creat %s: tree %d at %.6f, held by tree %d since %.6f' % (path, tr[0], t, o[0], ot))
                clashes += 1
            live[path] = (tr, t)
        elif ev == 'unlink' and len(f) >= 4:
            path = f[3]
            if not path.startswith('/tmp/'):
                continue
            path = tmpdir.get(tr, '') + path
            if path in live and live[path][0] != tr:
                o, ot = live[path]
                print('clash unlink %s: tree %d at %.6f, created by tree %d at %.6f' % (path, tr[0], t, o[0], ot))
                clashes += 1
            live.pop(path, None)
        elif ev == 'open' and len(f) >= 4:
            path = tmpdir.get(tr, '') + f[3]
            # a file that a finished tree left (a step of a case reads what an earlier step wrote) is no clash
            if path in live and live[path][0] != tr and life[live[path][0]][1] >= t:
                o, ot = live[path]
                print('clash open %s: tree %d at %.6f, created by tree %d at %.6f' % (path, tr[0], t, o[0], ot))
                clashes += 1
    same = 0
    for g, uses in gpids.items():
        trees = {}
        for tr, t in uses:
            trees.setdefault(tr, t)
        if len(trees) < 2:
            continue
        ts = sorted(trees.items(), key=lambda x: x[1])
        for (a, ta), (b, tb) in zip(ts, ts[1:]):
            if life[a][1] >= tb:     # tree a still alive when b got the same guest pid
                print('same guest pid %s: tree %d (%.6f..%.6f) and tree %d (from %.6f)' % (g[1], a[0], life[a][0], life[a][1], b[0], tb))
                same += 1
    print('tmpclash: %d lines, %d trees, %d clashes, %d guest pids shared by living trees' % (n, len(life), clashes, same))


main()
