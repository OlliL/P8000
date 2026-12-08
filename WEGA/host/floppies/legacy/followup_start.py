#!/usr/bin/env python3
"""followup_start.py - the follow-up script of the first release (increment 190) for the start disk: builds it with mkstart.py
and the layout of the original WEGA 3.1 start disk (legacy/start), so that the image is byte for byte the original.

  followup_start.py --out OUTDIR [--convert cqm,td0] [--dskconv PATH] [--compare w31start.cqm|w31start.raw]

legacy/start/layout.csv says where every file lies (descriptor, pointer sectors, records: NDOS chose the places by its own
rules, udosfs.py does not model them), legacy/start/sectors/SS.TT holds the free sectors that are not E5H (left-overs), legacy/start/pad/NAME the bytes behind the
data of a file in its last record that are not FFH.  A file
that is not on the disk any more or has another record count has no place in the layout (the sectors come from the allocation
of udosfs.py then).  --compare lists the sectors that differ from the original.  Deleted with the first new release.
"""

import argparse
import csv
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import mkstart as S  # noqa: E402

LEG = os.path.join(HERE, "start")


def addr(t):
    s, k = t.split(":")
    return int(s, 16), int(k, 16)


class Legacy:
    def __init__(self):
        self.lay = {r["name"]: r for r in csv.DictReader(open(os.path.join(LEG, "layout.csv")))}

    def place(self, name):
        r = self.lay.get(name)
        if not r:
            return None
        return addr(r["descriptor"]), [addr(x) for x in r["pointers"].split()], [addr(x) for x in r["records"].split()]

    def pad(self, name):
        p = os.path.join(LEG, "pad", name)
        return open(p, "rb").read() if os.path.isfile(p) else None

    def free(self):
        d = os.path.join(LEG, "sectors")
        return [((int(f.split(".")[0]), int(f.split(".")[1])), open(os.path.join(d, f), "rb").read()) for f in sorted(os.listdir(d))]


def compare(mine, orig, dskconv):
    if orig.endswith(".cqm"):
        tmp = tempfile.mkdtemp()
        raw = os.path.join(tmp, "o.raw")
        subprocess.run([dskconv, "-itype", "copyqm", orig, raw, "-otype", "raw"], check=True, capture_output=True)
        orig = raw
    a, b = open(mine, "rb").read(), open(orig, "rb").read()
    bad = [k for k in range(len(b) // 256) if a[k * 256:(k + 1) * 256] != b[k * 256:(k + 1) * 256]]
    print("%d of %d sectors differ%s" % (len(bad), len(b) // 256, ": " + " ".join("%d/%d" % (k % 32, k // 32) for k in bad[:40]) if bad else " (identical)"))
    return a == b


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--out", required=True)
    ap.add_argument("--files")
    ap.add_argument("--convert")
    ap.add_argument("--dskconv", default="dskconv")
    ap.add_argument("--compare", metavar="ORIGINAL")
    args = ap.parse_args()
    rc = S.run(args, Legacy())
    if args.compare:
        compare(os.path.join(args.out, "start.raw"), args.compare, args.dskconv)
    sys.exit(rc)


if __name__ == "__main__":
    main()
