#!/usr/bin/env python3
"""libc.py COMMAND ...: the work with the libc of the old programs (host/recon/README.md, "Work with the libc").

  walk PROG OWNEND [LIBDIR]          which libc-vN a linked program was linked from: the walk, the gaps
  members [-a LIB] [-o OWNEND] PROG  the members and their revisions (-g: variant groups, --catalog)
  place [-u vN=PROG,..] PROG [START] which libc-vN can take a program: members, collisions, the order of the users
  table [-o FILE]                    host/LIBC_MEMBERS.md, the members of every reconstructed program
  groups [-n N] [-s] [-u PROG,..]    how few libc-vN the programs need; -u: can these programs share one
  cut SPEC PROG OUTDIR OWNOBJ.o      cut members out of a nonsegmented program as assembler (NAME/0_n.s)
  cut -s ...                         the same for a segmented program
  cut -d ...                         the data words of the segmented libc part (sld)
  fit SOURCE.c MODULE...             which compiler makes a module of oldlibc from a C source
  fit -a [-o OUT] [SOURCE ...]       the table: every source with every compiler against every member
  fit -s PROGRAM SEG:ADDR SOURCE.c   which segmented compiler makes a member of an old slibc
"""
import os
import sys

_RECON = os.path.dirname(os.path.abspath(__file__))
_TOOLS = os.path.normpath(os.path.join(_RECON, '..', 'tools'))
sys.path.insert(0, _RECON)
sys.path.insert(0, _TOOLS)

from collections import defaultdict
from sout import SOut, load_program
import concurrent.futures
import difflib
import glob
import hashlib
import json
import os
import paths
import random
import re
import shutil
import subprocess
import sys
import tempfile
import war
import z8k
import zcode


# ==============================================================================================================
# from recon/libc.py walk (prefix wl_)

wl_DOC = """libc.py walk PROGRAM OWNEND [LIBDIR]: which library a linked WEGA program was linked from.

Walks through the text of PROGRAM from OWNEND (hex: the end of the own code) and takes at each place the member of a library whose
code fits (addresses masked, the most equal bytes win), for each of LIBDIR/libc-vN.a and the shipped /lib/libc.a of the WEGA tree (default: src/lib of this
tree; make -C host oldroot builds them). Prints per library the bytes of the libc part it covers, best last, and for the best one
the walk: the members in order and each gap with its size, the place of a module this library does not have. A library with no gap is
the one to link: LIBC in the Makefile, then compare (bincmp.py). `fakcu` beside a gap is a false fit, a stray `ret`. WEGA=dir: the original tree."""

wl_WEGA = paths.WEGA_ROOT
wl_HERE = _TOOLS
wl_EMU = os.path.normpath(os.path.join(wl_HERE, '..', 'z8k-emu', 'z8k-emu'))


def wl_norm(t):
    return re.sub(r'%[0-9A-Fa-f]{1,8}\b', 'A', t)


def wl_load(path):
    o = SOut(open(path, 'rb').read())
    c = o.segs[0]['code']
    return bytes(o.image)[:c], c


def wl_members(lib):
    work = tempfile.mkdtemp()
    subprocess.run([wl_EMU, '-r', wl_WEGA, '/bin/ar', 'x', os.path.relpath(lib, work)], cwd=work, capture_output=True)
    out = []
    for f in sorted(os.listdir(work)):
        if f.endswith('.o'):
            try:
                code, c = wl_load(os.path.join(work, f))
                if c:
                    out.append((f[:-2], code, [wl_norm(t) for _, t in zcode.insns(code, 0, c, False)]))
            except Exception:
                pass
    return out


def wl_walk(gc, A, NA, addr, M, i):
    rows, gap, cov = [], None, 0
    while i < len(A):
        best = None
        for n, code, N in M:
            m = len(N)
            if m and NA[i:i + m] == N:
                a = addr[i]
                key = (len(code), sum(x == y for x, y in zip(gc[a:a + len(code)], code)))
                if best is None or key > best[0]:
                    best = (key, n, m)
        if best is None:
            gap = addr[i] if gap is None else gap
            i += 1
            continue
        if gap is not None:
            rows.append('# gap %x .. %x, %d bytes' % (gap, addr[i], addr[i] - gap))
            gap = None
        rows.append('%s\t# %x, %d bytes' % (best[1], addr[i], best[0][0]))
        cov += best[0][0]
        i += best[2]
    if gap is not None:
        rows.append('# gap %x .. end' % gap)
    return cov, rows


def wl_main():
    prog = sys.argv[1]
    pos = int(sys.argv[2], 16)
    d = sys.argv[3] if len(sys.argv) > 3 else os.path.normpath(os.path.join(wl_HERE, '..', '..', 'src', 'lib'))
    gc, cg = wl_load(prog)
    A = list(zcode.insns(gc, 0, cg, False))
    addr = [a for a, _ in A]
    NA = [wl_norm(t) for _, t in A]
    i = next(k for k, a in enumerate(addr) if a >= pos)
    res = []
    for lib in sorted(glob.glob(d + '/libc-v*.a')) + [os.path.join(wl_WEGA, 'lib', 'libc.a')]:
        cov, rows = wl_walk(gc, A, NA, addr, wl_members(lib), i)
        res.append((cov, sum(r.startswith('#') for r in rows), lib, rows))
    res.sort(key=lambda r: (r[0], -r[1]))
    for cov, gaps, lib, _ in res:
        print('%-14s %6d of %d bytes, %d gaps' % (os.path.basename(lib), cov, cg - addr[i], gaps))
    print('\n'.join(res[-1][3]))


# ==============================================================================================================
# from recon/libc.py members (prefix lv_)

lv_DOC = """Which libc members does a linked WEGA program contain, and which revision are they?

Usage: libc.py members [-a LIB] [-o OWNEND] program ...
       libc.py members -g [-a LIB] program ...      compare several programs (variant groups)
       libc.py members --catalog program ...        markdown catalogue: versions and members per program

For every program the text is decoded (linear sweep) and normalised: addresses, symbols and
large immediates become "A", stack offsets and small constants stay.  Every member of the
archive LIB (default: /lib/libc.a of the file tree WEGA) is searched in the text as a
contiguous instruction sequence.  What is found is "same as the shipped member".  What is left
behind the own code (from OWNEND, default: the start of the first member found) is split into
functions at the call targets; each function gets a fingerprint and the member that looks most
like it.  With -g the programs are compared: functions with the same fingerprint belong to the
same libc variant.

The tool needs the file tree of the original system: WEGA=dir (environment) or -w dir."""


def lv_load_members(lib):
    mem = {}
    for m in war.members(open(lib, "rb").read()):
        if m["name"].startswith("__.SYMDEF"):
            continue
        try:
            s = SOut(m["body"])
        except ValueError:
            continue
        seg = (s.magic >> 8) == 0xE6
        img = bytearray(s.image)
        for a in range(0, len(s.reloc) - 1, 2):      # relocated words get a recognisable value
            if s.reloc[a] or s.reloc[a + 1]:
                img[a:a + 2] = b"\xff\xff"
        ins = z8k.decode_image(bytes(img), s.segs[0]["code"], seg)
        mem[m["name"]] = [z8k.norm_text(t) for p, t in ins]
    return mem


def lv_find_members(prog, mem):
    """exact matches: member -> start index (in instructions)"""
    texts = [t for p, t in prog]
    idx = {}
    for i in range(len(texts) - 2):
        idx.setdefault((texts[i], texts[i + 1], texts[i + 2]), []).append(i)
    found = {}
    for name, seq in mem.items():
        if len(seq) < 3:
            continue
        for i in idx.get((seq[0], seq[1], seq[2]), []):
            if texts[i:i + len(seq)] == seq:
                found.setdefault(name, []).append(i)
                break
    return found


def lv_functions(prog, raw, lo, hi, cov):
    """split the uncovered instructions lo..hi at call targets; returns [(first, last)]"""
    addr = {p: i for i, (p, t) in enumerate(prog)}
    starts = set()
    for t in raw:
        m = re.match(r"calr?\s+%([0-9A-F]{4})", t)
        if m and int(m.group(1), 16) in addr:
            starts.add(addr[int(m.group(1), 16)])
    out, cur = [], None
    for k in range(lo, hi):
        if cov[k]:
            if cur:
                out.append(tuple(cur))
            cur = None
            continue
        if cur is None or k in starts:
            if cur:
                out.append(tuple(cur))
            cur = [k, k]
        cur[1] = k
    if cur:
        out.append(tuple(cur))
    return out


def lv_best_member(seq, mem, cand=None):
    """most similar member; cand limits the choice to the members that can stand here"""
    best = (0.0, "?")
    n = len(seq)
    for name, m in mem.items():
        if cand is not None and name not in cand:
            continue
        if not (0.5 * n <= len(m) <= 2 * n + 4):
            continue
        r = difflib.SequenceMatcher(None, seq, m, autojunk=False).ratio()
        if r > best[0]:
            best = (r, name)
    return best


def lv_analyse(path, mem, own=None):
    """returns dict: instructions, libc start, identical members (in order), other functions"""
    s, prog, raw = load_program(path)
    found = lv_find_members(prog, mem)
    total = len(prog)
    cov = [0] * total
    for name, starts in found.items():
        for st in starts:
            for k in range(st, st + len(mem[name])):
                cov[k] = name
    first = min((st[0] for st in found.values()), default=total)
    lo = first if own is None else next((i for i, (p, t) in enumerate(prog) if p >= own), total)
    names = list(mem)
    pos = {n: i for i, n in enumerate(names)}
    placed = sorted((st[0], pos[n]) for n, st in found.items())
    other = []
    for a, b in lv_functions(prog, raw, lo, total, cov):
        seq = [t for p, t in prog[a:b + 1]]
        fp = hashlib.md5("\n".join(seq).encode()).hexdigest()[:8]
        before = max([ai for pi, ai in placed if pi < a], default=-1)
        after = min([ai for pi, ai in placed if pi > b], default=len(names))
        cand = set(names[before + 1:after]) - set(found)
        r, name = lv_best_member(seq, mem, cand)
        if r < 0.3:
            r, name = lv_best_member(seq, mem)
        other.append(dict(first=prog[a][0], last=prog[b][0], n=len(seq), fp=fp, like=name[:-2], ratio=r))
    order = sorted(found.items(), key=lambda kv: kv[1][0])
    ids = sorted(set(m.group(1).decode("latin-1").split() and " ".join(m.group(1).decode("latin-1").split())
                     for m in re.finditer(rb"@\[\$\]\s*([\w.]+\s+[\d.]+\s+\d\d/\d\d/\d\d)", open(path, "rb").read())))
    return dict(ids=ids, n=total, start=prog[lo][0] if lo < total else 0,
                same=[n[:-2] for n, st in order], other=other)


lv_SMALL = 3     # functions of up to 3 instructions (stubs like __callex) are not counted as a difference


