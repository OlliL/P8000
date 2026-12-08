#!/usr/bin/env python3
"""extract_originals.py - one time: read the original WEGA 3.1 floppies (root1..5, usr1..9) and write

  manifest.csv         what lies on which floppy (made from the CONTENTS files; kept by hand afterwards)
  legacy/times.csv     atime, mtime, ctime of every entry on the floppies
  legacy/super.csv     super block values per floppy (and the stale entries behind the used part of its two lists)
  legacy/freelist.csv  the free list: the list in the super block and the chain blocks, in order
  legacy/inodes.csv    the i-nodes: number, name, blocks (data and indirect) as runs, mode (octal), owner; stale i-nodes as hex
  legacy/dirents.csv   the directory entries of the root directory in order (deleted entries: i-node 0)
  legacy/blocks/IMAGE.NNNN   free blocks that are not 0xE5 (left-overs, zero blocks), and free list chain blocks whose tail is not zero
  legacy/extra/IMAGE.NAME    files on a floppy that its CONTENTS does not name (and the install tree does not have)

The directory legacy/ is what the follow-up script needs to reach byte identity with the originals for the initial release;
it is deleted with that script.  The originals are read here only (IMAGES = $P8000/tmp/wega31_disks), never at build time.

Usage: extract_originals.py [IMAGES_DIR]
"""

import csv
import datetime
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "..", "mame", "tools"))
from wegafs import WegaFs  # noqa: E402

FLOPPIES = ["root%d" % i for i in range(1, 6)] + ["usr%d" % i for i in range(1, 10)]
BS = 512
ILIST_FIRST = 2
ILIST_BLOCKS = 57        # blocks 2..58; the super block says s_isize 59, see 190, Known
NINODES = ILIST_BLOCKS * 8
FILL = bytes([0xE5]) * BS
ZERO = bytes(BS)


def runs(nums):
    """[64,65,66,70] -> "64-66,70"; a descending run is written "9-5"."""
    out = []
    i = 0
    while i < len(nums):
        j = i
        if i + 1 < len(nums) and abs(nums[i + 1] - nums[i]) == 1:
            step = nums[i + 1] - nums[i]
            while j + 1 < len(nums) and nums[j + 1] - nums[j] == step:
                j += 1
        out.append(str(nums[i]) if j == i else "%d-%d" % (nums[i], nums[j]))
        i = j + 1
    return ",".join(out)


def iso(t):
    return datetime.datetime.fromtimestamp(t, datetime.timezone.utc).strftime("%Y-%m-%d %H:%M:%S")


def parse_contents(text):
    """CONTENTS -> rows (dir, mode, uid, gid, major, minor, name, diskname)."""
    rows = []
    cur = "/"
    for line in text.split("\n"):
        if not line:
            continue
        if line[0] == "/":
            cur = line
            continue
        f = line.split()
        if f[0] == "l":
            rows.append((cur, "l", "", "", "", "", f[1], ""))
        elif f[0][0] in "bc":
            rows.append((cur, f[0], f[1], f[2], f[3], f[4], f[5], ""))
        else:
            rows.append((cur, f[0], f[1], f[2], "", "", f[3], f[4] if len(f) > 4 else ""))
    return rows


def free_lists(fs):
    """The list of the super block and of every chain block as stored (entry 0 links to the next); the chain blocks."""
    sb = fs.block(1)
    nfree, = struct.unpack(">h", sb[6:8])
    lst = list(struct.unpack(">50I", sb[8:208]))[:nfree]
    out = [("sb", lst)]
    chain = []
    while lst[0]:
        chain.append(lst[0])
        b = fs.block(lst[0])
        k, = struct.unpack(">h", b[:2])
        lst = list(struct.unpack(">50I", b[2:202]))[:k]
        out.append((str(chain[-1]), lst))
    return out, chain


def writer(name, head):
    w = csv.writer(open(os.path.join(HERE, "legacy", name), "w", newline=""), lineterminator="\n")
    w.writerow(head)
    return w


