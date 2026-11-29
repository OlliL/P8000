#!/usr/bin/env python3
"""mklayout.py [OUT]: the layouts of the kernel's structures (increment 162 step 5), measured with the kernel's compiler:
the members of each structure of STRUCTS are read from its header of src/head/sys, a program that prints the offset and
the size of every member is compiled with sccvk (the old compilers' tree OLDROOT) and run under z8k-emu; the result is
OUT (default host/tools/kernel_layout.json): {struct: {'size': N, 'members': {name: [offset, size, element size]}}}.
The offsets are never written by hand: run this after a change of a header. Environment: OLDROOT (default
../tmp/oldroot beside the repository), EMU (default host/z8k-emu/z8k-emu)."""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(HERE, '..', '..'))
HEAD = os.path.join(REPO, 'src', 'head')
# the headers in the order the kernel's sources include them (pstat.c, ps.c, df.c), and the structures measured
INCLUDES = ['param.h', 'conf.h', 'tty.h', 'inode.h', 'text.h', 'proc.h', 'dir.h', 's.out.h', 'mmu.h',
            'user.h', 'file.h', 'mount.h', 'filsys.h', 'fblk.h', 'map.h', 'sysinfo.h']
STRUCTS = {'proc': 'proc.h', 'xproc': 'proc.h', 'user': 'user.h', 'inode': 'inode.h', 'text': 'text.h', 'file': 'file.h',
           'tty': 'tty.h', 'mount': 'mount.h', 'filsys': 'filsys.h', 'fblk': 'fblk.h', 'segd': 'mmu.h', 'clist': 'tty.h',
           'sysinfo': 'sysinfo.h'}


def members(text, name):
    """the members of struct name in the header text: [(member, is_array)]; a nested struct or union is one member"""
    text = re.sub(r'/\*.*?\*/', ' ', text, flags=re.S)
    text = '\n'.join(l for l in text.split('\n') if not l.lstrip().startswith('#'))
    m = re.search(r'\bstruct\s+%s\s*\{' % name, text)
    if not m:
        raise SystemExit('mklayout: no struct %s' % name)
    i, depth, decl, out = m.end(), 1, '', []
    while depth:
        c = text[i]
        i += 1
        if c == '{':
            depth += 1
            if depth == 2:
                decl += ' {} '
            continue
        if c == '}':
            depth -= 1
            continue
        if depth > 1:
            continue
        if c != ';':
            decl += c
            continue
        d = decl.strip()
        decl = ''
        if not d:
            continue
        if '{}' in d:	# struct { ... } NAME, union { ... } NAME
            parts = [d.split('{}', 1)[1]]
        else:
            first = re.match(r'(unsigned\s+|signed\s+)?(struct\s+\w+|union\s+\w+|\w+)\s*', d)
            parts = d[first.end():].split(',')
        for p in parts:
            p = p.strip()
            n = re.search(r'(\w+)\s*(\[|$)', p.replace('*', ' '))
            if n:
                out.append((n.group(1), '[' in p))
    return out


def main(args):
    out = args[0] if args else os.path.join(HERE, 'kernel_layout.json')
    old = os.environ.get('OLDROOT') or os.path.normpath(os.path.join(REPO, '..', 'tmp', 'oldroot'))
    emu = os.environ.get('EMU') or os.path.join(REPO, 'host', 'z8k-emu', 'z8k-emu')
    w = tempfile.mkdtemp(prefix='mklayout.')
    ok = False
    try:
        shutil.copytree(os.path.join(HEAD, 'sys'), os.path.join(w, 'h', 'sys'))
        inc = [h for h in INCLUDES if os.path.exists(os.path.join(HEAD, 'sys', h))]
        src = ''.join('#include <sys/%s>\n' % h for h in inc) + 'main()\n{\n'
        mem = {}
        for s, h in STRUCTS.items():
            mem[s] = members(open(os.path.join(HEAD, 'sys', h)).read(), s)
            src += '\tprintf("S %s %%d\\n", sizeof(struct %s));\n' % (s, s)
            for n, arr in mem[s]:
                e = '((struct %s *)0)->%s' % (s, n)
                src += '\tprintf("M %s %s %%ld %%d %%d\\n", (long)&%s, sizeof(%s), sizeof(%s));\n' % (
                    s, n, e, e, e + '[0]' if arr else e)
        src += '\texit(0);\n}\n'
        open(os.path.join(w, 'lay.c'), 'w').write(src)
        r = subprocess.run([emu, '-r', old, '/bin/sccvk', '-Ih', '-o', 'lay', 'lay.c'], cwd=w, capture_output=True, text=True,
                           timeout=300)
        if r.returncode or not os.path.exists(os.path.join(w, 'lay')):
            raise SystemExit('mklayout: sccvk failed (in %s):\n' % w + r.stdout + r.stderr)
        r = subprocess.run([emu, '-r', old, './lay'], cwd=w, capture_output=True, text=True, timeout=60)
        if r.returncode:
            raise SystemExit('mklayout: the program failed:\n' + r.stdout + r.stderr)
        res = {s: {'size': 0, 'members': {}} for s in STRUCTS}
        for l in r.stdout.split('\n'):
            f = l.split()
            if f[:1] == ['S']:
                res[f[1]]['size'] = int(f[2])
            elif f[:1] == ['M']:
                res[f[1]]['members'][f[2]] = [int(f[3]) & 0xffff, int(f[4]), int(f[5])]
        with open(out, 'w') as fp:
            fp.write('{\n' + ',\n'.join('  "%s": {"size": %d, "members": {%s}}' % (
                s, v['size'], ', '.join('"%s": %s' % (n, json.dumps(m)) for n, m in v['members'].items()))
                for s, v in res.items()) + '\n}\n')
        ok = True
    finally:
        if ok:	# kept when it failed: lay.c to look at
            shutil.rmtree(w, ignore_errors=True)


if __name__ == '__main__':
    main(sys.argv[1:])
