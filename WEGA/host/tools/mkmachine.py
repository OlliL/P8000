#!/usr/bin/env python3
"""mkmachine.py: the memory of a machine from its description (increment 162 step 5), for z8k-emu (`memory FILE` of the
run directory, host/z8k-emu/drv_mm.c: /dev/mem, /dev/kmem) and for the programs that read a crash dump (ps -k, pstat -c,
adb -k). Usage: mkmachine.py DESC OUTDIR [ROOT]: the machine lines of the file DESC (one per line, the words of
corpusrun's `machine:` lines); normally the corpus runner calls build() itself.

The image is a WEGA crash dump (kva.c, kpa.c of ps): the kernel's MMU table in the first 1024 bytes (the segment
descriptors at 256, 4 bytes each: base in clicks of 256 bytes, limit, attributes; a segment not mapped has CPUI, not for
the CPU: /dev/kmem gives ENXIO there), the physical memory from byte 1024. Every number big endian (Z8000).

What it holds, made of the lines (the layouts of the structures from kernel_layout.json, measured by mklayout.py with
the kernel's compiler; the addresses of the symbols from the name list):
  kernel FILE         the name list (a guest path, default /wega): the symbols, and the initialized data of the kernel
                      (the data of its segment 1: _Nproc 70, _Ninode 200, _Nmount 20, _swplo 1, ... as /wega has them)
                      at the place of that segment: a quiet system's values, not invented
  segment N [base=CLICK] [limit=L] [attr=A]   the descriptor of kernel segment N; default: segment 1 at click 0,
                      segment 3 at click 0x100, both limit 0xff (64 KB), attributes 0; the others CPUI
  ram BYTES           the installed memory (default 0x100000): the image is that long at least
  set SYMBOL VALUE [SIZE]   VALUE (a number) in SIZE bytes (1, 2, 4; default 2) at the symbol
  raw ADDR HEX        bytes at ADDR: SYMBOL[+OFF], phys:PA, or proc:PID+OFF (an offset in the process image at p_addr)
  proc PID [KEY=VALUE ...]   an entry of the proc table (_proc, the order of the lines) and the user block of the process:
      ppid=N uid=N pgrp=N   (pgrp default: its own for a login shell, cmd -..., or a child of 0; else its parent's)
      state=S|R|Z|T|I|W     (default S); Z: the entry is a struct xproc (xp_xstat, xp_utime, xp_stime)
      flag=N                (default SLOAD, 1; swapped: 0)  pri=N cpu=N nice=N (default 0, 0, 20: NZERO)
      addr=CLICK size=CLICKS (default: the next free clicks from 0x200, 0x20 clicks)  wchan=ADDR
      cmd=NAME              u_comm (u_procp: the entry of the process)   tty=NAME (a terminal of /dev: u_ttyd its number, u_ttyp its struct tty in _sio)
      start=S utime=N stime=N   u_start (default: the time line of the machine), u_utime, u_stime
      args=A,B,...          the command line ps -f finds: a zero word, the words, a NUL and E= at the end of the last
                            block of 512 bytes of the image (ps searches there when the last word is below 256)
      argp=ADDR             the last word of the image (ps -f: a pointer to the arguments)
      swapped               not in core: the user block goes to the swap partition (md1 of the run directory) at
                            (p_addr + _swplo) << 9; the entry has no SLOAD
      p_NAME=V, xp_NAME=V, u_NAME=V   any member of struct proc, xproc, user
  inode DEV NUMBER [KEY=V ...]   an entry of _inode (in the order of the lines): i_dev the number of DEV (a name of /dev),
                      i_number; count=N (default 1), any i_NAME=V; rdev=DEV (i_rdev of a special file)
  file inode=DEV:NUMBER [KEY=V ...]   an entry of _file: f_inode the address of that inode entry; count=N (1), flag=N
  text inode=DEV:NUMBER [KEY=V ...]   an entry of _text: x_iptr that inode; any x_NAME=V
  tty N [KEY=V ...]   the struct tty of sio line N (_sio + N * its size): rawq=, canq=, outq= the characters in a
                      queue (c_cc), any t_NAME=V
  regs NAME=V ...     the registers of the dump (the first 40 bytes: 20 words as adb -k reads them, setup.c setcor):
                      r0 .. r14, sp (r15), fcw (word 17), pc (a segmented address SEG << 24 | OFF: word 18 the
                      segment SEG << 8, word 19 the offset); the other words 0
  dump FILE           the image also as FILE of the case directory (a crash dump for -k)
A VALUE is a number (as C: 0x.. hex, 0.. octal), a name of /dev for a device number, or proc:PID, inode:DEV:NUMBER, text:N, file:N, a
SYMBOL[+OFF]: the kernel address of it."""
import json
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import sout  # noqa: E402

