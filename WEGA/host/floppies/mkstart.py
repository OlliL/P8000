#!/usr/bin/env python3
"""mkstart.py - build the WEGA start disk (a UDOS disk, 80 cylinders x 2 sides x 16 sectors of 256 bytes) as a RAW image.

  mkstart.py --out OUTDIR [--convert cqm,td0] [--dskconv PATH] [--files DIR]

  --out       the image is written to OUTDIR/start.raw
  --files     the files of the disk (default: start/ in this directory, one file per line of start.csv)
  --convert   also write CopyQM (.cqm) and/or TeleDisk (.td0), see mkfloppies.py (libdsk 1.5.22 or newer, format p8000udos)

start.csv lists the files in the order of the directory: the descriptor attributes (type, properties, record length, block
length, entry point, records, bytes in the last record, dates with their two filler bytes, the bytes 28H..7FH) and the name of
the file below start/files.  The row DIRECTORY holds the attributes of the directory itself.  start/system.bin holds the
sectors of the UDOS system (boot sector, loader, GET/SAVE package: the sectors of UDOS 3.1 that belong to no file) at the
sectors of start/system.csv.  The files are written the way UDOS does it (udosfs.py): records padded with FFH.
A file of start.csv that is missing in start/files is left out; at the end it is listed and the exit status is 1.
"""

import argparse
import csv
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "..", "tools"))
import udosfs as U  # noqa: E402
import mkfloppies as M  # noqa: E402

DISK_NAME = "WEGA-STARTDISK"


def le2(v):
    return bytes([v & 0xFF, v >> 8])


def run(args, planner=None):
    """planner (optional): place(name) -> (descriptor, pointer sectors, records) or None; pad(name) -> the bytes behind the data
    of the file in its last record or None; free() -> [(address, 256 bytes)]"""
    rows = list(csv.DictReader(open(os.path.join(HERE, "start.csv"))))
    files = args.files or os.path.join(HERE, "start", "files")
    convs = [e for e in (args.convert or "").split(",") if e]
    for e in convs:
        if e not in M.CONV:
            print("error: --convert: unknown format %s (cqm, td0)" % e, file=sys.stderr)
            return 1
    if convs:
        err = M.check_dskconv(args.dskconv)
        if err:
            print("error: " + err, file=sys.stderr)
            return 1
    os.makedirs(args.out, exist_ok=True)
    out = os.path.join(args.out, "start.raw")
    U.format_disk(out, rows[0]["created"], DISK_NAME)
    d = U.Disk(out)
    sysb = open(os.path.join(HERE, "start", "system.bin"), "rb").read()
    syss = [(int(r["sector"]), int(r["track"])) for r in csv.DictReader(open(os.path.join(HERE, "start", "system.csv")))]
    for k, a in enumerate(syss):
        d.put(a, sysb[k * U.SECT:(k + 1) * U.SECT])
    d.save_map(d.used() | set(syss))
    missing, errors = [], []
    for r in rows:
        dates = {0x18: r["created"].encode("latin-1") + bytes.fromhex(r["cfill"]),
                 0x20: r["changed"].encode("latin-1") + bytes.fromhex(r["mfill"])}
        if r["name"] == "DIRECTORY":	# the directory exists since the format; its attributes
            dd = bytearray(d.sector(U.DIR_DESC))
            dd[0x0C], dd[0x13] = int(r["type"], 16), int(r["props"], 16)
            for o, v in dates.items():
                dd[o:o + 8] = v
            d.put(U.DIR_DESC, dd)
            continue
        path = os.path.join(files, r["store"])
        if not os.path.isfile(path):
            missing.append("missing %s (start/files/%s)" % (r["name"], r["store"]))
            continue
        rl, nrec = int(r["rl"], 16), int(r["records"])
        data = open(path, "rb").read()
        if len(data) > nrec * rl:
            errors.append("%s: %d bytes are more than %d records of %d" % (r["name"], len(data), nrec, rl))
            continue
        data = data.ljust(nrec * rl, b"\xff")
        desc_set = dict(dates)
        desc_set[0x11] = le2(int(r["blen"], 16))
        desc_set[0x14] = le2(int(r["entry"], 16))
        place = planner.place(r["name"]) if planner else None
        try:
            d.write_file(r["name"], int(r["type"], 16), rl, data, int(r["count"]), "000000", props=int(r["props"], 16),
                         desc_tail=bytes.fromhex(r["tail"]), secret=bool(int(r["secret"])), place=place, desc_set=desc_set)
        except OSError as e:
            if not place:
                errors.append("%s: %s" % (r["name"], e))
                continue
            d.write_file(r["name"], int(r["type"], 16), rl, data, int(r["count"]), "000000", props=int(r["props"], 16),
                         desc_tail=bytes.fromhex(r["tail"]), secret=bool(int(r["secret"])), desc_set=desc_set)
    if planner:
        for r in rows:
            pad = planner.pad(r["name"])
            if pad and d.find(r["name"]):
                x = d.sector(d.find(r["name"]))
                rl, (s0, t0) = U.le(x, 0x0F), d.records(x)[-1]
                run = max(1, rl // U.SECT)
                span = bytearray(b"".join(d.sector(((s0 + k) % U.NSECT, t0 + (s0 + k) // U.NSECT)) for k in range(run)))
                span[U.le(x, 0x16) or rl:] = pad
                for k in range(run):
                    d.put(((s0 + k) % U.NSECT, t0 + (s0 + k) // U.NSECT), span[k * U.SECT:(k + 1) * U.SECT])
        for a, b in planner.free():
            d.put(a, b)
    d.save()
    for e in convs:
        err = M.convert(args.dskconv, out, e, "p8000udos")
        if err:
            errors.append(err)
    for m in missing + errors:
        print("error: " + m, file=sys.stderr)
    print("start disk in %s, %d files missing, %d errors" % (args.out, len(missing), len(errors)))
    return 1 if missing or errors else 0


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--out", required=True)
    ap.add_argument("--files")
    ap.add_argument("--convert", help="also write these formats beside the RAW image: cqm, td0 (comma separated)")
    ap.add_argument("--dskconv", default="dskconv", help="dskconv of libdsk %s or newer" % ".".join(map(str, M.DSKCONV_MIN)))
    sys.exit(run(ap.parse_args()))


if __name__ == "__main__":
    main()
