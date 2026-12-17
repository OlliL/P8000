#!/usr/bin/env python3
"""mkzfs.py - the sources as a WEGA file system in a partition of a hard disk image (CHD) for MAME: for the native build.

  mkzfs.py BLOCKS OFFSET IN.chd OUT.chd     a new file system of BLOCKS blocks (512 bytes) with the directory /src, written from block
                                            OFFSET on into a copy of IN.chd; IN.chd stays as it is
  mkzfs.py BLOCKS IMAGE                     the file system alone, as a raw image

BLOCKS and OFFSET are those of the kernel's table (md_sizes; it prints them at boot: the size and the first block of md(0,x)).
Options in front of them:
  -t SECONDS   the time of all files and of the file system (default: 01/01/88). It has to lie in front of the date of the WEGA machine:
               make takes a source with a later time than its object for changed, always
  -w           the working tree as it is, not the last commit (the files git knows, with their changes)
  -n NAME      name of the file system (default /z), pack 1, as /etc/labelit writes them
  -o FILE      another file or directory into the root of the file system (may be repeated)
  -f           OUT.chd may exist already
CHDMAN: the chdman of MAME (default: beside the mame of mamerun.py).

Where OFFSET is on the disk: the controller keeps the first cylinder for itself (sector 0: its table PAR with the geometry and the bad tracks)
and leaves out the bad tracks; a block of the kernel is the same number of blocks behind it (p8k_wdc.cpp of the MAME driver). The geometry
is read from PAR, so the disk must have been formatted with sa.format. The file system is read back from OUT.chd and compared.

Names: 14 characters (DIRSIZ), a longer one is an error. Everything belongs to root, modes 755 and 644."""
import getopt
import io
import os
import re
import subprocess
import sys
import tarfile
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import wegafs  # noqa: E402

REPO = os.path.normpath(os.path.join(HERE, '..', '..'))
BS = wegafs.BSIZE
T88 = 567993600         # 01/01/88 00:00 GMT
CHDMAN = os.environ.get('CHDMAN') or os.path.join(os.path.dirname(os.environ.get('MAME_BIN', '/mnt/share/git/mame/mame')), 'chdman')
PAR, BTT = 8, 0x88   # sector 0 (p8k_wdc.h): the geometry at PAR + 15, the bad tracks at BTT


def die(s):
    sys.exit('mkzfs: ' + s)


def sources(work):
    """{path: (executable, data)} of src"""
    if work:
        fs = subprocess.run(['git', 'ls-files', '-z', 'src'], cwd=REPO, check=True, stdout=subprocess.PIPE).stdout.decode().split('\0')
        fs = [(f, os.path.join(REPO, f)) for f in fs if f]
        return {f: (os.access(p, os.X_OK), open(p, 'rb').read()) for f, p in fs if os.path.isfile(p)}
    tar = subprocess.run(['git', 'archive', 'HEAD', 'src'], cwd=REPO, check=True, stdout=subprocess.PIPE).stdout
    tf = tarfile.open(fileobj=io.BytesIO(tar))
    for m in tf:
        if not (m.isfile() or m.isdir()):
            die('%s: neither a file nor a directory' % m.name)
    return {m.name: (bool(m.mode & 0o100), tf.extractfile(m).read()) for m in tf if m.isfile()}


def extra(path):
    """-o: the same for another file or directory, under its last name"""
    path = path.rstrip('/')
    top = os.path.dirname(path)
    if not os.path.isdir(path):
        return {os.path.basename(path): (os.access(path, os.X_OK), open(path, 'rb').read())}
    res = {}
    for d, _, fs in os.walk(path):
        for f in fs:
            p = os.path.join(d, f)
            res[os.path.relpath(p, top)] = (os.access(p, os.X_OK), open(p, 'rb').read())
    return res


