#!/usr/bin/env python3
"""execcov.py - how much of the code of an original program the runs under z8k-emu with Z8K_COVER=FILE executed.

  execcov.py [-u] [-p PROC] IMAGE=BINARY:NM COVERFILE ...

IMAGE is the guest path as the records name it (/bin/as, /lib/as2); BINARY the program file to disassemble (the
original, its code: host/tools/sdis.py -l); NM the output of nm on a build with symbols that is byte-identical with it
(the names of the procedures). Every record of the COVERFILEs for IMAGE is merged (the addresses each ran). Printed:
the instructions executed of all, then per procedure (by address) the executed and all instructions; -u only the
procedures not complete, with the addresses not reached; -p PROC the instructions of one procedure, a mark on those not
reached. Several IMAGE=... may be given before the files.
"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))


def instructions(binary):
    """{address: text} of the code of binary (nonsegmented): the text segments only (a program with separate I and D
    space, E711, has its data at the same addresses: sdis lists them after the text)"""
    out = subprocess.run([sys.executable, os.path.join(HERE, 'sdis.py'), '-l', binary], capture_output=True,
                         text=True).stdout
    ins = {}
    text = True
    for line in out.split('\n'):
        h = re.match(r'^// segment table entry .*, (\w+), \d+ bytes', line)
        if h:
            text = h.group(1) == 'text'
            continue
        m = re.match(r'^([0-9a-f]{4}) [0-9a-f ]+\t(.*)$', line)
        if m and text:
            ins[int(m.group(1), 16)] = m.group(2).replace('\t', ' ')
    return ins


def procedures(nm):
    """[(address, name)] of the text symbols of nm, by address (file symbols and local labels left out)"""
    ps = {}
    for line in open(nm):
        p = line.split()
        if len(p) == 3 and p[1] in 'Tt' and not p[2].endswith('.o') and not re.match(r'^L\w*_[0-9a-f]+$', p[2]):
            ps.setdefault(int(p[0], 16), p[2].lstrip('_'))
    return sorted(ps.items())


def records(files, image):
    seen = set()
    for f in files:
        for line in open(f):
            p = line.split()
            if p and p[0] == image:
                seen.update(int(x, 16) for x in p[1:])
    return seen


def main():
    args = sys.argv[1:]
    only_open = False
    one = None
    images = []
    while args and (args[0].startswith('-') or '=' in args[0]):
        a = args.pop(0)
        if a == '-u':
            only_open = True
        elif a == '-p':
            one = args.pop(0)
        else:
            image, rest = a.split('=', 1)
            binary, nm = rest.split(':', 1)
            images.append((image, binary, nm))
    if not images or not args:
        sys.exit(__doc__)
    for image, binary, nm in images:
        ins = instructions(binary)
        ran = records(args, image)
        ps = procedures(nm)
        addrs = sorted(ins)
        total = sum(1 for a in addrs if a in ran)
        print('%s: %d of %d instructions (%.1f %%)' % (image, total, len(addrs), 100.0 * total / max(1, len(addrs))))
        for k, (a, name) in enumerate(ps):
            b = ps[k + 1][0] if k + 1 < len(ps) else 0x10000
            body = [x for x in addrs if a <= x < b]
            if not body:
                continue
            hit = [x for x in body if x in ran]
            if one is not None:
                if name == one:
                    for x in body:
                        print('%s %04x %s' % (' ' if x in ran else '>', x, ins[x]))
                continue
            if only_open and len(hit) == len(body):
                continue
            line = '%04x %-20s %4d/%4d' % (a, name, len(hit), len(body))
            if only_open and hit:
                miss = [x for x in body if x not in ran]
                line += '  ' + ' '.join('%04x' % x for x in miss[:12]) + (' ...' if len(miss) > 12 else '')
            elif only_open:
                line += '  never'
            print(line)


if __name__ == '__main__':
    main()