def lv_catalog(paths, mem, root):
    res = {}
    for p in paths:
        res[p] = lv_analyse(os.path.join(root, p), mem)
    sets = {}
    for p, r in res.items():
        key = tuple(sorted(o["fp"] for o in r["other"] if o["n"] > lv_SMALL))
        sets.setdefault(key, []).append(p)
    out = ["# libc members inside the programs", "",
           "Made by `host/recon/libc.py members --catalog` from the original file tree. \"identical\" = the member of",
           "the shipped `lib/libc.a` is in the program instruction by instruction (addresses and relocated values",
           "ignored). \"other\" = functions behind the own code that no shipped member explains; the nearest",
           "member is a hint only (ratio below 0.6: do not trust the name).", ""]
    ver = {}
    for key, ps in sets.items():
        ver[tuple(ps)] = "shipped" if not key else os.path.basename(ps[0])
    out.append("## Versions")
    out.append("")
    out.append("| Version | Programs | Functions that differ from the shipped libc |")
    out.append("|---|---|---|")
    for ps, v in ver.items():
        key = tuple(sorted(o["fp"] for o in res[ps[0]]["other"] if o["n"] > lv_SMALL))
        out.append("| %s | %s | %d |" % (v, ", ".join(os.path.basename(p) for p in ps), len(key)))
    out.append("")
    shared = {}
    for ps, v in ver.items():
        for o in res[ps[0]]["other"]:
            if o["n"] > lv_SMALL:
                shared.setdefault(o["fp"], (o, []))[1].append(v)
    out.append("## Functions that occur in more than one version")
    out.append("")
    out.append("| fingerprint | instructions | nearest shipped member | versions |")
    out.append("|---|---|---|---|")
    for fp, (o, vs) in shared.items():
        if len(vs) > 1:
            name = o["like"] if o["ratio"] >= 0.6 else "? (%s %.2f)" % (o["like"], o["ratio"])
            out.append("| %s | %d | %s | %s |" % (fp, o["n"], name, ", ".join(vs)))
    out.append("")
    for ps, v in ver.items():
        for p in ps[:1]:
            r = res[p]
            out.append("## %s (version %s)" % (p, v))
            out.append("")
            out.append("%d instructions, libc part from %04x, %d identical members." % (r["n"], r["start"], len(r["same"])))
            out.append("")
            out.append("SCCS ids in the file: %s" % ("; ".join(r["ids"]) or "none"))
            out.append("")
            out.append("Identical members:")
            out.append("")
            out.append(" ".join(r["same"]))
            out.append("")
            if any(o["n"] > lv_SMALL for o in r["other"]):
                out.append("| address | instructions | fingerprint | nearest shipped member |")
                out.append("|---|---|---|---|")
                for o in r["other"]:
                    if o["n"] > lv_SMALL:
                        name = o["like"] if o["ratio"] >= 0.6 else "? (%s %.2f)" % (o["like"], o["ratio"])
                        out.append("| %04x..%04x | %d | %s | %s |" % (o["first"], o["last"], o["n"], o["fp"], name))
                out.append("")
            if len(ps) > 1:
                out.append("Same libc part: %s." % ", ".join(os.path.basename(q) for q in ps[1:]))
                out.append("")
    return "\n".join(out)


def lv_main():
    args = sys.argv[1:]
    lib = None
    own = None
    group = False
    cat = False
    root = os.environ.get("WEGA")
    progs = []
    while args:
        a = args.pop(0)
        if a == "-a":
            lib = args.pop(0)
        elif a == "-o":
            own = int(args.pop(0), 0)
        elif a == "-g":
            group = True
        elif a == "--catalog":
            cat = True
        elif a == "-w":
            root = args.pop(0)
        else:
            progs.append(a)
    if not progs:
        print(lv_DOC)
        return 1
    if not root:
        print("set WEGA or use -w", file=sys.stderr)
        return 1
    mem = lv_load_members(lib or os.path.join(root, "lib/libc.a"))
    if cat:
        print(lv_catalog(progs, mem, root))
        return 0
    table = {}
    for pth in progs:
        full = pth if os.path.isabs(pth) or os.path.exists(pth) else os.path.join(root, pth)
        r = lv_analyse(full, mem, own)
        print("%s: %d instructions, libc part from %04x, %d members identical to the shipped ones" % (
            os.path.basename(pth), r["n"], r["start"], len(r["same"])))
        if not group:
            print("  identical: " + " ".join(r["same"]))
        for o in r["other"]:
            table.setdefault(o["fp"], []).append((os.path.basename(pth), o))
            if not group:
                print("  other %04x..%04x %4d instructions  fp %s  like %s (%.2f)" % (
                    o["first"], o["last"], o["n"], o["fp"], o["like"], o["ratio"]))
    if group:
        print("\nfingerprint  instrs  like (ratio)       programs")
        for fp, v in sorted(table.items(), key=lambda kv: (kv[1][0][1]["like"], -len(kv[1]))):
            o = v[0][1]
            print("%s %6d  %-12s %.2f   %s" % (fp, o["n"], o["like"], o["ratio"], " ".join(x[0] for x in v)))
    return 0


# ==============================================================================================================
# libc.py place (until 2026-12-05 libcplace.py; names with the prefix pl_)

pl_DOC = """libc.py place [-u vN=PROG,PROG ...] PROG [START]: which libc-vN can take a nonsegmented program (manual libc assignment,
when the walk of host/recon/libc.py walk leaves gaps).

PROG and the users are paths below the WEGA root (bin/more) or names looked up in bin, usr/bin, etc, usr/lib, lib.
START (hex) is the start of the libc part; default: behind the last run of 16 instructions that no member fits (the own
code), the first member of at least 32 bytes with the members right in front of it (as HOWTO_reconstruct.md).

1. The members the program needs: its libc part walked with every module version of src/lib/oldlibc (NAME/0_n.o) and the
   objects of src/lib/libc/build/nonseg (version "libc"); a member is the module whose masked instructions fit, with all
   versions that fit (relocated addresses differ, so the bytes are not compared). make -C src/lib/oldlibc first.
2. Member collisions per library: a module the library has in another version. The libraries are the LIBvN lists of
   src/lib/oldlibc/Makefile (in their order) and libc-v12, v14, v15 and the shipped libc.a (the archive order of
   src/lib/libc/build/nonseg/libc.a with the replaced members).
3. Order, for the libraries without member collisions: the users of the library (the programs whose Makefile in src/cmd
   links it: $(LIBC_VN) or libc-vN.a; -u replaces the list) are walked the same way; every user fixes a before b for each
   two members it holds in that order. A pair the program needs the other way round while the users force it
   (transitively) is a collision. A pair the Makefile list has the other way round but no user forces is free (the list
   can be changed).
4. The SCCS stamps (host/OLDCC_DATES.md: crt0, the newest source stamps) of the users and of the program.
Output: markdown tables."""

pl_HERE = _RECON
pl_TOP = os.path.normpath(os.path.join(pl_HERE, '..', '..'))

pl_WEGA = os.environ.get('WEGA', os.path.normpath(os.path.join(pl_TOP, '..', 'tmp', 'wega31_root')))
pl_OLDLIBC = os.path.join(pl_TOP, 'src', 'lib', 'oldlibc')
pl_LIBCOBJ = os.path.join(pl_TOP, 'src', 'lib', 'libc', 'build', 'nonseg')
pl_SKIP = ('fakcu',)
pl_GAPRUN = 16


def pl_norm(t):
    return re.sub(r'%[0-9A-Fa-f]{1,8}\b', 'A', t)


def pl_load(path):
    o = SOut(open(path, 'rb').read())
    c = o.segs[0]['code']
    return bytes(o.image)[:c], c


def pl_objects():
    out = []
    for p in sorted(glob.glob(pl_OLDLIBC + '/*/0_*.o')):
        out.append((p.split('/')[-2], os.path.basename(p)[:-2], p))
    for p in sorted(glob.glob(pl_LIBCOBJ + '/*.o')):
        if 'crt0' not in os.path.basename(p):
            out.append((os.path.basename(p)[:-2], 'libc', p))
    M = []
    for mod, ver, p in out:
        try:
            code, c = pl_load(p)
        except Exception:
            continue
        if c:
            M.append((mod, ver, code, [pl_norm(t) for _, t in zcode.insns(code, 0, c, False)]))
    return M


def pl_walk(path, M, start=None):
    """[(addr, module, {versions}, size)] from start (None: the libc start as in HOWTO_reconstruct.md)."""
    gc, cg = pl_load(path)
    A = list(zcode.insns(gc, 0, cg, False))
    addr = [a for a, _ in A]
    NA = [pl_norm(t) for _, t in A]
    i = 0 if start is None else next(k for k, a in enumerate(addr) if a >= start)
    rows = []
    while i < len(A):
        # the best fit: the size, then the equal bytes (the number of a syscall is masked with the addresses)
        hits = [((len(code), sum(x == y for x, y in zip(gc[addr[i]:addr[i] + len(code)], code))), mod, ver, len(N))
                for mod, ver, code, N in M if N and NA[i:i + len(N)] == N]
        if not hits:
            rows.append(None)
            i += 1
            continue
        key = max(h[0] for h in hits)
        top = [h for h in hits if h[0] == key]
        size = key[0]
        mod = top[0][1]
        rows.append((addr[i], mod, {h[2] for h in hits if h[1] == mod and h[0][0] == size}, size))
        i += top[0][3]
    if start is None:	# behind the last run of GAPRUN instructions no member fits (the own code): the first member of
        k0, run = 0, 0	# 32 bytes or more there, with the members right in front of it
        for k, r in enumerate(rows):
            run = run + 1 if r is None else 0
            if run >= pl_GAPRUN:
                k0 = k + 1
        k = next((k for k in range(k0, len(rows)) if rows[k] and rows[k][3] >= 32), len(rows))
        while k > k0 and rows[k - 1]:
            k -= 1
        rows = rows[k:]
    return [r for r in rows if r and r[1] not in pl_SKIP]


def pl_order(rows):
    out = []
    for r in rows:
        if r[1] not in out:
            out.append(r[1])
    return out


def pl_libraries():
    mk = open(os.path.join(pl_OLDLIBC, 'Makefile')).read().replace('\\\n', ' ')
    libs = {}
    for m in re.finditer(r'^LIBv(\d+)\s*=(.*)$', mk, re.M):
        L = []
        for t in m.group(2).split():
            if t.startswith(('../libc/build/nonseg/', '+/')):
                L.append((os.path.basename(t)[:-2], 'libc'))
            elif re.match(r'\w+/0_\d+\.o$', t):
                mod, v = t.split('/')
                L.append((mod, v[:-2]))
        libs['v' + m.group(1)] = L
    arch = os.path.join(pl_LIBCOBJ, 'libc.a')
    if os.path.exists(arch):
        names = [m['name'].strip()[:-2] for m in war.members(open(arch, 'rb').read()) if m['name'].strip().endswith('.o')]
        for n, rep in (('v12', 'printf doprnt'), ('v14', 'data filbuf doscan printf doprnt malloc'), ('v15', 'doprnt'), ('libc.a', '')):
            rep = rep.split()
            libs[n] = [(x, n if x in rep else 'libc') for x in names]	# a replaced member: a version of its own
    return libs


def pl_users(lib):
    """Programs of src/cmd whose rule or Makefile links libc-vN."""
    n = lib[1:]
    pat = re.compile(r'\$\(LIBC_V%s\)|libc-v%s\.a' % (n, n))
    out = set()
    for mf in glob.glob(os.path.join(pl_TOP, 'src', 'cmd', '**', 'Makefile'), recursive=True):
        d = os.path.dirname(mf)
        txt = ''.join(open(x, errors='replace').read() for x in [mf] + sorted(glob.glob(os.path.join(d, 'Make.[0-9v]*')))).replace('\\\n', ' ')
        if os.path.normpath(d) == os.path.join(pl_TOP, 'src', 'cmd'):
            for line in txt.split('\n'):
                m = re.match(r'^([\w.-]+)\s*:[^=]*$', line)
                if m and pat.search(line):
                    out.add(m.group(1))
        else:
            if re.search(r'^\s*LIBC\s*=\s*\S*libc-v%s\.a\s*$' % n, txt, re.M):
                out.add(os.path.basename(d))
            # a variable of its own (ex: LIBC_V11 = ../../lib/libc-v11.a, LIBC_V18 = ...): the targets of the rules
            # that name it are the users; simple variables of the Makefile (ex$(VERSION)recover) are expanded
            simple = dict(re.findall(r'^\s*(\w+)\s*=\s*(\S*)\s*$', txt, re.M))
            libvars = [v for v, val in simple.items() if re.search(r'(^|/)libc-v%s\.a$' % n, val)]
            use = re.compile(r'\$\((%s)\)|(^|[\s/])libc-v%s\.a' % ('|'.join(libvars) or '_none_', n))
            target = None
            for line in txt.split('\n'):
                m = re.match(r'^([\w.$()-]+)\s*:[^=]*$', line)
                if m:
                    target = re.sub(r'\$\((\w+)\)', lambda x: simple.get(x.group(1), x.group(0)), m.group(1))
                    hit = use.search(line.split(':', 1)[1])
                elif target and line.startswith('\t'):      # the commands of the rule (remote: local links $(LIBC_V14))
                    hit = use.search(line)
                else:
                    target, hit = None, None
                if hit and target and '$' not in target:
                    out.add(target)
    return sorted(out)


def pl_find(name):
    if '/' in name:
        return os.path.join(pl_WEGA, name)
    for d in ('bin', 'usr/bin', 'etc', 'usr/lib', 'lib'):
        p = os.path.join(pl_WEGA, d, name)
        if os.path.isfile(p):
            return p
    return None