def main():
    images = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "..", "..", "tmp", "wega31_disks")
    os.makedirs(os.path.join(HERE, "legacy", "blocks"), exist_ok=True)
    man = csv.writer(open(os.path.join(HERE, "manifest.csv"), "w", newline=""), lineterminator="\n")
    man.writerow(["floppy", "dir", "mode", "uid", "gid", "major", "minor", "name", "diskname"])
    tim = writer("times.csv", ["floppy", "name", "atime", "mtime", "ctime", "mtime_utc"])
    sup = writer("super.csv", ["floppy", "s_isize", "s_fsize", "s_time", "s_tfree", "s_tinode", "s_m", "s_n", "s_fname",
                               "s_fpack", "s_inode", "s_free_tail", "s_inode_tail"])
    fre = writer("freelist.csv", ["floppy", "where", "entries"])
    ino = writer("inodes.csv", ["floppy", "inode", "name", "data", "indirect", "raw", "mode", "uid", "gid"])
    den = writer("dirents.csv", ["floppy", "inode", "name"])
    nblocks = 0
    for fl in FLOPPIES:
        fs = WegaFs(os.path.join(images, "w31%s.raw" % fl))
        sb = fs.block(1)
        isize, fsize = struct.unpack(">HI", sb[:6])
        ninode, = struct.unpack(">h", sb[208:210])
        sinode = list(struct.unpack(">100H", sb[210:410]))[:ninode]
        t, tfree, tinode, m, n = struct.unpack(">IIHhh", sb[414:428])
        fname = sb[428:434].split(b"\0")[0].decode()
        fpack = sb[434:440].split(b"\0")[0].decode()
        assert sb[410:414] == bytes(4) and not any(sb[440:]), fl
        assert (m, n) == (1, 72) and fsize == 1440, fl
        nfree, = struct.unpack(">h", sb[6:8])
        ftail = list(struct.unpack(">50I", sb[8:208]))[nfree:]	# the entries of the lists behind the used ones (stale)
        itail = list(struct.unpack(">100H", sb[210:410]))[ninode:]
        sup.writerow([fl, isize, fsize, t, tfree, tinode, m, n, fname, fpack, runs(sinode), runs(ftail), runs(itail)])

        lists, chain = free_lists(fs)
        free = set(chain)
        for where, lst in lists:
            fre.writerow([fl, where, runs(lst)])
            free.update(lst[1:])

        root = fs.inode(2)
        rdata = fs.read_file(root)
        names = {}
        for k in range(0, len(rdata), 16):
            num, = struct.unpack(">H", rdata[k:k + 2])
            nm = rdata[k + 2:k + 16].split(b"\0")[0].decode("latin-1")
            den.writerow([fl, num, nm])
            if nm not in (".", "..") and num:
                names[nm] = num
        rows = parse_contents(fs.read_file(fs.lookup("/CONTENTS")).decode("ascii"))
        onfloppy = set(names)
        for r in rows:
            man.writerow([fl] + list(r))
            if r[1] != "l" and r[1][0] in "-n":
                onfloppy.discard(r[6])
        extra = onfloppy - {"CONTENTS"}
        if extra:
            print("%s: on the floppy, not in CONTENTS: %s" % (fl, sorted(extra)))
            os.makedirs(os.path.join(HERE, "legacy", "extra"), exist_ok=True)
            for nm in extra:
                with open(os.path.join(HERE, "legacy", "extra", "w31%s.%s" % (fl, nm)), "wb") as f:
                    f.write(fs.read_file(fs.inode(names[nm])))

        used = set()
        inodes = {2: ("/", root)}
        for nm, num in names.items():
            inodes[num] = (nm, fs.inode(num))
        tim.writerow([fl, "/", root.atime, root.mtime, root.ctime, iso(root.mtime)])
        for num in sorted(inodes, key=lambda x: -x):
            nm, node = inodes[num]
            if num != 2:
                tim.writerow([fl, nm, node.atime, node.mtime, node.ctime, iso(node.mtime)])
            nb = (node.size + BS - 1) // BS
            data = fs.block_list(node)
            ind = []
            if nb > 10 and node.addr[10]:
                ind.append(node.addr[10])
            if nb > 10 + 128 and node.addr[11]:
                ind.append(node.addr[11])
                d = fs.block(node.addr[11])
                for k in range(128):
                    p, = struct.unpack(">I", d[4 * k:4 * k + 4])
                    if p and nb > 10 + 128 + 128 * k:
                        ind.append(p)
            assert nb <= 10 + 128 + 128 * 128, (fl, nm)
            assert node.nlink == 1 or num == 2, (fl, nm, node.nlink)
            used.update(data)
            used.update(ind)
            ino.writerow([fl, num, nm, runs(data), runs(ind), "", "%o" % node.mode, node.uid, node.gid])
        for num in range(1, NINODES + 1):
            raw = fs.block(ILIST_FIRST + (num - 1) // 8)[((num - 1) % 8) * 64:][:64]
            if num not in inodes and raw != bytes(64):
                ino.writerow([fl, num, "", "", "", raw.hex(), "", "", ""])

        if fs.block(0) != FILL and fl != "root1":
            print("%s: block 0 is not 0xE5" % fl)
        for b in sorted(free - used):
            c = fs.block(b)
            if b in chain:
                if not any(c[202:]):	# the tail of a chain block is zero unless it is a left-over (the list is 202 bytes)
                    continue
            elif c == FILL:
                continue
            with open(os.path.join(HERE, "legacy", "blocks", "w31%s.%04d" % (fl, b)), "wb") as f:
                f.write(c)
            nblocks += 1
        both = free & used
        if both:
            print("%s: blocks both in a file and in the free list: %s" % (fl, runs(sorted(both))))
    print("%d block files" % nblocks)


if __name__ == "__main__":
    main()