LAYOUT = json.load(open(os.path.join(HERE, 'kernel_layout.json')))
DEVTAB = os.path.join(HERE, '..', 'z8k-emu', 'devtab.wega')
KINDS = ('kernel', 'segment', 'ram', 'set', 'raw', 'proc', 'inode', 'file', 'text', 'tty', 'regs', 'dump')
CPUI = 0o4
STATE = {'S': 1, 'W': 2, 'R': 3, 'I': 4, 'Z': 5, 'T': 6}
SLOAD = 1
NZERO = 20
UBASE, USIZE = 0x200, 0x20		# the first click of the process images, their default size (clicks)
SWAP_BLOCKS = 3000			# md1, the swap partition (md_sizes of conf/wpar.c)


class Error(Exception):
    pass


def cnum(v):
    """a number as C writes it: 0x.. hex, 0.. octal, else decimal"""
    if len(v) > 1 and v[0] == '0' and v[1] not in 'xX':
        return int(v, 8)
    return int(v, 0)


def devnums():
    """the numbers of the names of WEGA's /dev (devtab.wega): name -> major << 8 | minor"""
    out, last = {}, None
    for l in open(DEVTAB).read().split('\n'):
        w = l.split()
        if len(w) == 6 and w[0][0] in 'bc':
            last = int(w[3]) << 8 | int(w[4])
            out[w[5]] = last
        elif len(w) == 2 and w[0] == 'l' and last is not None:
            out[w[1]] = last
    return out


_KERNELS = {}


def kernel_of(path, name):
    """the name list (s.out) of path, parsed once per process (the runner builds a machine for every case)"""
    try:
        st = os.stat(path)
        key = (path, st.st_mtime_ns, st.st_size)
        if key not in _KERNELS:
            k = sout.SOut(open(path, 'rb').read())
            k.sym = {y['name']: y['value'] for y in k.symbols}
            _KERNELS[key] = k
        return _KERNELS[key]
    except (OSError, ValueError) as e:
        raise Error('kernel %s: %s' % (name, e))