def pl_stamps(name):
    rel = os.path.relpath(pl_find(name) or name, pl_WEGA)
    for line in open(os.path.join(pl_TOP, 'host', 'OLDCC_DATES.md')):
        c = [x.strip() for x in line.split('|')]
        if len(c) > 4 and c[1] == rel:
            return c[3] or '-', c[4] or '-'
    return '?', '?'


def pl_magic(path):
    return open(path, 'rb').read(2).hex()


def pl_main():
    a = sys.argv[1:]
    override = {}
    while a and a[0] == '-u':
        k, v = a[1].split('=')
        override[k] = v.split(',')
        a = a[2:]
    prog = a[0]
    start = int(a[1], 16) if len(a) > 1 else None
    path = pl_find(prog)
    M = pl_objects()
    need = pl_walk(path, M, start)
    names = pl_order(need)
    vers = {}
    for r in need:
        vers.setdefault(r[1], set()).update(r[2])
    print('## %s: the members it needs (from %04x)\n' % (prog, need[0][0]))
    print(' '.join('%s %s' % (m, '/'.join(sorted(vers[m]))) for m in names) + '\n')
    libs = pl_libraries()
    print('## Members\n\n| libc | collisions | missing |\n|---|---|---|')
    clean = []
    for n in sorted(libs, key=lambda x: (not x[1:].isdigit(), int(x[1:]) if x[1:].isdigit() else 0)):
        have = {}
        for mod, v in libs[n]:
            have.setdefault(mod, []).append(v)
        coll = ['%s %s (needs %s)' % (m, '/'.join(have[m]), '/'.join(sorted(vers[m])))
                for m in names if m in have and any(v not in vers[m] for v in have[m])]
        miss = [m for m in names if m not in have]
        print('| %s | %d%s | %d%s |' % (n, len(coll), ': ' + ', '.join(coll) if coll else '', len(miss), ': ' + ', '.join(miss) if miss else ''))
        if not coll:
            clean.append(n)
    print('\n## Order (libraries without member collisions)\n')
    print('| libc | users (walked) | forced by the users | free (only the list) |\n|---|---|---|---|')
    keep = []
    for n in clean:
        us = override.get(n) or pl_users(n)
        adj, walked = {}, []
        for u in us:
            p = pl_find(u)
            if not p or pl_magic(p) not in ('e707', 'e711'):
                continue
            s = pl_order(pl_walk(p, M))
            walked.append(u)
            for i, x in enumerate(s):
                adj.setdefault(x, set()).update(s[i + 1:])

        def before(x, y):
            seen, st = set(), [x]
            while st:
                z = st.pop()
                for w in adj.get(z, ()):
                    if w == y:
                        return True
                    if w not in seen:
                        seen.add(w)
                        st.append(w)
            return False
        pos = {}
        for k, (mod, v) in enumerate(libs[n]):
            pos.setdefault(mod, k)
        forced, free = [], []
        for i, x in enumerate(names):
            for y in names[i + 1:]:
                if before(y, x) and not before(x, y):
                    forced.append('%s<%s' % (x, y))
                elif x in pos and y in pos and pos[x] > pos[y]:
                    free.append('%s<%s' % (x, y))
        print('| %s | %s | %s | %s |' % (n, ' '.join(walked) or '-', ' '.join(forced) or 'none', ' '.join(free) or 'none'))
        if not forced:
            keep.append((n, walked))
    print('\n## SCCS stamps (OLDCC_DATES.md)\n\n| libc | program | crt0 | sources (newest) |\n|---|---|---|---|')
    c, s = pl_stamps(prog)
    print('| - | **%s** | %s | %s |' % (prog, c, s))
    for n, walked in keep:
        for u in walked:
            c, s = pl_stamps(u)
            print('| %s | %s | %s | %s |' % (n, u, c, s))


# ==============================================================================================================
# libc.py table (until 2026-12-05 libcmatrix.py; names with the prefix tb_)

tb_DOC = """libc.py table [-o FILE]: the libc members of every reconstructed program, as two markdown tables (libc, slibc).

The programs: the rows of src/COVERAGE.md with status exact or partial whose libc column names a libc (libc-vN.a, libc.a,
-lc) or an slibc (slibc-vN.a, slibc.a). Per program the newest SCCS date of its own sources and the date of its crt0
(host/OLDCC_DATES.md), then a column per libc member with the version the program links:
  0_n    the module version NAME/0_n.o of src/lib/oldlibc (src/lib/oldslibc for slibc)
  s      the member of the shipped library (nonsegmented: built from src/lib/libc, byte-identical with /lib/libc.a;
         segmented: src/lib/libc/build/seg, or extracted with ar from the shipped /lib/slibc.a: oldslibc/tmp)
  v12/.. another object of oldslibc (a directory of its own, not a NAME/0_n.o)
  a/b    the member is in the program but its linked library does not decide (the versions that fit the bytes)
  N:     in front of the version: the position of the member in the libc part of the program (its link order)
The member columns follow the archive order of the shipped /lib/libc.a (/lib/slibc.a). Behind each table: the member
order of every library the build makes (oldlibc and oldslibc Makefiles, the shipped archive).
The members: the libc part of the original binary walked with every module version (host/recon/libc.py place, walk), from
OWN_LIM of compare/NAME/progcfg.py when there is one. The linked library: the libc column of COVERAGE (src/lib/oldlibc
and oldslibc Makefiles: LIBvN; libc-v12, v14, v15: the shipped library with the members their rules copy in).
make -C src/lib/oldlibc and src/lib/oldslibc first. Output: host/LIBC_MEMBERS.md (or -o FILE)."""

tb_HERE = _RECON

tb_TOP = pl_TOP
tb_OLDSLIBC = os.path.join(tb_TOP, 'src', 'lib', 'oldslibc')
tb_SLIBCOBJ = os.path.join(tb_TOP, 'src', 'lib', 'libc', 'build', 'seg')
tb_COVERAGE = os.path.join(tb_TOP, 'src', 'COVERAGE.md')
# the complete root of WEGA of this host (macOS: with getty, GETTY, init, INIT)
tb_WROOT = subprocess.check_output(['sh', os.path.join(tb_TOP, 'host', 'tools', 'wegaroot.sh')], universal_newlines=True).strip()


def tb_norm(t):
    t = re.sub(r'<<\s*[0-9A-Fa-f]+\s*>>', 'S', t)
    return re.sub(r'%[0-9A-Fa-f]{1,8}\b', 'A', t)


def tb_objs(seg):
    """[(module, version, code, normalized instructions)] of every member object of the libc (seg: slibc)."""
    out = []
    if seg:
        for p in sorted(glob.glob(tb_OLDSLIBC + '/*/*.o')):
            d, b = p.split('/')[-2], os.path.basename(p)[:-2]
            if d == 'tmp':
                out.append((b, 's', p))
            elif re.match(r'0_\d+$', b):
                out.append((d, b, p))
            else:
                out.append((b, d, p))
        for p in sorted(glob.glob(tb_SLIBCOBJ + '/*.o')):
            if 'crt0' not in os.path.basename(p):
                out.append((os.path.basename(p)[:-2], 's', p))
    else:
        for mod, ver, p in [(p.split('/')[-2], os.path.basename(p)[:-2], p) for p in sorted(glob.glob(pl_OLDLIBC + '/*/0_*.o'))]:
            out.append((mod, ver, p))
        for p in sorted(glob.glob(pl_LIBCOBJ + '/*.o')):
            if 'crt0' not in os.path.basename(p):
                out.append((os.path.basename(p)[:-2], 's', p))
    M = []
    for mod, ver, p in out:
        try:
            code, c = pl_load(p)
        except Exception:
            continue
        if c:
            M.append((mod, ver, code, [tb_norm(t) for _, t in zcode.insns(code, 0, c, seg)]))
    return M


def tb_walk(path, M, seg, start):
    gc, cg = pl_load(path)
    A = list(zcode.insns(gc, 0, cg, seg))
    addr = [a for a, _ in A]
    NA = [tb_norm(t) for _, t in A]
    i = 0 if start is None else next((k for k, a in enumerate(addr) if a >= start), len(A))
    rows = []
    while i < len(A):
        hits = [((len(code), sum(x == y for x, y in zip(gc[addr[i]:addr[i] + len(code)], code))), mod, ver, len(N))
                for mod, ver, code, N in M if N and NA[i:i + len(N)] == N]
        if not hits:
            rows.append(None)
            i += 1
            continue
        key = max(h[0] for h in hits)
        top = [h for h in hits if h[0] == key]
        mods = {}	# every module of the best fit: equal code under two names (index and strchr)
        for h in hits:
            if h[0][0] == key[0] and h[1] in {t[1] for t in top}:
                mods.setdefault(h[1], set()).add(h[2])
        rows.append((addr[i], mods, None, key[0]))
        i += top[0][3]
    if start is None:
        k0, run = 0, 0
        for k, r in enumerate(rows):
            run = run + 1 if r is None else 0
            if run >= pl_GAPRUN:
                k0 = k + 1
        k = next((k for k in range(k0, len(rows)) if rows[k] and rows[k][3] >= 32), len(rows))
        while k > k0 and rows[k - 1]:
            k -= 1
        rows = rows[k:]
    return [r for r in rows if r and not set(r[1]) & set(pl_SKIP)]


def tb_libs_nonseg():
    libs = {k: dict(v) for k, v in pl_libraries().items()}
    mk = open(os.path.join(pl_OLDLIBC, 'Makefile')).read()
    for m in re.finditer(r'^\.\./libc-(v\d+)\.a:.*\n((?:\t.*\n)+)', mk, re.M):	# the shipped library with copied members
        for c in re.finditer(r'cp (\w+)/(0_\d+)\.o v\d+\.d/', m.group(2)):
            if m.group(1) in libs:
                libs[m.group(1)][c.group(1)] = c.group(2)
    for L in libs.values():
        for k, v in L.items():
            if v == 'libc' or v.startswith('v') or v == 'libc.a':
                L[k] = 's' if v in ('libc', 'libc.a') else v
    libs['libc'] = libs.pop('libc.a')
    return libs


def tb_libs_seg():
    mk = open(os.path.join(tb_OLDSLIBC, 'Makefile')).read().replace('\\\n', ' ')
    libs = {}
    for m in re.finditer(r'^LIBv(\d+)\s*=(.*)$', mk, re.M):
        L = {}
        for t in m.group(2).split():
            if not t.endswith('.o'):
                continue
            d, b = t.split('/')[-2:] if '/' in t else ('', t)
            b = b[:-2]
            if d == 'tmp' or d.startswith('..'):
                L[b] = 's'
            elif re.match(r'0_\d+$', b):
                L[d] = b
            else:
                L[b] = d
        libs['v' + m.group(1)] = L
    libs['libc'] = {}		# the shipped slibc.a: every member shipped
    return libs


def tb_shipped_order(seg):
    """the member names of the shipped /lib/libc.a or /lib/slibc.a in archive order"""
    arch = os.path.join(tb_WROOT, 'lib', 'slibc.a' if seg else 'libc.a')
    return [m['name'].strip()[:-2] for m in war.members(open(arch, 'rb').read()) if m['name'].strip().endswith('.o')]


def tb_lib_orders(seg):
    """{library: [(member, version)]} in the order of the archive the build makes (the Makefile lists; the shipped one)"""
    out = {}
    if seg:
        mk = open(os.path.join(tb_OLDSLIBC, 'Makefile')).read().replace('\\\n', ' ')
        for m in re.finditer(r'^LIBv(\d+)\s*=(.*)$', mk, re.M):
            L = []
            for t in m.group(2).split():
                if not t.endswith('.o'):
                    continue
                d, b = t.split('/')[-2:] if '/' in t else ('', t)
                b = b[:-2]
                L.append((b, 's') if d == 'tmp' or d.startswith('..') else (d, b) if re.match(r'0_\d+$', b) else (b, d))
            out['slibc-v' + m.group(1)] = L
        out['slibc (shipped)'] = [(n, 's') for n in tb_shipped_order(True)]
    else:
        for k, L in pl_libraries().items():
            name = 'libc (shipped)' if k == 'libc.a' else 'libc-' + k
            out[name] = [(n, 's' if v in ('libc', 'libc.a') else v) for n, v in L]
        mk = open(os.path.join(pl_OLDLIBC, 'Makefile')).read()
        for m in re.finditer(r'^\.\./libc-(v\d+)\.a:.*\n((?:\t.*\n)+)', mk, re.M):
            rep = dict(re.findall(r'cp (\w+)/(0_\d+)\.o v\d+\.d/', m.group(2)))
            name = 'libc-' + m.group(1)
            if rep and name in out:
                out[name] = [(n, rep.get(n, v)) for n, v in out[name]]
    key = lambda k: (0, int(re.search(r'v(\d+)', k).group(1))) if re.search(r'v\d+', k) else (1, 0)
    return [(k, out[k]) for k in sorted(out, key=key)]


