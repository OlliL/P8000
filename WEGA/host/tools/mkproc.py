#!/usr/bin/env python3
"""mkproc.py PROC ...: the process table of the kernel as ps reads it: writes the memory of the machine mem.img (device: memory
mem.img; the format of a crash dump, host/tools/machimg.py: kernel segment 1 at click 0, segment 3 at click 0x800) and the swap
partition swap.img (device: swap image:swap.img) into the working directory. PROC is PID:PPID:UID:TTY:STATE:COMMAND[:START[:UTIME[:ARGS]]]

  TTY    co (the console), a number N (tty N), or ? (none)
  STATE  R running, S sleeping, Z zombie, T stopped, I being made
  START  seconds since 1970 (default 599990000), UTIME the user time in seconds (default 0)
  ARGS   the command line ps -f shows (words separated by commas: /etc/cron,-x); without it ps -f shows [ COMMAND ]

What ps (/bin/ps, 3.2) reads: the number of table entries _Nproc and the symbols _proc and _swplo of /wega (the segmented addresses
0x01000034, 0x0300df58, 0x010005c0) in /dev/kmem; for a process in core (flag SLOAD) the user structure of 1394 bytes in /dev/mem at
p_addr * 256 (u_comm 1194, u_ttyd 482, u_ttyp 478, u_start 1212, u_utime 342, u_stime 346: measured with the compiler of the kernel,
sccvk, from the headers of src/head/sys), the layout of struct proc (36 bytes) as proc.h. Also _Nmount (0x01000032, 8) for df.
The process group of a process is its own when its name begins with - (a login shell) or its parent is 0, else its parent's: ps -a
leaves out the leaders. All numbers big endian (Z8000). ps -f shows [ COMMAND ] for a process without ARGS. With ARGS it finds them as the original does (measured with the system call trace of
the original): the process image is p_size = 4 clicks of 256 bytes from p_addr; ps reads the last word of its last block of 512 bytes (at
p_addr + 512 + 508): when it is below 256 the block is searched downwards from word 123 for a word of 0 (or -1), the string behind it
is the argument list up to the first '=' (the environment): NUL between the words become blanks. The model puts a zero word, the
words, a NUL and "E=" and filler up to the end of the block (508, a multiple of 4: measured, with other ends ps often shows [ COMMAND ]
instead), so that no word of the string is zero."""
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import machimg  # noqa: E402

STATE = {'R': 3, 'S': 1, 'Z': 5, 'T': 6, 'I': 4}


def main(args):
    m = machimg.Machine()
    m.seg(1, 0x000)
    m.seg(3, 0x800)
    m.kput(0x01000032, struct.pack('>H', 8))	# _Nmount
    m.kput(0x01000034, struct.pack('>H', len(args) + 2))	# _Nproc
    procs = b''
    pgrp = {}
    for a in args:	# the process group: a login shell (name begins with -) and init lead their own, the others belong to their parent's
        f = a.split(':')
        pgrp[int(f[0])] = int(f[0]) if f[5].startswith('-') or int(f[1]) == 0 else pgrp.get(int(f[1]), int(f[1]))
    for n, a in enumerate(args):
        f = a.split(':')
        pid, ppid, uid = int(f[0]), int(f[1]), int(f[2])
        tty = 0 if f[3] == '?' else (8 << 8 | 1 if f[3] == 'co' else 8 << 8 | int(f[3]))
        addr = 0x20 + n * 8
        b = bytearray(36)
        b[0], b[1] = STATE[f[4]], 1
        struct.pack_into('>hhhhhh', b, 10, uid, pgrp[pid], pid, ppid, addr, 4)
        u = bytearray(1394)
        u[1194:1208] = f[5].encode().ljust(14, b'\0')[:14]
        struct.pack_into('>H', u, 482, tty)
        struct.pack_into('>i', u, 478, 0x01000000 if tty else 0)
        struct.pack_into('>i', u, 1212, int(f[6]) if len(f) > 6 else 599990000)
        struct.pack_into('>i', u, 342, int(f[7]) if len(f) > 7 else 0)
        m.pput(addr << 8, bytes(u))	# the user block at p_addr (below segment 3)
        if len(f) > 8 and f[8]:
            body = b'\0'.join(w.encode() for w in f[8].split(',')) + b'\0E='
            body = body.ljust(max(16, (len(body) + 3) & ~3), b'x')	# up to the end of the block, a multiple of 4 (measured: otherwise ps finds no arguments)
            start = (508 - len(body)) & ~3
            blk = bytearray(512)
            blk[start:start + len(body)] = body	# the word before it is zero
            m.pput((addr << 8) + 512, bytes(blk))
        procs += bytes(b)
    m.kput(0x0300df58, procs)	# _proc
    m.write('mem.img', 0x100000)
    open('swap.img', 'wb').truncate(0x100000)


if __name__ == '__main__':
    main(sys.argv[1:])