class Maker:
    """the files into the empty file system of wegafs.format_fs: the i-nodes in order, a directory written once"""
    def __init__(self, path, blocks, t, name):
        wegafs.format_fs(path, blocks, t)
        self.d, self.t, self.next = wegafs.Disk(path), t, 3
        self.last = (self.d.isize - 2) * wegafs.INOPB
        self.name = name

    def inode(self):
        if self.next > self.last:
            die('out of i-nodes')
        self.next += 1
        return self.next - 1

    def directory(self, num, up, tree, slots=0):
        ent = [(num, '.'), (up, '..')]
        subs = 0
        for name, x in sorted(tree.items()):
            n = self.inode()
            ent.append((n, name))
            if isinstance(x, dict):
                subs += 1
                self.directory(n, num, x, 158 if name == 'lost+found' else 0)    # free slots for fsck, as many as /etc/mlf makes
            else:
                ex, data = x
                self.d.write_inode(n, wegafs.IFREG | (0o755 if ex else 0o644), 1, 0, 0, len(data), self.d.write_data(data), self.t)
        body = b''.join(n.to_bytes(2, 'big') + s.encode('latin-1').ljust(14, b'\0') for n, s in ent) + bytes(16 * slots)
        if num == wegafs.ROOTINO:
            self.d.free_data(self.d.inode(num))
        self.d.write_inode(num, wegafs.IFDIR | 0o755, 2 + subs, 0, 0, len(body), self.d.write_data(body), self.t)

    def free(self):
        nf, lst, n = wegafs.be(self.d.sb, 6, 2), self.d.sb[8:208], 0
        while nf:
            b = wegafs.be(lst, 0, 4)
            n += nf - (not b)
            if not b:
                break
            fb = self.d.block(b)
            nf, lst = wegafs.be(fb, 0, 2), fb[2:202]
        return n

    def finish(self):
        sb = self.d.sb
        wegafs.put_be(sb, 208, 2, 0)            # no free i-nodes at hand: the kernel looks for them
        sb[210:410] = bytes(200)
        wegafs.put_be(sb, wegafs.SB_TINODE, 2, self.last - (self.next - 1))
        o = wegafs.SB_N + 2
        wegafs.put_be(sb, wegafs.SB_TFREE, 4, self.free())
        sb[o:o + 12] = self.name.encode('latin-1')[:6].ljust(6, b'\0') + b'1'.ljust(6, b'\0')
        self.d.save()


def build(path, blocks, t, name, files):
    tree, n = {'lost+found': {}}, 0
    for f, x in files.items():
        d, parts = tree, f.split('/')
        for p in parts:
            if len(p.encode('latin-1')) > wegafs.DIRENT - 2:
                die('%s: longer than 14 characters: %s' % (p, f))
        for p in parts[:-1]:
            d = d.setdefault(p, {})
        if parts[-1] in d:
            die('%s: twice' % f)
        d[parts[-1]] = x
        n += 1
    m = Maker(path, blocks, t, name)
    try:
        m.directory(wegafs.ROOTINO, wegafs.ROOTINO, tree)
    except ValueError as e:
        die('%s: %d blocks are not enough' % (e, blocks))
    m.finish()
    if os.path.getsize(path) > blocks * BS:
        die('the file system is larger than %d blocks' % blocks)
    os.truncate(path, blocks * BS)
    check(path, files)
    s = wegafs.Image(path).superblock()
    print('file system: %d blocks, %d files, %d blocks and %d i-nodes free' % (blocks, n, s['tfree'], s['tinode']))