def tb_order_table(seg):
    out = ['| Library | members in archive order (position:member version) |', '|---|---|']
    for name, L in tb_lib_orders(seg):
        out.append('| %s | %s |' % (name, ', '.join('%d:%s %s' % (k + 1, n, v) for k, (n, v) in enumerate(L))))
    return out


def tb_linked(col, seg):
    """the libraries of the COVERAGE libc column, in link order: 'vN' or 'libc' (the shipped one)"""
    out = []
    for t in re.split(r'[,\s]+', col):
        m = re.match(r'(s?)libc-(v\d+)\.a$', t)
        if m and bool(m.group(1)) == seg:
            out.append(m.group(2))
        elif t in (('slibc.a',) if seg else ('libc.a', '-lc', 'libc')):
            out.append('libc')
    return out


def tb_progcfg(rel):
    for p in glob.glob(os.path.join(tb_TOP, 'compare', '*', 'progcfg.py')):
        t = open(p).read()
        if re.search(r"^ORIG\s*=\s*'%s'" % re.escape(rel), t, re.M):
            m = re.search(r'^OWN_LIM\s*=\s*(0x[0-9a-fA-F]+|\d+)', t, re.M)
            if m:
                return int(m.group(1), 0)
    return None


def tb_dates(rel):
    for line in open(os.path.join(tb_TOP, 'host', 'OLDCC_DATES.md')):
        c = [x.strip() for x in line.split('|')]
        if len(c) > 4 and c[1] == rel:
            crt0 = re.search(r'\d\d/\d\d/\d\d', c[3])
            src = re.findall(r'\d\d/\d\d/\d\d', c[4])
            key = lambda d: (int(d[6:]), int(d[:2]), int(d[3:5]))
            return (max(src, key=key) if src else '-'), (crt0.group(0) if crt0 else '-')
    return '?', '?'


def tb_programs():
    out, seen = [], {}
    for line in open(tb_COVERAGE):
        c = [x.strip() for x in line.split('|')]
        if len(c) < 7 or not c[1].startswith('`') or c[4] not in ('exact', 'partial'):
            continue
        m = re.match(r'binary (E\w+)', c[2])
        if not m:
            continue
        seg = m.group(1)[1] == '6'
        rel = c[1].strip('`')
        ino = os.stat(os.path.join(tb_WROOT, rel)).st_ino
        if not tb_linked(c[6], seg):
            continue
        if ino in seen:		# a hard link of a program already listed (INIT, GETTY): one row, the lower-case name
            k = seen[ino]
            if os.path.basename(out[k][0]).isupper() and not os.path.basename(rel).isupper():
                out[k] = (rel, seg, c[4], c[5], c[6])
            continue
        seen[ino] = len(out)
        out.append((rel, seg, c[4], c[5], c[6]))
    return out


def tb_table(rows, seg, libs, M):
    res, members = [], []
    orders = dict(tb_lib_orders(seg))
    for rel, _, status, cc, col in rows:
        path = os.path.join(tb_WROOT, rel)
        L = [libs.get(x, {}) for x in tb_linked(col, seg)]
        shipped = 'libc' in tb_linked(col, seg)
        got = {}
        names = tb_linked(col, seg)
        first = names[0] if names else 'libc'
        lname = ('slibc' if seg else 'libc') + ('-' + first if first != 'libc' else ' (shipped)')
        rank = {m: k for k, (m, _) in enumerate(orders.get(lname, []))}
        last = -1
        for _, mods, _, _ in tb_walk(path, M, seg, tb_progcfg(rel)):
            # equal code under two names (index, strchr): the one of the linked library that lies behind the member
            # before it in the archive order
            cand = [m for m in sorted(mods) if m in rank]
            behind = sorted((rank[m], m) for m in cand if rank[m] > last)
            if behind:
                mod = behind[0][1]
            elif cand:
                mod = cand[0]
            else:
                mod = next((m for l in L for m in sorted(mods) if m in l), None) or \
                    next((m for m in sorted(mods) if m in tb_shipped_order(seg)), sorted(mods)[0])
            if mod in rank:
                last = max(last, rank[mod])
            vers = mods[mod]
            if mod in got:
                continue
            v = next((l[mod] for l in L if mod in l), None)
            if v is None and shipped:
                v = 's'
            if v is None or (v not in vers and not (v == 's' and 's' in vers)):
                v = '/'.join(sorted(vers))
            got[mod] = '%d:%s' % (len(got) + 1, v)
            if mod not in members:
                members.append(mod)
        src, crt0 = tb_dates(rel)
        res.append((rel, src, crt0, status, cc, col, got))
    rank = {m: k for k, m in enumerate(tb_shipped_order(seg))}
    members.sort(key=lambda m: (rank.get(m, len(rank)), m))
    key = lambda d: (int(d[6:]), int(d[:2]), int(d[3:5])) if re.match(r'\d\d/\d\d/\d\d$', d) else (99, 0, 0)
    # no crt0 date but sources date: at the top; neither: at the end; then crt0 date, sources date, compiler, library
    miss = lambda r: 2 if key(r[2])[0] == 99 and key(r[1])[0] == 99 else (0 if key(r[2])[0] == 99 else 1)
    res.sort(key=lambda r: (miss(r), key(r[2]), key(r[1]), r[4], r[5], r[0]))
    head = ['Program', 'sources', 'crt0', 'status', 'cc', 'library'] + members
    out = ['| ' + ' | '.join(head) + ' |', '|' + '---|' * len(head)]
    for rel, src, crt0, status, cc, col, got in res:
        out.append('| ' + ' | '.join([rel, src, crt0, status, cc, col] + [got.get(m, '') for m in members]) + ' |')
    return out


def tb_main():
    a = sys.argv[1:]
    dest = os.path.join(tb_TOP, 'host', 'LIBC_MEMBERS.md')
    if a[:1] == ['-o']:
        dest = a[1]
    P = tb_programs()
    txt = ['# The libc members of the reconstructed programs (generated)', '',
           'Generated by `host/recon/libc.py table` from `src/COVERAGE.md`, `host/OLDCC_DATES.md`, the original binaries and',
           'the library Makefiles; do not edit by hand. Per program: the newest SCCS date of its own sources, the crt0 stamp, the',
           'status, the compiler and the libraries of the build, then per member the version linked: `0_n` the module version',
           'of src/lib/oldlibc (oldslibc), `s` the member of the shipped library (built from src/lib/libc, or extracted from',
           '/lib/slibc.a with ar), `v12` an object of its own in oldslibc, `a/b` the versions that fit where the linked library',
           'does not decide; the number in front is the position of the member in the program\'s libc part (its link order).',
           'The member columns stand in the order of the shipped archive (/lib/libc.a, /lib/slibc.a), members it lacks at the',
           'end. Programs sorted by: those without a crt0 date but with a sources date first, those with neither last, the rest by',
           'crt0 date; then in every group by sources date, compiler and library. Behind each table the member order of every',
           'library the build makes.', '',
           '## libc (nonsegmented)', '']
    txt += tb_table([p for p in P if not p[1]], False, tb_libs_nonseg(), tb_objs(False))
    txt += ['', '### The libraries of the build (libc)', '']
    txt += tb_order_table(False)
    txt += ['', '## slibc (segmented)', '']
    txt += tb_table([p for p in P if p[1]], True, tb_libs_seg(), tb_objs(True))
    txt += ['', '### The libraries of the build (slibc)', '']
    txt += tb_order_table(True)
    open(dest, 'w').write('\n'.join(txt) + '\n')
    print('%s: %d libc, %d slibc programs' % (dest, sum(not p[1] for p in P), sum(p[1] for p in P)))


# ==============================================================================================================
# libc.py groups (until 2026-12-05 libcgroups.py; names with the prefix gr_)

gr_DOC = """libc.py groups [-n TRIES] [-s] [-u PROG,PROG,...]: how few libc-vN variants the reconstructed programs need.

Input: host/LIBC_MEMBERS.md (host/recon/libc.py table): per program its crt0 and source dates, the library it links and
per member its position in the program's libc part and its version. The nonsegmented table (libc) is analysed, -s the
segmented one (slibc). One row per binary (libc.py table merges hard links).

Two programs are compatible when no member is needed in two versions and no two members lie in the opposite order (the
archive order decides the link order). A group of programs can share one library when its members agree in version
and the union of their orders has no cycle (the library is that order). __callex is left out of the order: its few
instructions are found at more than one place.

Output (markdown):
1. The lower bound: a set of programs that are pairwise incompatible (each needs a library of its own), found by random
   greedy cliques; the number of libraries the build has now.
2. Groupings: greedy over the programs by date (crt0, else the newest source date) and over TRIES random orders; each
   group with its date window, the libraries its programs link now and the programs.
3. The fit against the libraries of the build (the member orders behind the table of LIBC_MEMBERS.md): every program
   that fits more than one library, or not its own, with all that fit; per library its users, their date window and
   the programs that fit only there.
What the walk does not see is not checked: members without code (data, ctype_, errlst), members too small to be
found (__callex, _cleanup of exit), and so the place of a stub among them. A fit is a candidate: the program linked
with that library and compared (cmp) decides (2026-11-30: tee fits libc-v4, link, unlink, sync and test did not:
_cleanup missing in v1, a stub of v4 in another place).
-u PROG,...: whether these programs can share one library, and its member order (a topological merge of their orders,
ties in the order of the first program that has the member)."""

gr_HERE = _RECON
gr_TOP = os.path.normpath(os.path.join(gr_HERE, '..', '..'))
gr_SRC = os.path.join(gr_TOP, 'host', 'LIBC_MEMBERS.md')


def gr_dkey(d):
    m = re.match(r'(\d\d)/(\d\d)/(\d\d)$', d)
    return (int(m[3]), int(m[1]), int(m[2])) if m else None


def gr_fmt(d):
    return '%02d/%02d/%02d' % (d[1], d[2], d[0]) if d else '-'


def gr_load(seg):
    text = open(gr_SRC).read()
    sec = text.split('## slibc (segmented)')
    part = sec[1] if seg else sec[0]
    gr_main, libs = part.split('### The libraries of the build')
    L = [l for l in gr_main.split('\n') if l.startswith('| ')]
    head = [c.strip() for c in L[0].split('|')[1:-1]]
    P = []
    for l in L[1:]:
        c = [x.strip() for x in l.split('|')[1:-1]]
        if not c or c[0] == '---':
            continue
        mem = {}
        for name, cell in zip(head[6:], c[6:]):
            if cell:
                pos, v = cell.split(':', 1)
                mem[name] = (int(pos), v)
        order = [k for k in sorted(mem, key=lambda k: mem[k][0]) if k != '__callex']
        P.append(dict(rel=c[0], src=c[1], crt0=c[2], lib=c[5], date=gr_dkey(c[2]) or gr_dkey(c[1]),
                      ver={k: v for k, (_, v) in mem.items()}, order=order,
                      pairs={(a, b) for i, a in enumerate(order) for b in order[i + 1:]}))
    LIBS = {}
    for l in libs.split('\n'):
        c = [x.strip() for x in l.split('|')[1:-1]]
        if len(c) == 2 and c[0] not in ('Library', '---'):
            LIBS[c[0]] = [tuple(t.split(':', 1)[1].split(' ')) for t in c[1].split(', ')]
    return P, LIBS


def gr_compat(a, b):
    if any(k in b['ver'] and b['ver'][k] != v for k, v in a['ver'].items()):
        return False
    return not any((y, x) in b['pairs'] for x, y in a['pairs'])


