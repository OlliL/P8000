#!/usr/bin/env python3
"""followup.py - the follow-up script of the first release (increment 190): builds the floppies with mkfloppies.py and the
layout of the original WEGA 3.1 floppies (the tables in this directory), so that the images are byte for byte the originals.

  followup.py --tree PREFIX --floppies DIR --pack PACK --out OUTDIR [--only root1,...] [--compare IMAGES_DIR]

What the tables hold: where every file lies (i-node number, data and indirect blocks), the root directory with its deleted
entries, the free list in order, the super block values, the i-nodes of deleted files, the content of free blocks that is
not 0xE5 (left-overs; the tail of a chain block), the files on a floppy that its CONTENTS does not name (legacy/extra), the
times (times.csv).  A file that is not in the tree or has another size than the original has no place in the layout (the
blocks come from the pool then), so the image is no longer the original: --compare says which blocks differ.

The images of the original release are needed only for --compare (and were read once by extract_originals.py).
This script and the directory legacy/ are deleted with the first new release: mkfloppies.py alone makes the floppies then.
"""

import argparse
import csv
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import mkfloppies as M  # noqa: E402

BS = M.BS
CONTENTS_666 = {"root1", "root2", "root3", "root4", "root5", "usr6", "usr7"}   # CONTENTS: mode 0666, else 0644
EXTRA = {"nrd": (0o100644, 0, 0), "term": (0o100444, 3, 0), "text": (0o100444, 3, 0)}   # files not in CONTENTS


def runs(s):
    """"64-66,70,9-7" -> [64,65,66,70,9,8,7]"""
    out = []
    for p in s.split(","):
        if not p:
            continue
        if "-" in p:
            a, b = map(int, p.split("-"))
            out += list(range(a, b + 1)) if a <= b else list(range(a, b - 1, -1))
        else:
            out.append(int(p))
    return out


def table(name):
    return list(csv.DictReader(open(os.path.join(HERE, name))))


class Legacy:
    def __init__(self):
        self.sup = {r["floppy"]: r for r in table("super.csv")}
        self.free = {}
        for r in table("freelist.csv"):
            self.free.setdefault(r["floppy"], []).append(runs(r["entries"]))
        self.ino = {}
        for r in table("inodes.csv"):
            self.ino.setdefault(r["floppy"], []).append(r)
        self.dirents = {}
        for r in table("dirents.csv"):
            self.dirents.setdefault(r["floppy"], []).append((int(r["inode"]), r["name"]))
        self.blocks = {}
        d = os.path.join(HERE, "blocks")
        for f in os.listdir(d):
            img, n = f.split(".")
            self.blocks.setdefault(img[3:], {})[int(n)] = open(os.path.join(d, f), "rb").read()

    def plan(self, fl):
        inode, blocks, stale, attrs = {}, {}, {}, {}
        for r in self.ino.get(fl, []):
            n = int(r["inode"])
            if r["raw"]:
                stale[n] = bytes.fromhex(r["raw"])
            else:
                inode[r["name"]] = n
                blocks[r["name"]] = (runs(r["data"]), runs(r["indirect"]))
                attrs[r["name"]] = (int(r["mode"], 8), int(r["uid"]), int(r["gid"]))
        inode["/"] = 2
        # the order the blocks were freed in: the deepest chain block first, a list's link block before its entries
        order = []
        for lst in reversed(self.free[fl]):
            if lst[0]:
                order.append(lst[0])
            order += lst[1:]
        used = {b for d, i in blocks.values() for b in d + i}
        s = self.sup[fl]
        return {
            "inode": inode, "blocks": blocks, "attrs": attrs, "stale": stale, "dirents": self.dirents[fl],
            "free_order": order, "shared": set(order) & used, "blocks_raw": self.blocks.get(fl, {}),
            "super": {"s_time": int(s["s_time"]), "s_tfree": int(s["s_tfree"]), "s_tinode": int(s["s_tinode"]),
                      "s_m": int(s["s_m"]), "s_n": int(s["s_n"]), "s_inode": runs(s["s_inode"]), "s_free_tail": runs(s["s_free_tail"]),
                      "s_inode_tail": runs(s["s_inode_tail"])},
            "mode_contents": (0o100666 if fl in CONTENTS_666 else 0o100644, 0, 0),
        }

    def extra(self, fl):
        out = []
        d = os.path.join(HERE, "extra")
        for f in sorted(os.listdir(d)):
            img, name = f.split(".", 1)
            if img == "w31" + fl:
                mode, uid, gid = EXTRA[name]
                out.append((name, open(os.path.join(d, f), "rb").read(), mode, uid, gid))
        return out


def compare(out, images, todo):
    ok = True
    for fl in todo:
        a = open(os.path.join(out, fl + ".raw"), "rb").read()
        b = open(os.path.join(images, "w31%s.raw" % fl), "rb").read()
        if a == b:
            print("%s: identical" % fl)
            continue
        ok = False
        diff = [k for k in range(len(b) // BS) if a[k * BS:(k + 1) * BS] != b[k * BS:(k + 1) * BS]]
        print("%s: %d blocks differ: %s%s" % (fl, len(diff), diff[:40], " ..." if len(diff) > 40 else ""))
    return ok


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--tree", required=True)
    ap.add_argument("--floppies", required=True)
    ap.add_argument("--pack", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--only")
    ap.add_argument("--convert")
    ap.add_argument("--dskconv", default="dskconv")
    ap.add_argument("--compare", metavar="IMAGES_DIR")
    args = ap.parse_args()
    args.times = os.path.join(HERE, "times.csv")
    rc = M.run(args, Legacy())
    if args.compare:
        compare(args.out, args.compare, args.only.split(",") if args.only else M.FLOPPIES)
    sys.exit(rc)


if __name__ == "__main__":
    main()