class Machine:
    def __init__(self, lines, root, clock=0):
        self.lines = lines
        self.root = root
        self.clock = clock
        self.dev = devnums()
        kern = [l for l in lines if l[0] == 'kernel']
        self.kernel = kern[-1][1] if kern else '/wega'
        k = kernel_of(root + self.kernel, self.kernel)
        self.sym = k.sym
        self.mmu = bytearray(1024)
        self.segs = {}
        for n in range(64):
            struct.pack_into('>HBB', self.mmu, 256 + 4 * n, 0, 0, CPUI)
        for n, base in ((1, 0x000), (3, 0x100)):
            self.segment(n, base, 0xff, 0)
        for l in lines:
            if l[0] == 'segment':
                kv = self.kv(l[2:], ('base', 'limit', 'attr'))
                b, lim, at = self.segs.get(cnum(l[1]), (0, 0xff, 0))
                self.segment(cnum(l[1]), self.num(kv.get('base', b)), self.num(kv.get('limit', lim)),
                             self.num(kv.get('attr', at)))
        self.mem = bytearray()
        for i, kind, off, size in k.section_ranges():	# the initialized data of the kernel at its segment
            if kind == 'data' and k.segs[i]['segno'] in self.segs:
                self.pput(self.segs[k.segs[i]['segno']][0] << 8, k.image[off:off + size])
        self.swap = {}

    # ---- addresses and values
    def segment(self, n, base, limit, attr):
        struct.pack_into('>HBB', self.mmu, 256 + 4 * n, base, limit, attr)
        self.segs[n] = (base, limit, attr)

    def pput(self, pa, data):
        if len(self.mem) < pa + len(data):
            self.mem.extend(b'\0' * (pa + len(data) - len(self.mem)))
        self.mem[pa:pa + len(data)] = data

    def phys(self, ka):
        """the physical address of the kernel address ka (segment << 24 | offset)"""
        s = ka >> 24 & 0x7f
        if s not in self.segs:
            raise Error('kernel address %08x: segment %d not mapped' % (ka, s))
        return (self.segs[s][0] << 8) + (ka & 0xffff)

    def symbol(self, name):
        if name not in self.sym:
            raise Error('no symbol %s in %s' % (name, self.kernel))
        return self.sym[name]

    @staticmethod
    def kv(words, allowed=None):
        out = {}
        for w in words:
            k, eq, v = w.partition('=')
            if allowed is not None and k not in allowed:
                raise Error('unknown key %s (%s)' % (k, ' '.join(allowed)))
            out[k] = v if eq else True
        return out

    def num(self, v):
        """a number, a name of /dev (its device number), proc:PID, inode:DEV:N, text:N, file:N, SYMBOL[+OFF]"""
        if isinstance(v, int):
            return v
        try:
            return cnum(v)
        except ValueError:
            pass
        if v in self.dev:
            return self.dev[v]
        kind, _, rest = v.partition(':')
        if kind in ('proc', 'inode', 'text', 'file') and rest:
            return self.ref[kind](rest)
        base, _, off = v.partition('+')
        return self.symbol(base) + (cnum(off) if off else 0)

    def field(self, buf, struc, name, v):
        m = LAYOUT[struc]['members'].get(name)
        if not m:
            raise Error('struct %s has no member %s' % (struc, name))
        off, size, el = m
        if el == 1 and size > 1:	# a char array: the text
            buf[off:off + size] = str(v).encode('latin-1')[:size].ljust(size, b'\0')
        elif size in (1, 2, 4):
            buf[off:off + size] = (self.num(v) & ((1 << 8 * size) - 1)).to_bytes(size, 'big')
        else:
            raise Error('struct %s member %s: %d bytes, not a number' % (struc, name, size))

    def fields(self, buf, struc, prefix, kv):
        for k, v in kv.items():
            if k.startswith(prefix):
                self.field(buf, struc, k, v)

    # ---- the tables
    def build(self):
        L = self.lines
        procs = [l for l in L if l[0] == 'proc']
        inodes = [l for l in L if l[0] == 'inode']
        files = [l for l in L if l[0] == 'file']
        texts = [l for l in L if l[0] == 'text']
        isz, fsz, tsz, psz = (LAYOUT[s]['size'] for s in ('inode', 'file', 'text', 'proc'))
        ino_at = {'%s:%s' % (l[1], l[2]): self.symbol('_inode') + isz * i for i, l in enumerate(inodes)}
        pid_at = {l[1]: self.symbol('_proc') + psz * i for i, l in enumerate(procs)}

        def ino(r):
            if r not in ino_at:
                raise Error('no inode %s' % r)
            return ino_at[r]

        def pid(r):
            if r not in pid_at:
                raise Error('no proc %s' % r)
            return pid_at[r]
        self.ref = {'inode': ino, 'proc': pid, 'text': lambda r: self.symbol('_text') + tsz * int(r),
                    'file': lambda r: self.symbol('_file') + fsz * int(r)}
        for l in L:
            if l[0] == 'set':
                size = int(l[3]) if len(l) > 3 else 2
                self.pput(self.phys(self.symbol(l[1])), (self.num(l[2]) & ((1 << 8 * size) - 1)).to_bytes(size, 'big'))
        for i, l in enumerate(inodes):
            kv = self.kv(l[3:])
            b = bytearray(isz)
            self.field(b, 'inode', 'i_dev', self.num(l[1]))
            self.field(b, 'inode', 'i_number', cnum(l[2]))
            self.field(b, 'inode', 'i_count', kv.pop('count', 1))
            if 'rdev' in kv:	# i_rdev: i_blks.i_p.i_a[0], a long
                off = LAYOUT['inode']['members']['i_blks'][0]
                b[off:off + 4] = self.num(kv.pop('rdev')).to_bytes(4, 'big')
            self.fields(b, 'inode', 'i_', kv)
            self.pput(self.phys(ino_at['%s:%s' % (l[1], l[2])]), bytes(b))
        for tab, struc, pre, lines in (('_file', 'file', 'f_', files), ('_text', 'text', 'x_', texts)):
            for i, l in enumerate(lines):
                kv = self.kv(l[1:])
                b = bytearray(LAYOUT[struc]['size'])
                if 'inode' in kv:
                    self.field(b, struc, 'f_inode' if struc == 'file' else 'x_iptr', ino(kv.pop('inode')))
                if struc == 'file':
                    self.field(b, 'file', 'f_count', kv.pop('count', 1))
                    if 'flag' in kv:
                        self.field(b, 'file', 'f_flag', kv.pop('flag'))
                self.fields(b, struc, pre, kv)
                self.pput(self.phys(self.symbol(tab) + LAYOUT[struc]['size'] * i), bytes(b))
        for l in L:
            if l[0] == 'tty':
                b = bytearray(LAYOUT['tty']['size'])
                kv = self.kv(l[2:])
                for q in ('rawq', 'canq', 'outq'):	# the count of characters of a queue (struct clist c_cc)
                    if q in kv:
                        off = LAYOUT['tty']['members']['t_' + q][0] + LAYOUT['clist']['members']['c_cc'][0]
                        b[off:off + 2] = self.num(kv.pop(q)).to_bytes(2, 'big')
                self.fields(b, 'tty', 't_', kv)
                self.pput(self.phys(self.symbol('_sio') + LAYOUT['tty']['size'] * cnum(l[1])), bytes(b))
        self.procs(procs)
        for l in L:
            if l[0] == 'raw':
                self.raw(l[1], bytes.fromhex(l[2]))
        for l in L:
            if l[0] == 'regs':
                for k, v in self.kv(l[1:]).items():
                    v = self.num(v)
                    if k == 'pc':
                        struct.pack_into('>HH', self.mmu, 36, (v >> 24 & 0x7f) << 8, v & 0xffff)
                    else:
                        n = 15 if k == 'sp' else 17 if k == 'fcw' else int(k[1:]) if k[:1] == 'r' and k[1:].isdigit() else -1
                        if not 0 <= n <= 17:
                            raise Error('regs: %s (r0 .. r14, sp, fcw, pc)' % k)
                        struct.pack_into('>H', self.mmu, 2 * n, v & 0xffff)
        ram = [l for l in L if l[0] == 'ram']
        self.ram = max(len(self.mem), cnum(ram[-1][1]) if ram else 0x100000)

    def procs(self, procs):
        kvs = [self.kv(l[2:]) for l in procs]
        pgrp = {}
        for l, kv in zip(procs, kvs):	# the process group: a login shell and the children of 0 lead their own
            p, pp = int(l[1]), int(kv.get('ppid', 0))
            pgrp[p] = int(kv['pgrp']) if 'pgrp' in kv else (
                p if str(kv.get('cmd', '')).startswith('-') or pp == 0 else pgrp.get(pp, pp))
        nxt = UBASE
        self.paddr = {}
        self.live = UBASE
        for i, (l, kv) in enumerate(zip(procs, kvs)):
            p = int(l[1])
            st = kv.get('state', 'S')
            if st not in STATE:
                raise Error('proc %d: state %s (%s)' % (p, st, ' '.join(STATE)))
            size = self.num(kv.get('size', USIZE))
            addr = self.num(kv['addr']) if 'addr' in kv else nxt
            nxt = max(nxt, addr + size)
            self.live = max(self.live, nxt)
            self.paddr[str(p)] = addr
            swapped = 'swapped' in kv
            zomb = st == 'Z'
            s = 'xproc' if zomb else 'proc'
            pre = 'xp_' if zomb else 'p_'
            b = bytearray(LAYOUT['proc']['size'])
            f = lambda n, v: self.field(b, s, pre + n, v)	# noqa: E731
            f('stat', STATE[st])
            f('flag', kv.get('flag', 0 if swapped or zomb else SLOAD))
            f('pri', kv.get('pri', 0))
            f('cpu', kv.get('cpu', 0))
            f('nice', kv.get('nice', NZERO))
            f('uid', kv.get('uid', 0))
            f('pgrp', pgrp[p])
            f('pid', p)
            f('ppid', kv.get('ppid', 0))
            if zomb:
                f('utime', kv.get('utime', 0))
                f('stime', kv.get('stime', 0))
            else:
                f('addr', addr)
                f('size', size)
                if 'wchan' in kv:
                    f('wchan', kv['wchan'])
            self.fields(b, s, pre, {k: v for k, v in kv.items() if k.startswith(pre)})
            self.pput(self.phys(self.symbol('_proc') + LAYOUT['proc']['size'] * i), bytes(b))
            if zomb:
                continue
            u = bytearray(LAYOUT['user']['size'])
            if 'cmd' in kv:
                self.field(u, 'user', 'u_comm', kv['cmd'])
            if 'tty' in kv and kv['tty'] != '?':
                d = self.num(kv['tty'])
                self.field(u, 'user', 'u_ttyd', d)
                self.field(u, 'user', 'u_ttyp', self.symbol('_sio') + LAYOUT['tty']['size'] * (d & 0xff))
            self.field(u, 'user', 'u_procp', self.symbol('_proc') + LAYOUT['proc']['size'] * i)	# its proc entry
            self.field(u, 'user', 'u_start', kv.get('start', self.clock))
            self.field(u, 'user', 'u_utime', kv.get('utime', 0))
            self.field(u, 'user', 'u_stime', kv.get('stime', 0))
            self.fields(u, 'user', 'u_', kv)
            if swapped:
                sw = (addr + self.swplo()) << 9
                self.swap[sw] = bytes(u)
                continue
            img = addr << 8
            self.pput(img, bytes(u))
            top = img + (size << 8) - 512	# the last block of 512 bytes of the image
            if 'args' in kv:
                body = b'\0'.join(w.encode('latin-1') for w in kv['args'].split(',')) + b'\0E='
                body = body.ljust(max(16, (len(body) + 3) & ~3), b'x')	# up to the end of the block, a multiple of 4
                at = (508 - len(body)) & ~3
                self.pput(top + at, body)	# the word before it stays zero
            if 'argp' in kv:
                self.pput(top + 508, self.num(kv['argp']).to_bytes(4, 'big'))

    def swplo(self):
        at = self.phys(self.symbol('_swplo'))
        return int.from_bytes(self.mem[at:at + 4], 'big')

    def raw(self, where, data):
        if where.startswith('phys:'):
            self.pput(cnum(where[5:]), data)
        elif where.startswith('proc:'):
            p, _, off = where[5:].partition('+')
            if p not in self.paddr:
                raise Error('raw %s: no proc %s' % (where, p))
            self.pput((self.paddr[p] << 8) + (cnum(off) if off else 0), data)
        else:
            self.pput(self.phys(self.num(where)), data)

    def image(self):
        return bytes(self.mmu) + bytes(self.mem)

    def kernel_file(self):
        """the file kernel of the run directory: what z8k-emu needs to keep the live process table (ktab.c)"""
        out = ['sym %s 0x%08x' % (n, self.sym[n]) for n in ('_proc', '_Nproc', '_sio') if n in self.sym]
        for s, names in (('proc', ('p_stat', 'p_flag', 'p_pri', 'p_nice', 'p_uid', 'p_pgrp', 'p_pid', 'p_ppid', 'p_addr', 'p_size',
                                   'p_wchan')),
                         ('user', ('u_comm', 'u_ttyd', 'u_ttyp', 'u_start', 'u_utime', 'u_procp', 'u_uid', 'u_gid', 'u_ruid', 'u_rgid')),
                         ('tty', ())):
            out.append('struct %s %d' % (s, LAYOUT[s]['size']))
            out += ['member %s %d %d' % (n, LAYOUT[s]['members'][n][0], LAYOUT[s]['members'][n][1]) for n in names]
        out.append('live 0x%x 0x%x' % (self.live, USIZE))
        return ''.join(l + '\n' for l in out)