def gr_merge(G):
    """the member order a library for the group G needs (None: versions or orders contradict)"""
    ver = {}
    for p in G:
        for k, v in p['ver'].items():
            if ver.setdefault(k, v) != v:
                return None
    adj, nodes, first = defaultdict(set), [], {}
    for p in G:
        for i, m in enumerate(p['order']):
            if m not in first:
                first[m] = len(nodes)
                nodes.append(m)
            if i:
                adj[p['order'][i - 1]].add(m)
    for m in ver:
        if m not in first:
            first[m] = len(nodes)
            nodes.append(m)
    indeg = defaultdict(int)
    for a in adj:
        for b in adj[a]:
            indeg[b] += 1
    ready = sorted([m for m in nodes if not indeg[m]], key=first.get)
    out = []
    while ready:
        m = ready.pop(0)
        out.append(m)
        for b in adj[m]:
            indeg[b] -= 1
            if not indeg[b]:
                ready.append(b)
        ready.sort(key=first.get)
    return [(m, ver[m]) for m in out] if len(out) == len(nodes) else None


def gr_greedy(P, C, order):
    groups = []
    for k in order:
        for g in groups:
            if all(C[k][j] for j in g) and gr_merge([P[j] for j in g + [k]]):
                g.append(k)
                break
        else:
            groups.append([k])
    return groups


def gr_fits(p, lib):
    pos = {m: k for k, (m, v) in enumerate(lib)}
    ver = dict(lib)
    if any(m not in ver or ver[m] != v for m, v in p['ver'].items()):
        return False
    o = [pos[m] for m in p['order']]
    return o == sorted(o)


def gr_current(p, seg):
    if p['lib'] in ('libc.a', '-lc', 'slibc.a'):
        return ('slibc' if seg else 'libc') + ' (shipped)'
    return re.sub(r'\.a$', '', p['lib'].split(', ')[-1])


def gr_show(P, groups, title):
    print('\n### %s: %d groups\n' % (title, len(groups)))
    print('| programs | dates | linked now | programs |\n|---|---|---|---|')
    for g in sorted(groups, key=lambda g: min(P[k]['date'] or (99,) for k in g)):
        ds = [P[k]['date'] for k in g if P[k]['date']]
        now = defaultdict(int)
        for k in g:
            now[P[k]['lib']] += 1
        print('| %d | %s .. %s | %s | %s |' % (len(g), gr_fmt(min(ds)) if ds else '-', gr_fmt(max(ds)) if ds else '-',
              ', '.join('%s x%d' % x for x in sorted(now.items())), ' '.join(os.path.basename(P[k]['rel']) for k in g)))


def gr_main():
    a = sys.argv[1:]
    tries, seg, union = 3000, False, None
    while a:
        if a[0] == '-n':
            tries = int(a[1])
            a = a[2:]
        elif a[0] == '-s':
            seg = True
            a = a[1:]
        elif a[0] == '-u':
            union = a[1].split(',')
            a = a[2:]
        else:
            sys.exit(gr_DOC)
    P, LIBS = gr_load(seg)
    if union:
        G = [next(p for p in P if p['rel'] == u or os.path.basename(p['rel']) == u) for u in union]
        m = gr_merge(G)
        print('cannot share a library' if m is None else '%d members: %s' % (len(m), ', '.join('%s %s' % x for x in m)))
        return
    n = len(P)
    C = [[gr_compat(P[i], P[j]) for j in range(n)] for i in range(n)]
    random.seed(1)
    lb = []
    for _ in range(tries):
        o = list(range(n))
        random.shuffle(o)
        cl = []
        for k in o:
            if all(not C[k][j] for j in cl):
                cl.append(k)
        if len(cl) > len(lb):
            lb = cl
    now = sorted({gr_current(p, seg) for p in P})
    print('# libc variants (%s), from %s\n' % ('slibc' if seg else 'libc', os.path.relpath(gr_SRC, gr_TOP)))
    print('%d programs; the build links %d libraries now (%s).\n' % (n, len(now), ', '.join(now)))
    print('Lower bound: %d programs pairwise incompatible, each needs a library of its own: %s.' % (
        len(lb), ' '.join(sorted(os.path.basename(P[k]['rel']) for k in lb))))
    byd = gr_greedy(P, C, sorted(range(n), key=lambda k: P[k]['date'] or (99,)))
    best = byd
    for _ in range(tries):
        o = list(range(n))
        random.shuffle(o)
        g = gr_greedy(P, C, o)
        if len(g) < len(best):
            best = g
    gr_show(P, byd, 'Greedy by date')
    if len(best) < len(byd):
        gr_show(P, best, 'Best of %d random orders' % tries)
    print('\n### The libraries of the build\n')
    print('| program | date | linked now | fits |\n|---|---|---|---|')
    users = defaultdict(list)
    for p in sorted(P, key=lambda p: p['date'] or (99,)):
        p['fits'] = [k for k in LIBS if gr_fits(p, LIBS[k])]
        users[gr_current(p, seg)].append(p)
        if len(p['fits']) > 1 or gr_current(p, seg) not in p['fits']:
            print('| %s | %s | %s | %s |' % (p['rel'], gr_fmt(p['date']), gr_current(p, seg), ', '.join(p['fits']) or 'none'))
    print('\n| library | users | dates | only there |\n|---|---|---|---|')
    for k in sorted(users, key=lambda k: min(q['date'] or (99,) for q in users[k])):
        ds = [q['date'] for q in users[k] if q['date']]
        only = [os.path.basename(q['rel']) for q in users[k] if q['fits'] == [k]]
        print('| %s | %d | %s .. %s | %s |' % (k, len(users[k]), gr_fmt(min(ds)) if ds else '-',
                                             gr_fmt(max(ds)) if ds else '-', ' '.join(only)))


# ==============================================================================================================
# libc.py cut (until 2026-12-05 unlink.py; names with the prefix ct_)

ct_DOC = """Cut the libc part of a linked WEGA program into assembler modules, one per libc module.

Usage: libc.py cut SPEC PROGRAM OUTDIR OWNOBJ.o ...

  SPEC      description of the libc part (see below)
  PROGRAM   the original program (nonsegmented, I&D combined)
  OUTDIR    the old libc directory (src/lib/oldlibc): a module NAME becomes OUTDIR/NAME/0_<n>.s,
            n counts the different versions of the module (the same text gets the same n)
  OWNOBJ.o  the own objects (crt0 and the program), in link order; their relocations give the names
            and addresses of the symbols that the own code uses

Also keeps OUTDIR/VERSIONS, the table of which program contains which version of a module.
Prints the link order: "old NAME 0_n" for a module that was cut out, "shipped NAME" for a module
that is the member NAME.o of the shipped libc.a.

SPEC, one line per libc module in link order, fields separated by blanks, # starts a comment:

    NAME KIND START END DATA [SYMBOL=ADDRESS ...]

  KIND      old      the module is cut out and written as assembler
            shipped  the module is the member NAME.o of the shipped libc.a (WEGA=dir of the original
                     tree); it is only used to find symbol names
  START,END text range (hex), - for a module without text (data only)
  DATA      size of the data of the module in bytes
  dstart=HEX  address of the data of the module (optional). Without it the data follows the data of the
            modules before it: combined programs (E707) end at the data of the program, separate ones
            (E711, E611) start at address 0 (the data space of the program)
  SYMBOL=ADDRESS   a global symbol of the module (address in the program, hex); comm:NAME=ADDRESS:SIZE
                   is a common (bss) that the module defines

Other lines: "noown" (do not take symbol addresses from the relocations of the own objects, for programs
whose own code differs from the original), "sym NAME=ADDRESS ..." (global names of the own part), "tsym
NAME=ADDRESS ..." and the field "text:NAME=ADDRESS" (text names, kept apart from the data names: with separate I and
D a text and a data address can be equal), "notables" (no search for jump tables in the data: the data stay bytes;
for a module whose text and data keep their addresses, where small table values look like text addresses), and for
separate I and D space "immmin HEX" / "idxmin HEX": an immediate (#) or an index base (n(rX)) below HEX
or at or above 0xFF00 is a constant, never a data address (a module whose data starts at 0, like the
parser of cparse, has data addresses that look like small constants).

A module is cut out as it is: the assembler cannot relocate relative branches (jr, djnz, calr) or
jump tables to another object, so everything they connect has to be in one module. Calls and
data/bss references to other modules become symbols. Local labels count from the start of the
module, so the same module in another program gives the same text. The result is linked in the
order of the spec behind the own objects and gives the original program byte for byte."""

ct_HEX = re.compile(r"%([0-9A-F]{4,8})")
ct_FLAGS = {}


def ct_own_symbols(prog, objs):
    """name -> address of the symbols that the relocations of the own objects name"""
    syms = {}
    toff = 0
    for path in objs:
        o = SOut(open(path, "rb").read())
        g = o.segs[0]
        for a in range(0, len(o.reloc) - 1, 2):
            rw = (o.reloc[a] << 8) | o.reloc[a + 1]
            if not rw or not rw & 8 or a >= g["code"]:
                continue
            y = o.symidx.get(rw >> 4)
            if not y:
                continue
            add = (o.image[a] << 8) | o.image[a + 1]
            val = (prog.image[toff + a] << 8) | prog.image[toff + a + 1]
            syms.setdefault(y["name"], []).append((val - add) & 0xFFFF)
        toff += g["code"]
    return {n: max(set(v), key=v.count) for n, v in syms.items()}


def ct_own_commons(objs):
    out = {}
    for path in objs:
        o = SOut(open(path, "rb").read())
        for y in o.symbols:
            if (y["type"] & 0x1F) == 0 and y["value"]:
                out[y["name"]] = y["value"]
    return out


def ct_read_spec(path):
    mods = []
    for line in open(path):
        line = line.split("#")[0].split()
        if not line:
            continue
        if line[0] == "noown":
            ct_FLAGS["noown"] = True
            continue
        if line[0] == "notables":
            ct_FLAGS["notables"] = True
            continue
        if line[0] in ("immmin", "idxmin"):
            ct_FLAGS[line[0]] = int(line[1], 16)
            continue
        if line[0] == "tsym":
            for f in line[1:]:
                n, ad = f.split("=")
                ct_FLAGS.setdefault("tsym", {})[n] = int(ad, 16)
            continue
        if line[0] == "sym":
            for f in line[1:]:
                n, ad = f.split("=")
                ct_FLAGS.setdefault("sym", {})[n] = int(ad, 16)
            continue
        name, kind, a, b, data = line[:5]
        m = dict(name=name, kind=kind, start=None if a == "-" else int(a, 16),
                 end=None if b == "-" else int(b, 16), data=int(data), syms={}, comms={}, tsyms={})
        dstart = None
        for f in line[5:]:
            if f.startswith("dstart="):
                dstart = int(f[7:], 16)
                continue
            if f.startswith("text:"):
                n, ad = f[5:].split("=")
                m["tsyms"][n] = int(ad, 16)
                continue
            if f.startswith("comm:"):
                n, rest = f[5:].split("=")
                ad, sz = rest.split(":")
                m["comms"][n] = (int(ad, 16), int(sz))
            else:
                n, ad = f.split("=")
                m["syms"][n] = int(ad, 16)
        if dstart is not None:
            m["dstart"] = dstart
        mods.append(m)
    return mods


