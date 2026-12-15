"""The rules for the host candidates of the corpora of plzsys and plzcg (host/PLZ: plzsys, plzcgz8000), the C99 ports that
always have the fixes (the tables in host/PLZ/sys/README.md and host/PLZ/z8000/plzcg/README.md): keep() is host_keep(),
sys_fixed() and cg_fixed() are host_fixed() of their corpus.py (host/recon/corpusrun.py). A rule explains a difference
completely or not at all: whatever it does not name must be equal. The reasons:

  mode      only the mode of the new files: 644, the original 755 (0666 and 0777 less the umask); allowed in every rule
  column    plzsys, errors: the ^ stands in column 255 (254 for a wrong character) in the original, which also keeps and
            counts only the first error of a place. Checked: the exit status; every line of the output, the listing and
            the file of the errors but the lines of ^, of the numbers, and the counts in the last line, which must be those of the errors and
            warnings listed; the same source lines have errors, and the numbers of the original are among those of the port (of two in the columns
            254 and 255, the same place in the port, one is). Behind the first error the number of the statement may
            differ: after an error that was not counted the original goes on with the code of the statement
  truncate  a step that fails: the output file is empty, the original leaves what it has written; at most one a step
  noname    no source named (plzsys): "no file name"; -o without a name (plzcg): error 3
  length    the case long-line: a command line of more than 100 characters is not cut
  plus      the case cg_plus: no code for a + before a variable (2 bytes)
  select    the case err_stmt_201: error 113 for IF with CASE and an array as the selector
  shift     plzcg -t: the names sll and srl in the trees
"""
import os
import re

MARK = re.compile(r'^[ \t]*\^[ \t^]*$')
NUMS = re.compile(r'^(\*\*\*error\(S\) *)?(\*\*\*warning\(S\) *)?([\d ]+)$')
END = re.compile(r'^end of compilation: +(\d+) error\(s\) +(\d+) warning\(s\)$')
SRC = re.compile(r'^([ \d]{3}\d)[ \d]{4}(.*)$')
FAILED = re.compile(r'^step \d+ \S+: exit=1\n')


def keep(d):
    """the texts of the directory of a case and the beginning of the other files"""
    out = {}
    for n in sorted(os.listdir(d)):
        p = os.path.join(d, n)
        if os.path.isfile(p) and not os.path.islink(p):
            with open(p, 'rb') as f:
                out[n] = f.read().decode('latin-1')
    return out


def tree(t):
    """{name: the line of the listing without the mode of a file written}"""
    return {x.split(' ', 5)[-1] if x[:1] == 'f' else x: re.sub(r'^f (755|644) ', 'f ', x) for x in t.split('\n')}


def blocks(text):
    """(the lines that must be equal, [(the lines before it, the errors, their kinds, whether at two neighbouring places)])"""
    rest, errs, near = [], [], False
    for x in text.replace('\r', '\n').split('\n'):
        m = NUMS.match(x)
        if m and (m.group(1) or m.group(2)):
            errs.append((len(rest), set(m.group(3).split()), {k for k in (1, 2) if m.group(k)}, near))
            continue
        if MARK.match(x):
            near = x.endswith('^^') and x.count('^') == 2
            continue
        m = END.match(x)
        if m:
            x = 'end of compilation'
        m = SRC.match(x)
        if m and errs:
            x = m.group(1) + '    ' + m.group(2)
        rest.append(x)
    return rest, errs


def counted(b):
    """whether the last line has the numbers of the errors and warnings (up to 9) listed above it"""
    n = [0, 0]
    for x in b.replace('\r', '\n').split('\n'):
        m = NUMS.match(x)
        if m and (m.group(1) or m.group(2)):
            for k in m.group(3).split():
                n[int(k) <= 9] += 1
        m = END.match(x)
        if m and [int(m.group(1)), int(m.group(2))] != n:
            return False
    return True


def column(a, b):
    """whether b is a but for the right column and the further errors of a line"""
    ra, ea = blocks(a)
    rb, eb = blocks(b)
    if ra != rb or not ea or not counted(b) or [x[0] for x in ea] != [x[0] for x in eb]:
        return False
    for x, y in zip(ea, eb):
        lost = x[1] - y[1]
        if lost and not (x[3] and len(x[1]) == 2 and len(lost) == 1) or not x[2] <= y[2]:
            return False
    return True