def build(lines, outdir, root, casedir=None, clock=0):
    """the machine of the lines (lists of words; the kinds of KINDS) into outdir: mem.img, the swap partition disk.md1
    when a process is swapped; the dumps into casedir. The lines of the file machine of the run directory: [memory]"""
    m = Machine(lines, root, clock)
    m.build()
    img = m.image()
    size = 1024 + m.ram	# the installed memory: sparse behind the data
    with open(os.path.join(outdir, 'mem.img'), 'wb') as f:
        f.write(img)
        f.truncate(size)
    with open(os.path.join(outdir, 'kernel'), 'w') as f:
        f.write(m.kernel_file())
    if m.swap:
        with open(os.path.join(outdir, 'disk.md1'), 'wb') as f:
            f.truncate(SWAP_BLOCKS * 512)
            for at, data in sorted(m.swap.items()):
                f.seek(at)
                f.write(data)
    for l in lines:
        if l[0] == 'dump':
            with open(os.path.join(casedir or outdir, l[1]), 'wb') as f:
                f.write(img)
                f.truncate(size)
    return ['memory %s' % os.path.join(outdir, 'mem.img')]


def main(args):
    if len(args) not in (2, 3):
        print(__doc__)
        return 2
    import shlex
    lines = [shlex.split(l) for l in open(args[0]) if l.strip() and not l.startswith('#')]
    root = args[2] if len(args) > 2 else os.environ.get('WEGA_ROOT', '')
    try:
        build(lines, args[1], root)
    except Error as e:
        print('mkmachine: %s' % e)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