def ct_main():
    args = sys.argv[1:]
    if len(args) < 4:
        print(ct_DOC)
        return 1
    spec, path, outdir, objs = args[0], args[1], args[2], args[3:]
    mods = ct_read_spec(spec)
    prog = SOut(open(path, "rb").read())
    g = prog.segs[0]
    tsize, dsize, bsize = g["code"], g["data"], g["bss"]
    # separate I and D space (E611, E711, E511): data addresses start at 0, bss follows the data;
    # combined (E607, E707, E507): data follows the code, bss follows the data (the addresses are in one space)
    separate = prog.magic in (0xE611, 0xE711, 0xE511)
    dbase = 0 if separate else tsize
    bbase = dsize if separate else tsize + dsize
    bend = bbase + bsize
    img = prog.image
    own = {} if ct_FLAGS.get("noown") else ct_own_symbols(prog, objs)
    own.update(ct_FLAGS.get("sym", {}))
    ocomm = ct_own_commons(objs)
    ownend = min(m["start"] for m in mods if m["start"] is not None)
    lib = {}
    root = os.environ.get("WEGA")
    if root and any(m["kind"] == "shipped" for m in mods):
        for mm in war.members(open(os.path.join(root, "lib/libc.a"), "rb").read()):
            if mm["name"].endswith(".o"):
                lib[mm["name"][:-2]] = SOut(mm["body"])
    # data of the modules: an explicit dstart in the spec, otherwise the modules follow each other
    # (combined: ending at bbase; separate: starting at dbase, in link order)
    data_total = sum(m["data"] for m in mods if "dstart" not in m)
    dcur = dbase if separate else bbase - data_total
    for m in mods:
        if "dstart" not in m:
            m["dstart"] = dcur
            dcur += m["data"]
    names = dict((a, n) for n, a in own.items())
    # text names given apart (tsym lines, text: fields): needed with separate I and D, where a text and a data
    # address can be equal
    tnames = dict((a, n) for n, a in ct_FLAGS.get("tsym", {}).items())
    for m in mods:
        for n, a in m["tsyms"].items():
            tnames[a] = n
    split = bool(tnames)
    for m in mods:
        for n, a in m["syms"].items():
            names[a] = n
        for n, (a, sz) in m["comms"].items():
            names[a] = n
        if m["kind"] == "shipped" and m["name"] in lib:
            for y in lib[m["name"]].symbols:
                t = y["type"] & 0x1F
                if t == 2 and m["start"] is not None:
                    names.setdefault(m["start"] + y["value"], y["name"])
                elif t == 3 and m["data"]:
                    # only a member with data: a member without data has no place for its data symbols
                    # (their dstart is not a real address, small constants would take the names)
                    names.setdefault(m["dstart"] + y["value"], y["name"])
    ins = [(pc, t) for pc, t in z8k.decode_image(img, tsize) if pc >= ownend]
    starts = {pc for pc, t in ins}

    def dimg(a):
        """index in the image of a data address (separate I and D: the data follows the code in the image)"""
        return a - dbase + tsize

    def module_of(addr):
        for m in mods:
            if m["start"] is not None and m["start"] <= addr < m["end"]:
                return m
        return None

    def dmodule_of(addr):
        for m in mods:
            if m["data"] and m["dstart"] <= addr < m["dstart"] + m["data"]:
                return m
        return None

    tables = {}       # data address -> text address, for the jump tables
    for m in mods:
        if m["kind"] != "old" or not m["data"] or ct_FLAGS.get("notables"):
            continue
        k, hi = m["dstart"], m["dstart"] + m["data"]
        while k + 4 <= hi:
            j = k
            while j + 2 <= hi:
                w = (img[dimg(j)] << 8) | img[dimg(j) + 1]
                if w in starts and module_of(w) is m:
                    j += 2
                else:
                    break
            if j - k >= 4:
                for q in range(k, j, 2):
                    tables[q] = (img[dimg(q)] << 8) | img[dimg(q) + 1]
                k = j
            else:
                k += 2

    def is_data(v):
        """data address? combined: any value in the data or bss; separate: only a known name or the data of a module
        (a small value is a constant or a field offset, not an address)"""
        if not separate:
            return dbase <= v < bend
        return v in names or any(m["data"] and m["dstart"] <= v < m["dstart"] + m["data"] for m in mods)

    def classify(t):
        res = []
        if t.startswith(".word"):
            return res
        branch = t.split("\t")[0] in ("jr", "jp", "djnz", "dbjnz", "calr", "call")
        for h in ct_HEX.finditer(t):
            if len(h.group(1)) != 4:
                continue
            v = int(h.group(1), 16)
            before, after = t[:h.start()], t[h.end():]
            imm = before.endswith("#")
            idx = after.startswith("(")
            if branch and not imm and not idx:
                if 0 <= v < tsize:
                    res.append((h, "text", v))
                continue
            if idx:
                b = re.match(r"\((r\d+)\)", after)
                if b and b.group(1) == "r15":
                    continue
                if separate and "idxmin" in ct_FLAGS and (v < ct_FLAGS["idxmin"] or v >= 0xFF00):
                    continue
                if separate and "idxmin" in ct_FLAGS:
                    # separate I and D: an index base always addresses the data space
                    res.append((h, "data", v))
                    continue
                if is_data(v):
                    res.append((h, "data", v))
                elif v >= 0x100 and v in starts:
                    res.append((h, "text", v))
                continue
            if imm:
                if separate and "immmin" in ct_FLAGS and (v < ct_FLAGS["immmin"] or v >= 0xFF00):
                    continue
                if separate:
                    # a small constant and a data address look alike: data only when it is a known name
                    # or inside the data of a module
                    if v in names or any(m["data"] and m["dstart"] <= v < m["dstart"] + m["data"] for m in mods) or (bbase <= v < bend and v in names):
                        res.append((h, "data", v))
                    elif v < tsize and v in (tnames if split else names):
                        res.append((h, "text", v))
                    continue
                if dbase <= v < bbase or (bbase <= v < bend and v in names):
                    res.append((h, "data", v))
                elif v < tsize and v in names:
                    res.append((h, "text", v))
                continue
            if separate and not is_data(v) and 0 <= v < tsize and v in names:
                res.append((h, "text", v))
                continue
            if is_data(v):
                res.append((h, "data", v))
            elif 0 <= v < tsize:
                res.append((h, "text", v))
        return res

    problems = []

    def data_name(v, m):
        om = dmodule_of(v)
        if om is m:
            if v in names:
                return names[v], False
            return "D%04x" % (v - m["dstart"]), True
        if v in names:
            return names[v], False
        best = max((a for a in names if a <= v and dbase <= a < bend), default=None)
        if best is not None:
            return "%s+%d" % (names[best], v - best), False
        problems.append("no name for the address %04x (module %s)" % (v, m["name"]))
        return "_x%04x" % v, False

    texts = {}
    for m in mods:
        if m["kind"] != "old":
            continue
        ma, mb = m["start"], m["end"]
        if ma is None:
            ma = mb = -1	# a module with data only
        ext, local_labels, body = set(), set(), []
        exported = {a: n for n, a in m["tsyms"].items()} if split else {a: n for n, a in m["syms"].items() if ma <= a < mb}
        for pc, t in ins:
            if not (ma <= pc < mb):
                continue
            t2 = t
            for h, kind, v in sorted(classify(t), key=lambda x: -x[0].start()):
                if kind == "text":
                    if module_of(v) is m:
                        if v in exported:
                            sym = exported[v]
                        else:
                            sym = "L%04x" % (v - ma)
                            local_labels.add(v)
                    elif v in (tnames if split else names):
                        sym = (tnames if split else names)[v]
                        ext.add(sym)
                    else:
                        problems.append("no name for the text address %04x (%s)" % (v, m["name"]))
                        sym = "_x%04x" % v
                else:
                    sym, loc = data_name(v, m)
                    base = sym.split("+")[0]
                    if not loc and base not in m["comms"] and not (base in m["syms"] and dmodule_of(v) is m):
                        ext.add(base)
                t2 = t2[:h.start()] + sym + t2[h.end():]
            body.append((pc, t2.replace("\t// EPU", "")))
        outl = []
        for n, (a, sz) in m["comms"].items():
            outl.append("\t.comm\t%d, %s" % (sz, n))
        if ext:
            outl.append("\t.extern\t" + ", ".join(sorted(ext)))
        outl.append("\t.psec")
        outl.append("\t.code")
        tab_t = set(w for q, w in tables.items() if dmodule_of(q) is m)
        for pc, t in body:
            if pc in exported:
                outl.append("%s::" % exported[pc])
            elif pc in local_labels or pc in tab_t:
                outl.append("L%04x:" % (pc - ma))
            outl.append("\t" + t)
        if m["data"]:
            outl.append("\t.psec")
            outl.append("\t.data")
            lo, hi = m["dstart"], m["dstart"] + m["data"]
            lab = set()
            for pc, t in ins:
                for h, kind, v in classify(t):
                    if kind == "data" and lo <= v < hi:
                        lab.add(v)
            lab |= set(a for a in names if lo <= a < hi)
            k = lo
            while k < hi:
                if k in lab:
                    outl.append(("%s::" % names[k]) if k in names else "D%04x:" % (k - lo))
                if k in tables:
                    outl.append("\t.addr\tL%04x" % (tables[k] - ma))
                    k += 2
                    continue
                j = k + 1
                while j < hi and j not in lab and j not in tables:
                    j += 1
                chunk = img[dimg(k):dimg(j)]
                for q in range(0, len(chunk), 8):
                    outl.append("\t.byte\t" + ",".join("%%%02x" % c for c in chunk[q:q + 8]))
                k = j
        texts[m["name"]] = "\n".join(outl) + "\n"
    order = []
    for m in mods:
        if m["kind"] == "shipped":
            order.append("shipped %s" % m["name"])
            continue
        d = os.path.join(outdir, m["name"])
        os.makedirs(d, exist_ok=True)
        n = 1
        while True:
            fn = os.path.join(d, "0_%d.s" % n)
            if not os.path.exists(fn):
                open(fn, "w").write(texts[m["name"]])
                break
            if open(fn).read() == texts[m["name"]]:
                break
            n += 1
        order.append("old %s 0_%d" % (m["name"], n))
    # which program has which version of a module
    vf = os.path.join(outdir, "VERSIONS")
    table = {}
    if os.path.exists(vf):
        for line in open(vf):
            f = line.split()
            if len(f) >= 3 and not line.startswith("#"):
                table[(f[0], f[1])] = set(f[2:])
    prog_name = os.path.basename(path)
    for line in order:
        f = line.split()
        if f[0] == "old":
            table.setdefault((f[1], f[2]), set()).add(prog_name)
    with open(vf, "w") as fh:
        fh.write("# module  version  programs that contain this version (made by host/recon/libc.py cut)\n")
        for (n, v), ps in sorted(table.items()):
            fh.write("%-10s %-5s %s\n" % (n, v, " ".join(sorted(ps))))
    print("\n".join(order))
    for p in sorted(set(problems)):
        print("PROBLEM:", p, file=sys.stderr)
    return 0


# ==============================================================================================================
# libc.py cut -s (until 2026-12-05 unlink_seg.py; names with the prefix cs_)

cs_DOC = """libc.py cut -s - cut a module out of a segmented WEGA program (E611, e.g. /bin/sld) as cas assembler source.

Usage: libc.py cut -s PROGRAM START END NAME OUTDIR [EXTNAMES.json]

  PROGRAM   the segmented program (its segment 0 is the code)
  START END the code range of the module (hex), one module = one range; calr/jr/djnz inside the range stay local
  NAME      module name; the source is OUTDIR/NAME.s
  EXTNAMES  optional JSON {"0xaddr": "symbol"} for call targets outside the module (default: x<addr>)

Calls to addresses outside the range become symbols (call _sym, the linker fixes them); relative branches inside the
range become local labels L<addr>. Other operands are written as they are (absolute addresses stay numbers).
verify(): assembles with cas -u (emulator) and compares the code bytes with the program, masking the words that
the assembler relocates (symbols). Returns the number of differing non-masked bytes."""

cs_HERE = _TOOLS

cs_EMU = (paths.REPO + '/host/z8k-emu/z8k-emu')
cs_WEGA = paths.WEGA_ROOT


cs_CODESEG = 0		# the segment of the code in the program (sld 0, cas 4)


def cs_target_of(i):
    for o in i.ops:
        if o.kind == 'rel':
            return ('rel', o.a)
        if o.kind in ('da', 'x') and o.a[0] == cs_CODESEG:
            return ('abs', o.a[1])
    return (None, None)


def cs_sym(n):
    """assembler symbol of a name: names that start with an underscore are kept (`__flsbuf`), others get one"""
    return n if n.startswith('_') else '_' + n