def check(path, files):
    """read back: every file with its data, no block twice, used and free blocks together are all"""
    img = wegafs.Image(path)
    seen, got = set(), {}

    def use(b):
        if b in seen or not img.isize <= b < img.fsize:
            die('check: block %d' % b)
        seen.add(b)
    for p, ino in img.walk():
        for b in img.blocks(ino):
            use(b)
        n = (ino.size + BS - 1) // BS
        if n > 10:
            use(ino.addr[10])
        if n > 138:
            use(ino.addr[11])
            ib = img.block(ino.addr[11])
            for k in range((n - 138 + 127) // 128):
                use(wegafs.be(ib, 4 * k, 4))
        if ino.kind() == wegafs.IFREG:
            got[p[1:]] = img.read(ino)
    if got != {f: x[1] for f, x in files.items()}:
        die('check: the files differ')
    sb, n = img.block(1), 0
    nf, lst = wegafs.be(sb, 6, 2), sb[8:208]
    while True:
        a = [wegafs.be(lst, 4 * k, 4) for k in range(nf)]
        for b in a[1:]:
            use(b)
        if not a or not a[0]:
            break
        use(a[0])
        nf, lst = wegafs.be(img.block(a[0]), 0, 2), img.block(a[0])[2:202]
    if len(seen) != img.fsize - img.isize:
        die('check: %d of %d blocks' % (len(seen), img.fsize - img.isize))


def tracks(par, size):
    """sectors of a track, sectors of the first cylinder, the bad tracks; from sector 0"""
    if par[:7] != b'WDC_4.2':
        die('sector 0 has no table of the controller: is the disk formatted (sa.format)?')
    cyl, heads, sec = par[PAR + 15] | par[PAR + 16] << 8, par[PAR + 17], par[PAR + 18]
    if not cyl or not heads or not sec or cyl * heads * sec * BS > size:
        die('geometry %d/%d/%d does not fit the image of %d bytes' % (cyl, heads, sec, size))
    n = par[BTT] | par[BTT + 1] << 8
    bad = [(par[BTT + 2 + i] << 8 | par[BTT + 3 + i]) * heads + par[BTT + 4 + i] for i in range(0, n if n <= 120 else 0, 3)]
    bad = [b for b in bad if b >= heads]        # the first cylinder is not in the blocks of the kernel
    print('disk: %d cylinders, %d heads, %d sectors, %d bad tracks: %d blocks' % (cyl, heads, sec, len(bad), ((cyl - 1) * heads - len(bad)) * sec))
    return cyl * heads, sec, heads * sec, bad


def place(block, geo):
    """the sector of the image of a block of the kernel"""
    ntr, sec, first, bad = geo
    tr, s = divmod(block + first, sec)
    for b in bad:
        if b <= tr:
            tr += 1
    if tr >= ntr:
        die('block %d lies behind the end of the disk' % block)
    return tr * sec + s


def chdman(*a):
    r = subprocess.run([CHDMAN, *a], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors='replace')
    if r.returncode:
        die('chdman %s: %s' % (a[0], r.stdout.strip()[-300:]))
    return r.stdout


def into(fs, blocks, offset, src, dst, force, tmp):
    raw = os.path.join(tmp, 'disk')
    m = re.search(r'CYLS:(\d+),HEADS:(\d+),SECS:(\d+),BPS:(\d+)', chdman('info', '-i', src))
    if not m or m[4] != '512':
        die('%s: no hard disk with sectors of 512 bytes' % src)
    chdman('extracthd', '-i', src, '-o', raw)
    with open(raw, 'r+b') as h:
        geo = tracks(h.read(BS), os.path.getsize(raw))
        place(offset + blocks - 1, geo)
        h.seek(place(offset + 1, geo) * BS)
        old = h.read(BS)
        was, isz = wegafs.be(old, 2, 4), wegafs.be(old, 0, 2)
        if 2 < isz < was < 1 << 24:             # a file system stands there
            print('at block %d: a file system of %d blocks' % (offset, was))
            if was != blocks and not force:
                die('its size is not %d: wrong OFFSET or BLOCKS? (-f: write all the same)' % blocks)
        else:
            print('at block %d: no file system' % offset)
        data = open(fs, 'rb').read()
        for b in range(blocks):
            h.seek(place(offset + b, geo) * BS)
            h.write(data[b * BS:(b + 1) * BS])
    chdman('createhd', '-i', raw, '-o', dst, '-c', 'none', '-chs', ','.join(m.groups()[:3]), '-ss', '512', *(['-f'] if force else []))
    back = os.path.join(tmp, 'back')
    chdman('extracthd', '-i', dst, '-o', back)
    with open(back, 'rb') as h:
        for b in range(blocks):
            h.seek(place(offset + b, geo) * BS)
            if h.read(BS) != data[b * BS:(b + 1) * BS]:
                die('%s: block %d was not written' % (dst, b))
    print('%s: the file system at block %d (sector %d of the image)' % (dst, offset, place(offset, geo)))


def main():
    try:
        opt, av = getopt.getopt(sys.argv[1:], 't:wn:o:f')
    except getopt.GetoptError as e:
        die(str(e))
    if len(av) not in (2, 4) or not av[0].isdigit() or len(av) == 4 and not av[1].isdigit():
        print(__doc__)
        return 2
    o = dict(opt)
    blocks, t = int(av[0]), int(o.get('-t', T88))
    if blocks // 25 * wegafs.INOPB > 65535:
        die('%d blocks: more than 65535 i-nodes (at most 204799 blocks)' % blocks)
    dst = av[-1]
    if os.path.exists(dst) and '-f' not in o:
        die('%s exists (-f: overwrite it)' % dst)
    if len(av) == 4 and (not os.path.isfile(av[2]) or os.path.exists(dst) and os.path.samefile(av[2], dst)):
        die('%s: no such file, or the same as %s' % (av[2], dst))
    files = sources('-w' in o)
    for k, v in opt:
        if k == '-o':
            files.update(extra(v))
    if len(av) == 2:
        build(dst, blocks, t, o.get('-n', '/z'), files)
        return 0
    with tempfile.TemporaryDirectory(dir=os.path.dirname(os.path.abspath(dst))) as tmp:
        fs = os.path.join(tmp, 'fs')
        build(fs, blocks, t, o.get('-n', '/z'), files)
        into(fs, blocks, int(av[1]), av[2], dst, '-f' in o, tmp)
    return 0


if __name__ == '__main__':
    sys.exit(main())