def only113(a, b):
    """b is a with one error more, 113"""
    ra, ea = blocks(a)
    rb, eb = blocks(b)
    # behind the error: not the number of the statement, and no code any more
    ra, rb = ([SRC.sub(r'\1    \2', x) for x in y if x and not x.endswith('full') and 'z-code bytes' not in x] for y in (ra, rb))
    return not ea and len(eb) == 1 and eb[0][1] == {'113'} and ra == rb


def shifts(a, b):
    """the trees of -t: b has the names sll and srl"""
    la, lb = re.split('[\r\n]', a), re.split('[\r\n]', b)
    if len(la) != len(lb):
        return False
    for x, y in zip(la, lb):
        if x != y:
            m = re.match(r'(.*: +zshift {12})(sll|srl) {6}(\S.*)$', y)
            n = re.match(r'(.*: +zshift {12}) *(?:NoSize +)?((?!NoSize)\S.*)$', x)
            if not m or not n or (m.group(1), m.group(3)) != (n.group(1), n.group(2)):
                return False
    return True


def compare(orig, host, kept, d, text, binary, more=()):
    """None when the results differ in more than text(a, b) and binary(name, a, b) allow, else the reasons; more: files
    only the port writes"""
    why = set()
    if len(orig['steps']) != len(host['steps']):
        return None
    for a, b in zip(orig['steps'], host['steps']):
        if a != b:
            w = text(a, b)
            if not w:
                return None
            why.add(w)
    ta, tb = tree(orig['tree']), tree(host['tree'])
    if set(ta) | set(more) != set(tb):
        return None
    now = keep(d)
    empty = 0
    for n in ta:
        if ta[n] == tb[n]:
            continue
        if n not in kept or n not in now:
            return None
        if now[n] == '':
            empty += 1
            w = 'truncate' if n.endswith(('.z', '.out', '.o')) and empty <= len([x for x in host['steps'] if FAILED.match(x)]) else None
        else:
            w = binary(n, kept[n], now[n])
        if not w:
            return None
        why.add(w)
    return why


def reason(why):
    if why is None:
        return None
    return '+'.join(sorted(why)) or 'mode'


def out(step):
    """the output of a step without its first line"""
    return step.split('\n', 1)[1]


def sys_fixed(name, orig, host, kept, d):
    """host_fixed() of plzsys"""
    more = ()

    def text(a, b):
        if column(a, b):
            return 'column'
        a = a.replace('\0' * 14, 'plzsys: abort\n')    # cleared: without a source the original writes through NIL
        if 'i/o error source' in a and re.sub(r'i/o error source file *', 'plzsys: no file name', a, count=1) == b:
            return 'noname'
        if name == 'long-line' and out(a).split() == 'i/o error source file plzsys: abort'.split() and 'exit=0\n' in b and not out(b).strip():
            return 'length'
        if name == 'err_stmt_201' and 'exit=0\n' in a and 'exit=1\n' in b and {'113'} == blocks(out(b))[1][0][1]:
            return 'select'
        return None

    def binary(n, a, b):
        if n.endswith(('.l', '.e')):
            if name == 'err_stmt_201':
                return 'select' if only113(a, b) else None
            return 'column' if column(a, b) else None
        if name == 'cg_plus' and n.endswith('.z') and len(a) - len(b) == 2 and a.count('\x3b\x05') == 1:
            return 'plus'
        return None
    if name == 'long-line':
        # the files of the second step, as the original writes them for a short command line (t.z without -l is the same)
        more = ('t.l', 't.z')
        t = tree(host['tree'])
        if (t.get('t.l'), t.get('t.z')) != ('f 423 6732b447 1 t.l', 'f 262 bd3a265b 1 t.z'):
            return None
    elif name == 'err_stmt_201':
        more = ('t.e',)
    return reason(compare(orig, host, kept, d, text, binary, more))


def cg_fixed(name, orig, host, kept, d):
    """host_fixed() of plzcg"""
    def text(a, b):
        if name == 'out-none' and out(a).strip() in ('', 'plzcg: error abort 1 (input file not specified)') and out(b).strip() == 'plzcg: error abort 3 (invalid command line option)':
            return 'noname'
        # the long command line gives what the one before it gives
        if name == 'long-line' and 'error abort 3 ' in a and 'exit=0\n' in b and [out(x) for x in host['steps']].count(out(b)) == 2:
            return 'length'
        return None

    def binary(n, a, b):
        return 'shift' if n.endswith('.l') and shifts(a, b) else None
    return reason(compare(orig, host, kept, d, text, binary))
