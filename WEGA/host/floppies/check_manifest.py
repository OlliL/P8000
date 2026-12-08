#!/usr/bin/env python3
"""check_manifest.py PREFIX - which files of manifest.csv the install tree PREFIX lacks.

root floppies install below PREFIX, usr floppies below PREFIX/usr (the CONTENTS names the directory below the prefix of the
floppy).  The file on the floppy is dir/NAME, where NAME is the name on the disk (the second name of a CONTENTS line), else
the first.  Directories, devices, links and empty files ("n") need no source.  A name NAME.z of the floppy (pack(1)) with no such
file in the tree but NAME in it is made by packing NAME (the man pages: the tree has them unpacked).  Exit status 1 when
files are missing.
"""

import csv
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))


def source(prefix, row):
    base = prefix if row["floppy"].startswith("root") else os.path.join(prefix, "usr")
    return os.path.join(base, row["dir"].lstrip("/"), row["diskname"] or row["name"])


def needs_source(row):
    m = row["mode"]
    return m != "l" and m[0] == "-"


def classify(prefix):
    """-> (missing, packed): lists of (floppy, path below prefix); packed: sources of the files to pack."""
    miss, packed = [], []
    for row in csv.DictReader(open(os.path.join(HERE, "manifest.csv"))):
        if not needs_source(row):
            continue
        src = source(prefix, row)
        rel = os.path.relpath(src, prefix)
        if os.path.isfile(src):
            continue
        if src.endswith(".z") and os.path.isfile(src[:-2]):
            packed.append((row["floppy"], rel[:-2]))
        else:
            miss.append((row["floppy"], rel))
    return miss, packed


if __name__ == "__main__":
    miss, packed = classify(sys.argv[1])
    for fl, p in miss:
        print("%s: missing %s" % (fl, p))
    print("%d files to pack, %d files missing" % (len(packed), len(miss)))
    sys.exit(1 if miss else 0)
