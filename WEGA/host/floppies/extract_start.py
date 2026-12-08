#!/usr/bin/env python3
"""extract_start.py - one time: read the original WEGA 3.1 start disk (a UDOS disk, w31start) and write

  start.csv                   what lies on the disk: one line per file, with its descriptor attributes (kept by hand afterwards)
  start/files/STORE           the data of every file, 1:1 (what UDOS reads from it)
  start/system.bin, system.csv  the 38 sectors of the UDOS system (boot sector, loader, GET/SAVE package) that belong to no
                              file (identical with the UDOS system disk udossys)
  legacy/start/layout.csv     where every file lies (descriptor, pointer sectors, records)
  legacy/start/sectors/SS.TT  sectors that are free but not E5H (left-overs)
  legacy/start/pad/NAME       the bytes behind the data of a file in its last record, where they are not FFH (left-overs)

legacy/ is what the follow-up script needs to reach byte identity with the original; it is deleted with that script.  The
original is read here only, never at build time.  A name in the tree must not differ from another one only in case (macOS):
the file WEGA is stored as WEGA.koppel.

Usage: extract_start.py [--dskconv PATH] [w31start.cqm|w31start.raw]
"""

import argparse
import csv
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "tools"))
import udosfs as U  # noqa: E402

STORE = {"WEGA": "WEGA.koppel"}	# names that would clash with another one on a case-insensitive file system
COLS = "name,secret,store,type,props,rl,blen,entry,records,count,created,cfill,changed,mfill,tail".split(",")


def addr(a):
    return "%02X:%02X" % a


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dskconv", default="dskconv")
    ap.add_argument("image", nargs="?", default=os.path.join(HERE, "..", "..", "..", "tmp", "wega31_disks", "w31start.cqm"))
    args = ap.parse_args()
    tmp = None
    img = args.image
    if img.endswith(".cqm"):
        tmp = tempfile.mkdtemp()
        raw = os.path.join(tmp, "start.raw")
        subprocess.run([args.dskconv, "-itype", "copyqm", img, raw, "-otype", "raw"], check=True, capture_output=True)
        img = raw
    d = U.Disk(img)
    os.makedirs(os.path.join(HERE, "start", "files"), exist_ok=True)
    leg = os.path.join(HERE, "legacy", "start")
    os.makedirs(os.path.join(leg, "sectors"), exist_ok=True)
    os.makedirs(os.path.join(leg, "pad"), exist_ok=True)
    rows, layout, used = [], [], set()
    for name, secret, da in d.directory():
        x = d.sector(da)
        rl = U.le(x, 0x0F)
        recs = d.records(x)
        ptrs = []
        p = (x[0x80], x[0x81])
        while p != (0xFF, 0xFF):
            ptrs.append(p)
            p = (d.sector(p)[0xFE], d.sector(p)[0xFF])
        used |= set(d.file_sectors(da))
        if name == "DIRECTORY":
            used |= set(d.file_sectors(U.DIR_DESC))
        store = STORE.get(name, name)
        data = d.read(x)
        if name != "DIRECTORY":
            with open(os.path.join(HERE, "start", "files", store), "wb") as f:
                f.write(data)
            if recs:
                run = max(1, rl // U.SECT)
                s0, t0 = recs[-1]
                span = b"".join(d.sector(((s0 + k) % U.NSECT, t0 + (s0 + k) // U.NSECT)) for k in range(run))
                pad = span[U.le(x, 0x16) or rl:]
                if pad != b"\xff" * len(pad):
                    with open(os.path.join(leg, "pad", name), "wb") as f:
                        f.write(pad)
        rows.append({"name": name, "secret": int(secret), "store": store, "type": "%02X" % x[0x0C], "props": "%02X" % x[0x13], "rl": "%X" % rl,
                     "blen": "%X" % U.le(x, 0x11), "entry": "%X" % U.le(x, 0x14), "records": U.le(x, 0x0D),
                     "count": U.le(x, 0x16), "created": x[0x18:0x1E].decode("latin-1"), "cfill": x[0x1E:0x20].hex(),
                     "changed": x[0x20:0x26].decode("latin-1"), "mfill": x[0x26:0x28].hex(), "tail": x[0x28:0x80].hex()})
        if name != "DIRECTORY":
            layout.append({"name": name, "descriptor": addr(da), "pointers": " ".join(map(addr, ptrs)),
                           "records": " ".join(map(addr, recs))})
    with open(os.path.join(HERE, "start.csv"), "w", newline="") as f:
        w = csv.DictWriter(f, COLS, lineterminator="\n")
        w.writeheader()
        w.writerows(rows)
    with open(os.path.join(leg, "layout.csv"), "w", newline="") as f:
        w = csv.DictWriter(f, ["name", "descriptor", "pointers", "records"], lineterminator="\n")
        w.writeheader()
        w.writerows(layout)
    mp = d.used()
    sysx = sorted(mp - used - {U.MAP_ID, U.MAP_2}, key=lambda a: (a[1], a[0]))
    with open(os.path.join(HERE, "start", "system.bin"), "wb") as f:
        for a in sysx:
            f.write(d.sector(a))
    with open(os.path.join(HERE, "start", "system.csv"), "w") as f:
        f.write("sector,track\n")
        for s, t in sysx:
            f.write("%d,%d\n" % (s, t))
    left = 0
    for t in range(80):
        for s in range(32):
            a = (s, t)
            if a not in mp and a not in used and d.sector(a) != b"\xe5" * 256:
                with open(os.path.join(leg, "sectors", "%02d.%02d" % (s, t)), "wb") as f:
                    f.write(d.sector(a))
                left += 1
    print("%d files, %d system sectors, %d left-over sectors" % (len(rows), len(sysx), left))
    if tmp:
        os.remove(img)
        os.rmdir(tmp)


if __name__ == "__main__":
    main()