def cs_write_source(prog, seg, a, b, name, outdir, extnames, exports=None, extra_labels=()):
    code = prog[:]
    insns = z8k.decode_range(code, seg, a, b)
    internal = {pc for pc, _ in insns}
    exports = exports or {}
    labels = set(extra_labels)
    for pc, i in insns:
        k, t = cs_target_of(i)
        # a jump or call to a fixed address inside the module is a label, too
        # lda loads a code address as a constant (a table of entries)
        if (k == 'rel' and i.mn in ('calr', 'jr', 'jpr', 'djnz', 'dbjnz')) or (k == 'abs' and i.mn in ('call', 'jp', 'lda')):
            if t in internal:
                labels.add(t)
    externs = []
    body = []
    for pc, i in insns:
        if pc in labels:
            body.append('L%x:' % pc)
        # the module start already carries the label _name:: in the header
        if pc in exports and pc != a:
            for en in ([exports[pc]] if isinstance(exports[pc], str) else exports[pc]):
                body.append('%s::' % cs_sym(en))
        text = z8k.text(i)
        k, t = cs_target_of(i)
        if i.mn in ('call', 'calr', 'jp') and k in ('abs', 'rel') and t is not None and t not in internal:
            esym = cs_sym(extnames.get('0x%x' % t, 'x%x' % t))
            if esym not in externs:
                externs.append(esym)
            if i.mn == 'calr':
                text = '%s\t%s' % (i.mn, esym)
            else:
                # jp keeps its condition code: the target is the only address in the text
                text = re.sub(r'<<%d>>%%[0-9A-F]{4}' % cs_CODESEG, esym, text, count=1)
        elif i.mn in ('calr', 'jr', 'jpr', 'djnz', 'dbjnz') and k == 'rel' and t in internal:
            text = re.sub(r'%[0-9A-F]{4}', 'L%x' % t, text, count=1)
        elif i.mn in ('call', 'jp', 'lda') and k == 'abs' and t in internal:
            text = re.sub(r'<<%d>>%%[0-9A-F]{4}' % cs_CODESEG, 'L%x' % t, text, count=1)
        # the stack segment (127) is the symbol _stkseg of the libc: the original writes _stkseg+N
        if '<<127>>' in text:
            # keep the bars the instruction has: ldb uses |..| around the stack address, ldm does not
            text = re.sub(r'<<127>>%([0-9A-F]{4})', lambda m: '_stkseg+%d' % int(m.group(1), 16), text)
            if '_stkseg' not in externs:
                externs.append('_stkseg')
        body.append('\t' + text)
    # the module start carries its name, further names of the same address (exports[a]) follow
    heads = ['%s::' % cs_sym(name)] if name else []
    if a in exports:
        for en in ([exports[a]] if isinstance(exports[a], str) else exports[a]):
            if '%s::' % cs_sym(en) not in heads:
                heads.append('%s::' % cs_sym(en))
    lines = ['\t.seg'] + ['\t.extern\t%s' % e for e in externs] + ['\t.code', ''] + heads + body
    src = os.path.join(outdir, name + '.s')
    with open(src, 'w') as f:
        f.write('\n'.join(lines) + '\n')
    return src


def cs_verify(prog, seg, a, b, src, outdir):
    """assemble src with cas -u and compare with the program bytes; relocated words are masked"""
    base = os.path.splitext(os.path.basename(src))[0]
    cwd = outdir
    r = subprocess.run([cs_EMU, '-r', cs_WEGA, '/bin/cas', '-u', '-o', base + '.o', base + '.s'], cwd=cwd,
                       capture_output=True, text=True, timeout=300)
    if r.returncode != 0:
        return None, (r.stdout + r.stderr)[:400]
    o = SOut(open(os.path.join(cwd, base + '.o'), 'rb').read())
    t = o.segs[0]['code']
    obj = bytes(o.image[:t])
    ref = prog[a:b]
    diff = 0
    for k in range(0, min(len(obj), len(ref)), 2):
        masked = any(o.reloc[k + j] for j in (0, 1)) if k + 1 < len(o.reloc) else False
        if masked:
            continue
        if obj[k:k + 2] != ref[k:k + 2]:
            diff += 1
    return diff, 'size %d against %d' % (len(obj), len(ref))


def cs_main():
    path, a, b, name, outdir = sys.argv[1], int(sys.argv[2], 16), int(sys.argv[3], 16), sys.argv[4], sys.argv[5]
    extnames = json.load(open(sys.argv[6])) if len(sys.argv) > 6 else {}
    s = SOut(open(path, 'rb').read())
    codesz = s.segs[0]['code']
    prog = bytes(s.image[0:codesz])
    seg = (s.magic >> 8) == 0xE6
    os.makedirs(outdir, exist_ok=True)
    src = cs_write_source(prog, seg, a, b, name, outdir, extnames)
    print('source', src)
    diff, info = cs_verify(prog, seg, a, b, src, outdir)
    print('verify: differing words', diff, info)


# ==============================================================================================================
# libc.py cut -d (until 2026-12-05 libc_data_seg.py; names with the prefix cd_)

cd_DOC = """libc.py cut -d - add the data words of the libc part of /bin/sld to the segmented module sources.

Each module source (src/lib/oldslibc/<object>/<version>.s, version e.g. 0_1) refers to its data as <<1>>%XXXX (segment 1 address).
This tool groups the referenced words into spans (gap up to GAP bytes), names each span _dXXXX (XXXX = start
offset), rewrites the references to _dXXXX+off and appends a .data section with the words of the original.
The words are read from /bin/sld (data offset = image offset of the data area).
Usage: libc.py cut -d SEGDIR"""

cd_HERE = _TOOLS

cd_PROG = (paths.WEGA_ROOT + '/bin/sld')
cd_GAP = 0x10
cd_REF = re.compile(r'<<1>>%([0-9A-F]{4})')


def cd_bss_ref(o, n):
    return '_bss1+%d' % (o - n)


def cd_main():
    segdir = sys.argv[1]
    s = SOut(open(cd_PROG, 'rb').read())
    data = bytes(s.image)[s.segs[0]['code']:]
    for mod in sorted(os.listdir(segdir)):
        srcs = [f for f in sorted(os.listdir(os.path.join(segdir, mod))) if f.endswith('.s')] if os.path.isdir(os.path.join(segdir, mod)) else []
        if not srcs:
            continue
        src = os.path.join(segdir, mod, srcs[0])
        text = open(src).read()
        refs = sorted({int(m, 16) for m in cd_REF.findall(text)})
        if not refs:
            continue
        # offsets behind the data area are the bss of segment 1: a linker symbol, zero at start
        bss = [r for r in refs if r >= len(data)]
        refs = [r for r in refs if r < len(data)]
        spans = []
        for r in refs:
            if spans and r - spans[-1][1] <= cd_GAP:
                spans[-1][1] = r + 2
            else:
                spans.append([r, r + 2])
        names = {}
        out = []
        for lo, hi in spans:
            name = '_d%04X' % lo
            for o in range(lo, hi, 2):
                names[o] = (name, o - lo)
        lines = text.split('\n')
        new = []
        for ln in lines:
            # references behind the data area (bss of segment 1) stay absolute, as in the original
            ln = cd_REF.sub(lambda m: m.group(0) if int(m.group(1), 16) >= len(data)
                         else '%s+%d' % names[int(m.group(1), 16)], ln)
            new.append(ln)
        body = '\n'.join(new).rstrip('\n') + '\n'
        for lo, hi in spans if spans else []:
            if lo == spans[0][0]:
                body += '\n\t.data\n'
            body += '\n_d%04X::\n' % lo
            for o in range(lo, hi, 2):
                body += '\t.word\t%%%04X\n' % (data[o] << 8 | data[o + 1])
        open(src, 'w').write(body)
        print('%-8s spans %s' % (mod, ' '.join('%04X-%04X' % (a, b) for a, b in spans)))


# ==============================================================================================================
# libc.py fit -a (until 2026-12-05 libctable.py; names with the prefix ft_)

ft_DOC = """libc.py fit -a [-o OUT] [SOURCE ...]: which C source and which compiler give which libc object.

Every SOURCE (default: the C files of src/lib/libc and of the System III libc, SYS3LIBC) is compiled with every compiler
(shipped cc, ccv1, ccv0, ccv0p; with and without -O; with the headers of the guest and with the stdio.h of src/head/oldv7). The
object is compared with the members of the shipped /lib/libc.a (cmp) and with the versions in src/lib/oldlibc and
src/lib/libc/oldcc (instructions with addresses masked, size of data; a module of oldlibc is cut from a program and has
no relocation, so this is a fit, and the bytes of code and data that differ are printed: 0 0 is the best); the external
names must be the same.
One line per fit: SOURCE COMPILER FLAGS HEADERS KIND MODULE BYTES-CODE BYTES-DATA. The proof is the cmp of a program that
is linked with the object, make -C host checkall.

Environment: WEGA, OLDROOT (with bin/ccvN), JOBS, LIBC_TMP (scratch, default /tmp/wega_libc)."""

ft_HERE = _TOOLS

ft_REPO = os.path.normpath(os.path.join(ft_HERE, '..', '..'))
ft_WEGA = os.environ.get('WEGA', os.path.normpath(os.path.join(ft_REPO, '..', 'tmp', 'wega31_root')))
ft_OLDROOT = os.environ.get('OLDROOT', os.path.normpath(os.path.join(ft_REPO, '..', 'tmp', 'oldroot')))
ft_SYS3 = paths.SYS3LIBC
ft_TMP = os.environ.get('LIBC_TMP', '/tmp/wega_libc')
ft_EMU = os.path.join(ft_REPO, 'host', 'z8k-emu', 'z8k-emu')
ft_COMPILERS = [('cc', ft_WEGA, '/bin/cc'), ('ccv1', ft_OLDROOT, '/bin/ccv1'), ('ccv1l', ft_OLDROOT, '/bin/ccv1l'), ('ccv1j', ft_OLDROOT, '/bin/ccv1j'), ('ccv1r', ft_OLDROOT, '/bin/ccv1r'), ('ccv0', ft_OLDROOT, '/bin/ccv0'), ('ccv0p', ft_OLDROOT, '/bin/ccv0p')]


def ft_norm(t):
    return re.sub(r'%[0-9A-Fa-f]{1,8}\b', 'A', t)


def ft_parts(path):
    o = SOut(open(path, 'rb').read())
    s = o.segs[0]
    img = bytes(o.image)
    return img[:s['code']], img[s['code']:s['code'] + s['data']]


def ft_names(path):
    """the external names of an object: what it defines and what it needs. __fltuse: cc names it in every object that uses
    double; a module cut from a program cannot show it"""
    return frozenset(x['name'] for x in SOut(open(path, 'rb').read()).symbols if x['type'] in (32, 34, 35) and x['name'] != '__fltuse')


def ft_key(code):
    return tuple(ft_norm(t) for _, t in zcode.insns(code, 0, len(code), False))


def ft_targets():
    """masked code -> [(kind, name, code, data)]; also the objects of the shipped members by name"""
    work = os.path.join(ft_TMP, 'orig')
    os.makedirs(work, exist_ok=True)
    subprocess.run([ft_EMU, '-r', ft_WEGA, '/bin/ar', 'x', '/lib/libc.a'], cwd=work, capture_output=True)
    res, shipped = {}, {}
    for f in sorted(os.listdir(work)):
        if f.endswith('.o'):
            shipped[f[:-2]] = open(os.path.join(work, f), 'rb').read()
            c, d = ft_parts(os.path.join(work, f))
            if c:
                res.setdefault(ft_key(c), []).append(('shipped', f[:-2], c, d, ft_names(os.path.join(work, f))))
    mods = os.path.join(ft_TMP, 'mods')
    os.makedirs(mods, exist_ok=True)
    for top, kind in ((os.path.join(ft_REPO, 'src/lib/oldlibc'), 'old'), (os.path.join(ft_REPO, 'src/lib/libc/oldcc'), 'oldcc')):
        for s in sorted(glob.glob(top + '/*/*.s')):
            n = s.split('/')[-2] + '/' + os.path.basename(s)[:-2]
            o = os.path.join(mods, kind + '_' + n.replace('/', '_') + '.o')
            if not os.path.exists(o):
                shutil.copy(s, os.path.join(mods, 'x.s'))
                subprocess.run([ft_EMU, '-r', ft_WEGA, '/bin/cas', '-u', '-o', os.path.basename(o), 'x.s'], cwd=mods, capture_output=True)
            if os.path.exists(o):
                c, d = ft_parts(o)
                if c:
                    res.setdefault(ft_key(c), []).append((kind, n, c, d, ft_names(o)))
    return res, shipped


def ft_compile_one(src, tag, comp, flags, headers, T, shipped):
    name, root, cc = comp
    base = os.path.basename(src)
    obj = base[:-2] + '.o'
    work = os.path.join(ft_TMP, 'w', '%s_%s_%s_%s_%s' % (tag, base[:-2], name, flags.strip('-') or 'n', headers))
    os.makedirs(work, exist_ok=True)
    for f in glob.glob(os.path.dirname(src) + '/*.h'):
        shutil.copy(f, work)
    shutil.copy(src, work)
    if headers == 'cparse':
        shutil.copy(os.path.join(ft_REPO, 'src/head/oldv7/stdio.h'), work)
    argv = [ft_EMU, '-r', root, cc] + ([flags] if flags else []) + ['-I.', '-c', base]
    out = []
    try:
        subprocess.run(argv, cwd=work, capture_output=True, timeout=120)
        p = os.path.join(work, obj)
        if os.path.exists(p):
            raw = open(p, 'rb').read()
            c, d = ft_parts(p)
            if base[:-2] in shipped and raw == shipped[base[:-2]]:
                out.append(('shipped=', base[:-2], 0, 0))
            nm = ft_names(p)
            for kind, n, c2, d2, nm2 in T.get(ft_key(c), []) if c else []:
                if len(d) == len(d2) and nm == nm2:
                    out.append((kind, n, sum(x != y for x, y in zip(c, c2)), sum(x != y for x, y in zip(d, d2))))
    except Exception as e:
        out.append(('error', str(e)[:40], 0, 0))
    shutil.rmtree(work, ignore_errors=True)
    return [(src, name, flags or '-', headers, *x) for x in out]


def ft_main():
    a = sys.argv[1:]
    out = sys.stdout
    if '-o' in a:
        i = a.index('-o')
        out = open(a[i + 1], 'w', buffering=1)
        del a[i:i + 2]
    srcs = a
    if not srcs:
        for top in (os.path.join(ft_REPO, 'src/lib/libc'), ft_SYS3 + '/pdp11', ft_SYS3 + '/vax'):
            for d in ('gen', 'stdio', 'sys'):
                srcs += sorted(glob.glob(os.path.join(top, d, '*.c')))
        srcs += sorted(glob.glob(os.path.join(ft_REPO, 'src/lib/oldlibc/*/*.c')))
    T, shipped = ft_targets()
    jobs = int(os.environ.get('JOBS') or max(1, (os.cpu_count() or 2) - 1))
    with concurrent.futures.ThreadPoolExecutor(jobs) as ex:
        futs = []
        for k, s in enumerate(srcs):
            has = 'stdio.h' in open(s, errors='replace').read()
            for comp in ft_COMPILERS:
                for fl in ('-O', ''):
                    for h in (('guest', 'cparse') if has and comp[0] != 'cc' else ('guest',)):
                        futs.append(ex.submit(ft_compile_one, s, str(k), comp, fl, h, T, shipped))
        for f in concurrent.futures.as_completed(futs):
            for r in f.result():
                print('\t'.join(str(x) for x in r), file=out)
    print('compiled', len(futs), file=sys.stderr)


# ==============================================================================================================
# libc.py fit (until 2026-12-05 libcfit.py; names with the prefix ff_)

ff_DOC = """libc.py fit [-v] [-c COMPILER] SOURCE.c MODULE...: try one C source against modules of oldlibc or oldcc, with every compiler.

MODULE is NAME/VERSION of src/lib/oldlibc, or oldcc:NAME/VERSION of src/lib/libc/oldcc, or shipped:NAME. Prints per module the
best compiler and headers: instructions that differ (addresses masked), then bytes of code and data that differ; EXACT
when all are 0. -v shows the differing blocks of the best one. Other headers of the directory of SOURCE are used."""

def ff_compile_all(src):
    res = []
    has = 'stdio.h' in open(src, errors='replace').read()
    for name, root, cc in ft_COMPILERS:
        for h in (('guest', 'cparse') if has else ('guest',)):
            w = tempfile.mkdtemp(dir=ft_TMP)
            for f in glob.glob(os.path.dirname(os.path.abspath(src)) + '/*.h'):
                shutil.copy(f, w)
            shutil.copy(src, w)
            if h == 'cparse':
                shutil.copy(os.path.join(ft_REPO, 'src/head/oldv7/stdio.h'), w)
            b = os.path.basename(src)
            r = subprocess.run([ft_EMU, '-r', root, cc, '-O', '-I.', '-c', b], cwd=w, capture_output=True, timeout=120)
            p = os.path.join(w, b[:-2] + '.o')
            if os.path.exists(p):
                res.append((name, h) + ft_parts(p) + (ft_names(p),))
            else:
                print('no object', name, h, (r.stdout + r.stderr)[:200])
            shutil.rmtree(w, ignore_errors=True)
    return res


def ff_module(m):
    kind = 'old'
    if ':' in m:
        kind, m = m.split(':')
    if kind == 'shipped':
        d = os.path.join(ft_TMP, 'orig', m + '.o')
    else:
        d = os.path.join(ft_TMP, 'mods', kind + '_' + m.replace('/', '_') + '.o')
    return ft_parts(d) + (ft_names(d),)


def ff_show(c):
    return [t.replace('\t', ' ') for _, t in zcode.insns(c, 0, len(c), False)]


def ff_main():
    a = sys.argv[1:]
    v = '-v' in a
    a = [x for x in a if x != '-v']
    if '-c' in a:
        i = a.index('-c')
        ft_COMPILERS = [c for c in ft_COMPILERS if c[0] == a[i + 1]]
        del a[i:i + 2]
    ft_targets()
    objs = ff_compile_all(a[0])
    for m in a[1:]:
        c, d, nm = ff_module(m)
        A = ff_show(c)
        na = [ft_norm(x) for x in A]
        best = None
        for name, h, c2, d2, nm2 in objs:
            B = ff_show(c2)
            nb = [ft_norm(x) for x in B]
            ops = [o for o in difflib.SequenceMatcher(None, na, nb, autojunk=False).get_opcodes() if o[0] != 'equal']
            n = sum(max(o[2] - o[1], o[4] - o[3]) for o in ops)
            bc = sum(x != y for x, y in zip(c, c2)) + abs(len(c) - len(c2))
            bd = sum(x != y for x, y in zip(d, d2)) + abs(len(d) - len(d2))
            k = (n, bc, bd, len(nm ^ nm2))
            if best is None or k < best[0]:
                best = (k, name, h, ops, A, B, sorted(nm ^ nm2))
        k, name, h, ops, A, B, nd = best
        print('%-16s %s %s %s: insns %d, bytes code %d data %d' % (m, 'EXACT' if k == (0, 0, 0, 0) else 'differs', name, h, k[0], k[1], k[2]) + (', names %s' % nd if nd else ''))
        if v:
            if not ops:
                for x, y in zip(A, B):
                    if x != y:
                        print('   mod', x, ' src', y)
            for o, i, j, kk, ll in ops:
                print('   mod', A[max(0, i - 1):j + 1][:10])
                print('   src', B[max(0, kk - 1):ll + 1][:10])


# ==============================================================================================================
# libc.py fit -s (until 2026-12-05 seglibfit.py; names with the prefix fs_)

fs_DOC = """libc.py fit -s [-v] PROGRAM SEG:ADDR SOURCE.c [-D name=val ...]: which segmented compiler makes the member of an old slibc from a C source.

Compiles SOURCE.c with every segmented compiler (the shipped /bin/scc of WEGA and the old ones of OLDROOT: sccvc sccv1 sccv1c sccvk sccvl scc,
with -O and without) and compares the code of the object, instruction by instruction (addresses, call targets and numbers masked), with
the code of PROGRAM at SEG:ADDR for as many bytes as the object has. Prints per compiler the number of differing instructions (0 = fits;
the bytes of the code can still differ in the addresses); -v shows the diff of the best one."""

fs_HERE = _TOOLS

fs_WEGA = paths.WEGA_ROOT
fs_OLDROOT = paths.OLDROOT
fs_EMU = os.path.normpath(os.path.join(fs_HERE, '..', 'z8k-emu', 'z8k-emu'))
fs_TMP = paths.RECON_TMP
fs_COMPILERS = [('scc', fs_WEGA, '/bin/scc')] + [(c, fs_OLDROOT, '/bin/' + c) for c in ('sccvc', 'sccv1', 'sccv1c', 'sccvk', 'sccvl', 'scc')]
fs_CODESEGS = {4: (0, 65534), 5: (65534, 50432)}    # gopt; others: pass -s SEG=OFF,SIZE


def fs_nm(t):
    t = zcode.norm_masked(t)
    t = re.sub(r'<<\d+>>', '', t)
    t = re.sub(r'^(call|calr)\t.*', 'call X', t)
    t = re.sub(r'%[0-9A-Fa-f]{2,4}\b', 'N', t)
    return re.sub(r'\|?ADDR\|?', 'A', t)


def fs_listing(code, lo, hi):
    return [(pc, fs_nm(t)) for pc, t in zcode.insns(code, lo, hi, True)]


def fs_main():
    a = sys.argv[1:]
    verbose = False
    defs = ['-DSEG', '-I.']
    while a and a[0].startswith('-'):
        if a[0] == '-v':
            verbose = True
            a = a[1:]
        elif a[0] == '-D':
            defs.append('-D' + a[1])
            a = a[2:]
        else:
            break
    prog, where, src = a[0], a[1], a[2]
    sg, ad = where.split(':')
    sg, ad = int(sg), int(ad, 16)
    s = SOut(open(prog, 'rb').read())
    off, n = fs_CODESEGS[sg]
    img = bytes(s.image[off:off + n])
    results = []
    for name, root, cc in fs_COMPILERS:
        for fl in ('-O', ''):
            w = tempfile.mkdtemp(dir=fs_TMP)
            shutil.copy(src, w)
            base = os.path.splitext(os.path.basename(src))[0]
            for h in os.listdir(os.path.dirname(os.path.abspath(src))):
                if h.endswith('.h'):
                    shutil.copy(os.path.join(os.path.dirname(os.path.abspath(src)), h), w)
            if not os.path.exists(os.path.join(w, 'stdio.h')):    # the header of the old programs (char *_ptr)
                shutil.copy(os.path.join(fs_HERE, '..', '..', 'src', 'head', 'oldv7', 'stdio.h'), w)
            r = subprocess.run([fs_EMU, '-r', root, cc] + ([fl] if fl else []) + defs + ['-c', base + '.c'], cwd=w, capture_output=True, text=True, timeout=600)
            obj = os.path.join(w, base + '.o')
            if not os.path.exists(obj):
                results.append((9999, name, fl, (r.stdout + r.stderr)[:80], None, None))
                shutil.rmtree(w, ignore_errors=True)
                continue
            o = SOut(open(obj, 'rb').read())
            code = bytes(o.image[:o.segs[0]['code']])
            mine = fs_listing(code, 0, len(code))
            orig = fs_listing(img, ad, min(ad + len(code), len(img)))
            sm = difflib.SequenceMatcher(None, [t for _, t in orig], [t for _, t in mine], autojunk=False)
            d = sum(max(i2 - i1, j2 - j1) for tag, i1, i2, j1, j2 in sm.get_opcodes() if tag != 'equal')
            results.append((d, name, fl, '%d bytes' % len(code), orig, mine))
            shutil.rmtree(w, ignore_errors=True)
    results.sort(key=lambda r: r[0])
    for d, name, fl, info, _, _ in results:
        print('%4d  %-7s %-2s %s' % (d, name, fl or '-', info))
    if verbose and results[0][4] is not None:
        d, name, fl, info, orig, mine = results[0]
        for l in difflib.unified_diff([t for _, t in orig], [t for _, t in mine], 'gopt', name, lineterm='', n=1):
            print(l)


DOCS = {
    'walk': wl_DOC, 'members': lv_DOC, 'place': pl_DOC, 'table': tb_DOC, 'groups': gr_DOC,
    'cut': ct_DOC, 'cut -s': cs_DOC, 'cut -d': cd_DOC, 'fit': ff_DOC, 'fit -a': ft_DOC, 'fit -s': fs_DOC,
}

COMMANDS = {
    'walk': wl_main, 'members': lv_main, 'place': pl_main, 'table': tb_main, 'groups': gr_main,
    'cut': ct_main, 'cut -s': cs_main, 'cut -d': cd_main, 'fit': ff_main, 'fit -a': ft_main, 'fit -s': fs_main,
}


def main():
    a = sys.argv[1:]
    if not a or a[0] not in ('walk', 'members', 'place', 'table', 'groups', 'cut', 'fit'):
        sys.exit(__doc__)
    cmd = a[0]
    rest = a[1:]
    if cmd in ('cut', 'fit') and rest and rest[0] in ('-s', '-d', '-a'):
        cmd += ' ' + rest[0]
        rest = rest[1:]
    if not rest and cmd != 'table' and cmd != 'groups' or rest[:1] in (['-h'], ['--help']):
        sys.exit(DOCS[cmd])
    sys.argv = ['libc.py ' + cmd] + rest
    COMMANDS[cmd]()


if __name__ == '__main__':
    main()
