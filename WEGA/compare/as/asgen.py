"""The generated cases of the corpus of as (compare/as/corpus.py): asgen.cases() gives (name, {file: text}, case text).
Nothing is random: the same cases every time."""
import functools
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'tools'))
sys.path.insert(0, os.path.join(HERE, '..', 'cas', 'test'))

BLOCK = 2000


def module(name, body, procs='tproc', head=''):
    """a module with one procedure holding the lines of body; head: lines before GLOBAL"""
    return '%s MODULE\n%sGLOBAL\n%s PROCEDURE\nENTRY\n%s\nEND %s\nEND %s\n' % (
        name, head, procs, '\n'.join('\t' + l for l in body), procs, name)


# the fixed: lines of a case for a bug of the original that the shipped build fixes (host/increments/170-plz.md 3.5;
# host/recon/corpusrun.py, fixed:). ec_fixed: error %EC (236) of a full instruction buffer, which the original never
# gives (3.5.2): the shipped build lists it in front of the error 110 of the same line; on stdout the line is repeated
# for each error (its number and the source, cut at 133 characters, then the error)
def ec_fixed(src, lst='t.l', n=None, errs=1):
    """n: the line of the long operand (default: the first long ld r5,#); errs: the number of errors of the original"""
    lines = src.split('\n')
    if n is None:
        n = next(k for k, l in enumerate(lines) if len(l) > 120 and l.lstrip().startswith('ld r5,#')) + 1
    head = ('%4d ' % n + lines[n - 1])[:133]
    e110 = '             **** ERROR     110\\n'
    word = lambda k: '%4d error%s' % (k, 's' if k > 1 else ' ')
    return ("fixed: output '%s%s' '%s             **** ERROR     236\\n%s%s'\n" % (head, e110, head, head, e110) +
            "fixed: output '%s' '%s'\n" % (word(errs), word(errs + 1)) +
            "fixed: output 'as: exit=%d' 'as: exit=%d'\n" % (errs, errs + 1) +	# the status is the number of errors
            "fixed: file %s '             **** ERROR  110\\n' '             **** ERROR  236\\n             **** ERROR  110\\n'\n" % lst +
            "fixed: file %s '%s\\n' '%s\\n'\n" % (lst, word(errs), word(errs + 1)))


# 3.5.4: field (recur.p) returned an unset frame word after error %66; the shipped build gives 0:
# the address of the record itself (0010). The garbage is a frame word: it depends on what lies on the stack, so on the
# environment of the run (under corpusrun FE90, with -z FE8A; a fixed: line that no longer finds it fails visibly)
FIELD_FIX = ("fixed: file t.l 'FE90\\x27' '0010\\x27'\n"
             "fixed: file t.o '\\x61\\x05\\xfe\\x90' '\\x61\\x05\\x00\\x10'\n")
# 3.5.4: p5398 (ofile.p) listed the error word of a long operand with an unset mark (nothing); the shipped build: a blank
P5398_FIX = "fixed: file t.l 'FFFF \\n' 'FFFF  \\n'\n"
# 3.5.14: `IF rr4` without CASE (err_select_02): the original jumps to no label (001F from unset memory, error 50);
# the shipped build jumps to the end of the IF. The object: the original's own for `jr ne,e9` with e9: in front of
# END tproc (the same bytes, measured 2026-12-14), as windows of the original's object.
_SEL02_OUT = ("fixed: output '  17   ret\\n             **** ERROR      50\\n' ''\n"
              "fixed: output '   3 errors' '   2 errors'\n"
              "fixed: output 'as: exit=3' 'as: exit=2'\n"
              "fixed: file t.l '0000 5E0E  001F      17   ret\\n' '0000 EE01            17   ret\\n'\n"
              "fixed: file t.l '             **** ERROR   50\\n0004 9E08  \\n' '0002 9E08  \\n'\n"
              "fixed: file t.l '0006                 18 END tproc' '0004                 18 END tproc'\n"
              "fixed: file t.l '   3 errors' '   2 errors'\n")
SEL02_FIX = _SEL02_OUT + (
    "fixed: file t.o '\\x00\\x00\\x1a\\x00\\x00' '\\x00\\x00\\x18\\x00\\x00'\n"
    "fixed: file t.o '\\x00\\x00\\x06\\x00\\x14' '\\x00\\x00\\x04\\x00\\x14'\n"
    "fixed: file t.o '\\x00\\x00^\\x0e\\x00\\x1f\\x9e\\x08\\x00\\x00\\x00\\x00' '\\x00\\x00\\xee\\x01\\x9e\\x08\\x00\\x00'\n")
# 3.5.17: a name declared again in a LOCAL block gets a symbol without name (error 99, mchecksame); the original puts it
# on the list of the block and localdelete gives error 255 for it at the END of the procedure (once per such name: the
# fields a b w l of a LOCAL record, whose names REC of DHEAD declares already); the shipped build skips it.
def local_fixed(errs, n=4, end=22):
    word = lambda k: '%4d error%s' % (k, 's' if k > 1 else ' ')
    e = '             **** ERROR  255/0000\\n'
    return ("fixed: output '%4d END tproc\\n             **** ERROR     255/      0\\n' ''\n" % end +
            "fixed: output '%s' '%s'\n" % (word(errs), word(errs - n)) +
            "fixed: output 'as: exit=%d' 'as: exit=%d'\n" % (errs, errs - n) +
            "fixed: file t.l '%2d END tproc\\n%s' '%2d END tproc\\n'\n" % (end, e * n, end) +
            "fixed: file t.l '%s\\n' '%s\\n'\n" % (word(errs), word(errs - n)))


# the fixed: lines that differ with -z (zvariants): the garbage of the original differs there
ZFIXED = {FIELD_FIX: ("fixed: file t.l 'FE8A\\x27' '0010\\x27'\n"
                      "fixed: file t.o '\\x21\\xfe\\x8a\\x21' '\\x21\\x00\\x10\\x21'\n"),
          SEL02_FIX: _SEL02_OUT + (
              "fixed: file t.o '\\x03\\x00\\x1at\\x0c' '\\x03\\x00\\x18t\\x0c'\n"
              "fixed: file t.o '\\x00\\x00\\x06t_' '\\x00\\x00\\x04t_'\n"
              "fixed: file t.o '\\x00A\\x03!^\\x0e\\x00\\x1f\\x9e\\x08' '\\x00A\\x02!\\xee\\x01\\x9e\\x08'\n")}

@functools.lru_cache(maxsize=None)
def _ops(mode):
    import casgen
    return [o[1] for o in casgen.opcodes(mode)]


def rejected(mode):
    """{line: error number} of the instructions of mode the original rejects (oprej_MODE.txt)"""
    out = {}
    for l in open(os.path.join(HERE, 'oprej_%s.txt' % mode)):
        if not l.startswith('#'):
            e, text = l.rstrip('\n').split('\t', 1)
            out[text] = e
    return out


def op_cases():
    """the instructions of z8k.py: the ones the original takes in blocks (its whole object), the ones it rejects in a
    block of their own per mode (the error of each); MODE ns nonsegmented, sl and ss segmented ($SEGMENTED; long and
    short addresses)"""
    for mode in ('ns', 'sl', 'ss'):
        rej = rejected(mode)
        ops = [o for o in _ops(mode) if o not in rej]
        head = '$SEGMENTED\n' if mode != 'ns' else ''
        for k in range(0, len(ops), BLOCK):
            yield ('op_%s_%02d' % (mode, k // BLOCK), {'t.s': module('t', ops[k:k + BLOCK], head=head)},
                   'step: as -u -o t.o t.s\n')
        bad = [o for o in _ops(mode) if o in rej]
        for k in range(0, len(bad), BLOCK):
            yield ('oprej_%s_%02d' % (mode, k // BLOCK), {'t.s': module('t', bad[k:k + BLOCK], head=head)},
                   'step: as -u -o t.o t.s\n')


# group 1b: the instructions of the permanent names (pst.s) the table of z8k.py does not give: the block and string
# instructions, the dynamic shifts, LDM, DJNZB, CLRL, the control registers PSAP and NSP, the condition NT, FLDM and the
# FF registers; each with right and wrong operands, in a listing (the code or the error of each line)
def blk_lines(seg):
    r = ('rr2', 'rr4') if seg else ('r2', 'r4')
    a1, a2 = '@' + r[0], '@' + r[1]
    lines = []
    for b in ('cpsd', 'cpsi', 'cpsdr', 'cpsir'):
        for m in (b, b + 'b'):
            lines += ['%s %s,%s,r6,%s' % (m, a1, a2, c) for c in ('eq', 'nt', 'ult', 'nz')]
            lines += ['%s %s,%s,r6' % (m, a1, a2), '%s rh1,%s,r6,eq' % (m, a2), '%s %s,%s,rr6,eq' % (m, a1, a2)]
    for b in ('ldd', 'ldi', 'lddr', 'ldir', 'trdb', 'trib', 'trdrb', 'trirb', 'trtdb', 'trtib', 'trtdrb', 'trtirb'):
        for m in (b, b + 'b') if not b.startswith('tr') else (b,):
            lines += ['%s %s,%s,r6' % (m, a1, a2), '%s %s,%s,r0' % (m, a1, a2), '%s %s,%s' % (m, a1, a2),
                      '%s r1,%s,r6' % (m, a2), '%s %s,%s,#3' % (m, a1, a2)]
    for b in ('ind', 'ini', 'indr', 'inir', 'outd', 'outi', 'otdr', 'otir', 'sind', 'sini', 'sindr', 'sinir', 'soutd',
              'souti', 'sotdr', 'sotir'):
        for m in (b, b + 'b'):
            lines += ['%s %s,@r5,r6' % (m, a1), '%s @r5,%s,r6' % (m, a1), '%s %s,@r0,r6' % (m, a1),
                      '%s %s,%s' % (m, a1, a2), '%s %s,#5,r6' % (m, a1)]
    for m, d in (('sda', 'r4'), ('sdab', 'rh4'), ('sdal', 'rr4'), ('sdl', 'r4'), ('sdlb', 'rl4'), ('sdll', 'rr4')):
        lines += ['%s %s,r6' % (m, d), '%s %s,r0' % (m, d), '%s %s,#2' % (m, d), '%s %s,rr6' % (m, d), '%s %s' % (m, d),
                  '%s r4,r6' % m, '%s rh4,r6' % m, '%s rr4,r6' % m]
    for n in ('1', '3', '16', '17', '0'):
        lines += ['ldm r1,%s,#%s' % (a2, n), 'ldm %s,r1,#%s' % (a2, n), 'ldm r1,other,#%s' % n,
                  'ldm other,r1,#%s' % n, 'ldm r1,other(r5),#%s' % n, 'ldm other(r5),r1,#%s' % n]
    lines += ['ldm r14,%s,#3' % a2, 'ldm rr2,%s,#2' % a2]
    lines += ['djnzb rh1,back', 'djnzb r1,back', 'djnz rh1,back', 'dbjnz rl1,back', 'clrl rr4', 'clrl r4', 'clrl other',
              'clrl @r4', 'ldctl r1,psap', 'ldctl psap,r1', 'ldctl r1,nsp', 'ldctl nsp,r1', 'ldctl r1,psapseg',
              'ldctl r1,nspoff', 'jp nt,back', 'ret nt', 'tcc nt,r4', 'IF nt THEN', 'nop', 'FI', 'jr nt,back']
    lines += ['fldm %s' % o for o in ('', 'f0', 'ff2', 'r4', '@r4', 'f0,@r4', '@r4,f0', 'f0,@r4,#2', '@r4,f0,#2',
                                    'f0,other,#2', 'ff4,@r4,#3', 'f0,r4,#2')]
    lines += ['fld %s,%s' % (a, b) for a in ('ff2', 'ff4', 'f0') for b in ('ff2', 'ff4', 'f1', '@r4')]
    return lines


# the operand fields at and beyond their bounds (the formats of p5664 and its neighbours, ofile.p): bit numbers, shift
# counts, the counts of INC DEC LDK DJNZ, ports, SC, the immediate of byte instructions, rotate counts
BOUNDS = ['-1', '0', '1', '2', '3', '7', '8', '9', '15', '16', '17', '31', '32', '33', '255', '256', '%FFFF', 'K']


def bound_lines():
    lines = []
    for n in BOUNDS:
        lines += ['bit r4,#%s' % n, 'bitb rh4,#%s' % n, 'set r4,#%s' % n, 'setb rl4,#%s' % n, 'res @r4,#%s' % n,
                  'resb other,#%s' % n, 'bit other(r5),#%s' % n]
        for sh in ('sla', 'sra', 'sll', 'srl'):
            lines += ['%s r4,#%s' % (sh, n), '%sb rh4,#%s' % (sh, n), '%sl rr4,#%s' % (sh, n)]
        for ro in ('rl', 'rr', 'rlc', 'rrc'):
            lines += ['%s r4,#%s' % (ro, n), '%sb rl4,#%s' % (ro, n)]
        lines += ['inc r4,#%s' % n, 'decb rh4,#%s' % n, 'inc other,#%s' % n, 'ldk r4,#%s' % n, 'sc #%s' % n,
                  'in r4,#%s' % n, 'out #%s,r4' % n, 'inb rh4,#%s' % n, 'sin r4,#%s' % n, 'ldb rh4,#%s' % n,
                  'addb rl4,#%s' % n, 'cpb rh4,#%s' % n, 'ld r4,#%s' % n, 'ldl rr4,#%s' % n, 'rldb rh4,rl%s' % n[:1],
                  'ldctl r4,#%s' % n]
    return lines


def bound_cases():
    for mode in ('ns', 'ss'):
        head = '$SEGMENTED\n' if mode == 'ss' else ''
        yield ('opbound_%s' % mode, {'t.s': expr_module(bound_lines(), head)}, 'step: as -u -l -o t.o t.s\n')


def blk_cases():
    for mode in ('ns', 'ss'):
        head = '$SEGMENTED\n' if mode == 'ss' else ''
        yield ('opblk_%s' % mode, {'t.s': expr_module(blk_lines(mode == 'ss'), head)}, 'step: as -u -f -l -o t.o t.s\n')


# group 2: jumps and labels. A relative instruction at a distance of n words of filler (nop, one word) from its label,
# forward (the instruction, n nops, the label) and backward (the label, n nops, the instruction), n around the bounds of
# its displacement; chains of k JPR to one label (the optimizer of pass 1 lengthens one, which pushes the others out);
# references to EXTERNAL procedures and data with offsets. Each in a case of its own (an error stops the object).
REL = [
    ('jr', 'jr %s', (125, 126, 127, 128, 129), (126, 127, 128, 129)),
    ('jrcc', 'jr nz,%s', (126, 127, 128), (127, 128, 129)),
    ('jpr', 'jpr %s', (125, 126, 127, 128, 129), (126, 127, 128, 129)),
    ('jprcc', 'jpr ult,%s', (126, 127, 128), (127, 128, 129)),
    ('djnz', 'djnz r3,%s', (0, 1), (125, 126, 127, 128)),
    ('dbjnz', 'dbjnz rl3,%s', (0,), (126, 127, 128)),
    ('calr', 'calr %s', (2045, 2046, 2047, 2048), (2046, 2047, 2048, 2049)),
    ('callr', 'callr %s', (2045, 2046, 2047, 2048), (2046, 2047, 2048, 2049)),
    ('ldr', 'ldr r4,%s', (16381, 16382, 16383, 16384), (16381, 16382, 16383, 16384)),
    ('ldrb', 'ldrb rl4,%s', (16382, 16383, 16384), (16382, 16383, 16384)),
    ('ldrl', 'ldrl rr4,%s', (16382, 16383, 16384), (16382, 16383, 16384)),
    ('ldar', 'ldar r4,%s', (16382, 16383, 16384), (16382, 16383, 16384)),
]
CC = ['f', 'lt', 'le', 'ule', 'ov', 'pe', 'mi', 'eq', 'z', 'c', 'ult', 't', 'ge', 'gt', 'ugt', 'nov', 'po', 'pl', 'ne', 'nz',
      'nc', 'uge']


def rel_cases():
    for seg in ('ns', 'ss'):
        head = '$SEGMENTED\n' if seg != 'ns' else ''
        for name, form, fwd, back in REL:
            for n in fwd:
                body = [form % 'lab'] + ['nop'] * n + ['lab:', 'ret']
                yield ('rel_%s_%s_f%d' % (seg, name, n), {'t.s': module('t', body, head=head)}, 'step: as -u -o t.o t.s\n')
            for n in back:
                body = ['lab:'] + ['nop'] * n + [form % 'lab', 'ret']
                yield ('rel_%s_%s_b%d' % (seg, name, n), {'t.s': module('t', body, head=head)}, 'step: as -u -o t.o t.s\n')
        # every condition code with jr, jpr, and the ones of the flags with jp, call (absolute, relocated)
        body = ['lab:'] + ['jr %s,lab' % c for c in CC] + ['jpr %s,lab' % c for c in CC] + ['jp %s,lab' % c for c in CC] + \
            ['jp %s,@%s' % (c, 'rr4' if seg != 'ns' else 'r4') for c in CC] + ['call lab', 'ret']
        yield ('rel_%s_cc' % seg, {'t.s': module('t', body, head=head)}, 'step: as -u -o t.o t.s\n')
        # chains of k JPR (forward and backward) at the bound
        for k in (1, 2, 3, 4, 6):
            for n in (123, 124, 125, 126, 127):
                body = ['jpr lab'] * k + ['nop'] * n + ['lab:', 'ret']
                yield ('jprchain_%s_f%d_%d' % (seg, k, n), {'t.s': module('t', body, head=head)}, 'step: as -u -o t.o t.s\n')
                body = ['lab:'] + ['nop'] * n + ['jpr lab'] * k + ['ret']
                yield ('jprchain_%s_b%d_%d' % (seg, k, n), {'t.s': module('t', body, head=head)}, 'step: as -u -o t.o t.s\n')
        # JPR over JPR: two labels, the jumps of each crossing the other's
        for n in (60, 62, 63, 64, 65):
            body = ['jpr l1', 'jpr l2'] + ['nop'] * n + ['l1:'] + ['jpr l2', 'jpr l1'] + ['nop'] * n + ['l2:', 'ret']
            yield ('jprcross_%s_%d' % (seg, n), {'t.s': module('t', body, head=head)}, 'step: as -u -o t.o t.s\n')
        # EXTERNAL procedures and data, with offsets, as operands of every kind of instruction that takes an address
        ext = 'EXTERNAL\nxproc PROCEDURE\nxdat WORD\nxarr ARRAY [10 WORD]\nxb BYTE\nxl LONG\n'
        r = 'rr4' if seg != 'ns' else 'r4'
        body = ['callr xproc', 'jpr xproc', 'call xproc', 'jp xproc', 'jp nz,xproc', 'ld r5,xdat', 'ld r5,xdat+4',
                'ld r5,xarr+18', 'ld xdat,r5', 'ldb rl5,xb', 'ldl rr6,xl', 'lda %s,xarr' % r, 'lda %s,xarr+2' % r,
                'ld r5,xarr(r3)', 'ld r5,xarr+6(r3)', 'ld xarr(r3),r5', 'inc xdat,#2', 'clr xdat', 'push @r15,xdat',
                'ld r5,#xdat', 'ld r5,#xarr+4', 'ldl rr6,#xproc', 'ret']
        yield ('ext_%s' % seg, {'t.s': module('t', body, head=head + ext)}, 'step: as -u -o t.o t.s\n')
        # the same without -u (undefined names are errors) and the EXTERNAL list left out with -u
        yield ('ext_%s_nou' % seg, {'t.s': module('t', body, head=head + ext)}, 'step: as -o t.o t.s\n')
        yield ('undef_%s_u' % seg, {'t.s': module('t', body, head=head)}, 'step: as -u -o t.o t.s\n')
        yield ('undef_%s_nou' % seg, {'t.s': module('t', body, head=head)}, 'step: as -o t.o t.s\n')



# group 3: declarations. One declaration per case (an error stops only its own case), in GLOBAL, INTERNAL, LOCAL and
# EXTERNAL, of every shape of type, with its kinds of initial value, used by an instruction; assembled with a listing
# (-l: the addresses and the data). CONSTANT and TYPE in front of every module.
DHEAD = """CONSTANT
  K := 7
  KC := 'A'
  KN := -3
TYPE
  TW WORD
  TB BYTE
  REC RECORD [a b BYTE w WORD l LONG]
  ARR ARRAY [4 WORD]
GLOBAL
  other WORD
  glab LABEL
"""
SCALARS = ['5', '-1', '%FF', '%FFFF', '%7FFF', '%8000', '%12345678', "'A'", "'%R'", "'%%'", 'K', 'K * 2 + 1', 'KN',
           'KC', 'SIZEOF REC', 'SIZEOF ARR', 'glab', 'other', 'other + 2', '?', '65536', '256', '-129', '- - 3',
           '(K + 1) * (K - 1)', 'K / 2', 'K MOD 4', 'K SHL 2', 'K SHR 1', 'K LAND 3', 'K LOR 8', 'K LXOR 5', 'LNOT K']
SHAPES = [
    # name, type, use, initial values (None: the SCALARS)
    ('byte', 'BYTE', 'ldb rl5,%s', None),
    ('word', 'WORD', 'ld r5,%s', None),
    ('long', 'LONG', 'ldl rr4,%s', None),
    ('short', 'SHORT_INTEGER', 'ldb rl5,%s', ['-1', '127', '-128', '255', '256']),
    ('integer', 'INTEGER', 'ld r5,%s', ['-1', '32767', '-32768', '65535']),
    ('longint', 'LONG_INTEGER', 'ldl rr4,%s', ['-1', '%7FFFFFFF', '%80000000']),
    ('tw', 'TW', 'ld r5,%s', ['K']),
    ('tb', 'TB', 'ldb rl5,%s', ['K']),
    ('arr1', 'ARRAY [4 WORD]', 'ld r5,%s[2]', ['[1 2 3 4]', '[1 2]', '[1 2 ...]', '[7 ...]', '[1 2 3 4 5]', '[? 2 ? 4]',
                                                 '[]', '[K KN KC glab]']),
    ('arr2', 'ARRAY [2 3 BYTE]', 'ldb rl5,%s[1 2]', ['[1 2 3 4 5 6]', '[[1 2 3] [4 5 6]]', '[[1 2 ...] ...]']),
    ('arrarr', 'ARRAY [2 ARRAY [3 BYTE]]', 'ldb rl5,%s[1][2]', ['[[1 2 3] [4 5 6]]', '[[1 ...] [2 ...]]']),
    ('arrlong', 'ARRAY [3 LONG]', 'ldl rr4,%s[1]', ['[1 2 3]', '[%12345678 ...]']),
    ('arrtype', 'ARR', 'ld r5,%s[3]', ['[1 2 3 4]', '[1 2 ...]']),
    ('star_byte', 'ARRAY [* BYTE]', 'ldb rl5,%s[1]', ["'abc'", "'a%Rb'", "'%%'", "''", "'ab' 'cd'", '[1 2 3]',
                                                       "'%41%42'", "'%q'"]),
    ('star_word', 'ARRAY [* WORD]', 'ld r5,%s[1]', ['[1 2 3]', '[K glab other]', "'ab'"]),
    ('rec', 'RECORD [a b BYTE w WORD l LONG]', 'ld r5,%s.w', ['[1 2 3 4]', '[1 2 ...]', '[1]', '[? ? 3 ?]']),
    ('recarr', 'RECORD [x WORD y ARRAY [2 WORD]]', 'ld r5,%s.y[1]', ['[1 [2 3]]', '[1 2 3]']),
    ('rectype', 'REC', 'ldl rr4,%s.l', ['[1 2 3 4]']),
    ('arrrec', 'ARRAY [3 REC]', 'ld r5,%s[1].w', ['[[1 2 3 4] [5 6 7 8] [9 10 11 12]]', '[[1 2 3 4] ...]']),
    ('recrec', 'RECORD [r REC z BYTE]', 'ld r5,%s.r.w', ['[[1 2 3 4] 5]']),
]


def decl_module(section, decl, use):
    if section == 'LOCAL':
        return 't MODULE\n%sGLOBAL\ntproc PROCEDURE\nLOCAL\n  %s\nENTRY\nglab:\n  %s\n  ret\nEND tproc\nEND t\n' % (
            DHEAD, decl, use)
    return 't MODULE\n%s%s\n  %s\nGLOBAL\ntproc PROCEDURE\nENTRY\nglab:\n  %s\n  ret\nEND tproc\nEND t\n' % (
        DHEAD, section, decl, use)


def decl_cases():
    step = 'step: as -u -l -o t.o t.s\n'
    for name, typ, use, inits in SHAPES:
        for section in ('GLOBAL', 'INTERNAL', 'LOCAL', 'EXTERNAL'):
            sname = section.lower()[:3]
            lfx = local_fixed(5) if (name, section) == ('rec', 'LOCAL') else ''
            yield ('decl_%s_%s' % (name, sname), {'t.s': decl_module(section, 'var1 %s' % typ, use % 'var1')}, step + lfx)
            yield ('decl_%s_%s_multi' % (name, sname), {'t.s': decl_module(section, 'var1 var2 var3 %s' % typ, use % 'var3')},
                   step + lfx)
            if section == 'EXTERNAL':
                continue
            for k, init in enumerate(SCALARS if inits is None else inits):
                # with [1] (k 2) the record ends with the errors 255 of localdelete too (3.5.17)
                yield ('decl_%s_%s_i%02d' % (name, sname, k), {'t.s': decl_module(section, 'var1 %s := %s' % (typ, init),
                                                                                  use % 'var1')},
                       step + (local_fixed(8) if lfx and k == 2 else ''))
            if inits is None:
                yield ('decl_%s_%s_mi' % (name, sname), {'t.s': decl_module(section, 'var1 var2 var3 %s := [1 2 3]' % typ,
                                                                             use % 'var2')}, step)
                yield ('decl_%s_%s_mr' % (name, sname), {'t.s': decl_module(section, 'var1 var2 var3 %s := [1 ...]' % typ,
                                                                             use % 'var2')}, step)
    # CONSTANT and TYPE alone, labels, SIZEOF of every type, a type used before its definition
    yield ('decl_labels', {'t.s': decl_module('GLOBAL', 'l1 l2 LABEL', 'jp l1\nl1:\n  jr l2\nl2:')}, step)
    body = ['ld r5,#SIZEOF %s' % x for x in ('BYTE', 'WORD', 'LONG', 'TW', 'TB', 'REC', 'ARR', 'INTEGER')]
    yield ('decl_sizeof', {'t.s': decl_module('GLOBAL', 'x WORD', '\n  '.join(body))}, step)
    yield ('decl_typefwd', {'t.s': 't MODULE\nTYPE\n  A1 ARRAY [2 B1]\n  B1 WORD\nGLOBAL\n  var1 A1\nEND t\n'}, step)
    yield ('decl_constexpr', {'t.s': 't MODULE\nCONSTANT\n  A := 1\n  B := A + 1\n  C := B * B SHL 2\n  D := C / 0\n'
                                     '  E := %FFFF + 1\n  F := \'AB\'\nGLOBAL\n  var1 ARRAY [6 WORD] := [A B C D E F]\nEND t\n'}, step)
    yield ('decl_redefine', {'t.s': decl_module('GLOBAL', 'other WORD', 'ld r5,other')}, step)



# group 4: expressions. Every binary operator with every kind of operand on both sides (constants of each size and sign,
# characters, CONSTANT names, a label before and one after the use (open in pass 1: pass 2 computes it), an EXTERNAL
# name, SIZEOF), unary operators, precedence and parentheses, as an immediate of a byte, word and long instruction and as
# an address; SEG and OFFSET segmented. One module per operator and context (an error is shown in its line).
EOPND = ['0', '1', '5', '-5', '%7F', '%FF', '%7FFF', '%FFFF', '%8000', '%12345678', '%FFFFFFFF', "'A'", "'AB'", 'K', 'KN',
         'SIZEOF REC', 'back', 'fwd', 'xdat', 'other', '33', '16', '32']
# shift counts the original computes right in both passes (3.5.12)
SHIFTOK = ('1', '5', '16', 'K', 'SIZEOF REC')
# divisors of 2 ** 31 and more: the original divides wrong (3.5.13); the cases of div.txt (mkdiv.py)
DIVBIG = ('-5', '%FFFFFFFF', 'KN')


def opnd_ok(op, b):
    """b as the right operand of op in the generic cases: not the counts and divisors of shift.txt and div.txt"""
    return b in SHIFTOK if op in ('SHL', 'SHR') else op != '/' or b not in DIVBIG
EOPS = ['+', '-', '*', '/', 'MOD', 'SHL', 'SHR', 'LAND', 'LOR', 'LXOR', '=', '<>', '<', '>', '<=', '>=']
ECTX = [('b', 'ldb rl5,#(%s)'), ('w', 'ld r5,#(%s)'), ('l', 'ldl rr4,#(%s)'), ('a', 'ld r5,%s'), ('bv', 'wval %s')]
EHEAD = """CONSTANT
  K := 7
  KN := -3
TYPE
  REC RECORD [a b BYTE w WORD l LONG]
EXTERNAL
  xdat WORD
GLOBAL
  other WORD
"""


def expr_module(lines, head=''):
    return 't MODULE\n%s%sGLOBAL\ntproc PROCEDURE\nENTRY\nback:\n%s\nfwd:\n  ret\nEND tproc\nEND t\n' % (
        head, EHEAD, '\n'.join('  ' + l for l in lines))


# 3.5.12: in expr_prec a comparison as a shift count (7 SHR (3 <> 2)): TRUE (%FF..) is a count of 32 or more, which
# the original divides by 0 (x unchanged, 7), the shipped build gives 0. The code of statements 338..350 (7 SHR (3 o2 2) for
# o2 <> < > <= >=) as one block: the listing lines of 338, 344 and 350 and the immediate of their instructions.
PREC_CODE = {'b': lambda v: [0xCD, v], 'bv': lambda v: [0, v], 'w': lambda v: [0x21, 5, 0, v],
             'a': lambda v: [0x61, 5, 0, v], 'l': lambda v: [0x14, 4, 0, v & 0x80 and v, 0, v],
             'l_z': lambda v: [0x21, 0x14, 4, 0x22, 0, v & 0x80 and v, 0, v]}
PREC_LIST = {'b': ('%s CD%02X           %s   ldb rl5,#(7 SHR (3 %s 2))\\n', ('0286', '0292', '029E')),
             'bv': ('%s 00%02X           %s   wval 7 SHR (3 %s 2)\\n', ('0286', '0292', '029E')),
             'w': ('%s 2105  00%02X     %s   ld r5,#(7 SHR (3 %s 2))\\n', ('050C', '0524', '053C')),
             'a': ('%s 6105  00%02X     %s   ld r5,7 SHR (3 %s 2)\\n', ('050C', '0524', '053C')),
             'l': ('%s 00%02X  \\n', ('0796', '07BA', '07DE'))}


def prec_fixed(cn, z=''):
    """the fixed: lines of expr_prec_CN (3.5.12)"""
    old = [7, 0xFF, 0xFF, 7, 0, 0] * 2 + [7]
    new = [0 if k % 6 == 0 else v for k, v in enumerate(old)]
    enc = PREC_CODE[cn + z]
    blk = lambda vs: ''.join('\\x%02x' % b for v in vs for b in enc(v))
    form, addrs = PREC_LIST[cn]
    lst = ''.join("fixed: file t.l '%s' '%s'\n" % (form % ((a, 7) + ((n, o2) if cn != 'l' else ())),
                                                     form % ((a, 0) + ((n, o2) if cn != 'l' else ())))
                  for a, n, o2 in zip(addrs, ('338', '344', '350'), ('<>', '>', '>=')))
    return lst + "fixed: file t.o '%s' '%s'\n" % (blk(old), blk(new))


ZFIXED[prec_fixed('l')] = prec_fixed('l', '_z')


def expr_cases():
    step = 'step: as -u -l -o t.o t.s\n'
    for k, op in enumerate(EOPS):
        for cn, form in ECTX:
            # the shift counts the original computes right in both passes; 0, 31, 32 and more are the cases of
            # shift.txt (mkshift.py, 3.5.12); a count beyond 40: the original shifts bit by bit (%FFFFFFFF: hours)
            lines = [form % ('%s %s %s' % (a, op, b)) for a in EOPND for b in EOPND if opnd_ok(op, b)]
            yield ('expr_op%02d_%s' % (k, cn), {'t.s': expr_module(lines)}, step)
    for cn, form in ECTX:
        lines = [form % ('%s%s' % (u, a)) for u in ('-', '+', 'LNOT ', '- -', 'LNOT LNOT ', '-(', ) for a in EOPND
                 if u != '-('] + [form % ('-(%s)' % a) for a in EOPND]
        yield ('expr_unary_%s' % cn, {'t.s': expr_module(lines)}, step)
        # precedence: every pair of operators in a op1 b op2 c, and with parentheses
        lines = []
        for o1 in EOPS:
            for o2 in EOPS:
                lines += [form % ('7 %s 3 %s 2' % (o1, o2)), form % ('(7 %s 3) %s 2' % (o1, o2)),
                          form % ('7 %s (3 %s 2)' % (o1, o2))]
        yield ('expr_prec_%s' % cn, {'t.s': expr_module(lines)}, step + prec_fixed(cn))
    # labels and externals in address operands of each kind
    lines = []
    for a in ('back', 'fwd', 'xdat', 'other'):
        for off in ('', '+2', '-2', '+fwd-back', '-back+fwd', '*2', '+%10000'):
            lines += ['ld r5,%s%s' % (a, off), 'ld r5,%s%s(r3)' % (a, off), 'ld r5,#%s%s' % (a, off), 'jp %s%s' % (a, off),
                      'lda r5,%s%s' % (a, off)]
    yield ('expr_addr', {'t.s': expr_module(lines)}, step)
    lines = []
    for a in ('back', 'fwd', 'xdat', 'other', '%12345678', '5'):
        lines += ['ldl rr4,#SEG %s' % a, 'ld r5,#OFFSET %s' % a, 'ldb rl5,#SEG %s' % a, 'ld r5,#SEG %s' % a,
                  'ldl rr4,#%s' % a, 'ld r5,%s' % a, 'ld r5,<<5>>%s' % a, 'ld r5,|%s|' % a]
    yield ('expr_seg_ss', {'t.s': expr_module(lines, '$SEGMENTED\n')}, step + P5398_FIX)
    yield ('expr_seg_ns', {'t.s': expr_module(lines)}, step + P5398_FIX)
    # SEG and OFFSET inside the short form #|..| and of values pass 2 computes (fwd - back), segmented (the cases of
    # p4ca2, ofile.p, and oputsaddr, zobj.p)
    lines = []
    for a in ('back', 'fwd', 'xdat', 'other', '(fwd - back)', '5', '%123456'):
        lines += ['ld r5,#|SEG %s|' % a, 'ld r5,#|OFFSET %s|' % a, 'ld r5,#|%s|' % a, 'ldb rl5,#|SEG %s|' % a,
                  'ldb rl5,#|OFFSET %s|' % a, 'ld r5,#OFFSET %s' % a, 'ldb rl5,#OFFSET %s' % a, 'ldl rr4,#|%s|' % a,
                  'ld r5,|%s|(r3)' % a, 'wval OFFSET %s' % a, 'bval SEG %s' % a]
    yield ('expr_segshort_ss', {'t.s': expr_module(lines, '$SEGMENTED\n')}, step + P5398_FIX)



# group 4b: the expressions pass 1 evaluates itself (longmath.p, expr.p: execop, topisrel, samesect): CONSTANT, the size
# of an array, with every operator and operand of group 4; data labels of the module (dA dB, before and after)
# in differences and sums; the constants used in operands, so their values reach the object
def p1_module(consts, decls, body):
    return ('t MODULE\n%sCONSTANT\n%s%sGLOBAL\n%stproc PROCEDURE\nENTRY\nback:\n%s\nfwd:\n  ret\nEND tproc\n'
            'GLOBAL\n  dZ WORD\nEND t\n') % (
        EHEAD, ''.join('  %s\n' % c for c in consts), 'GLOBAL\n  dA WORD\n  dB ARRAY [3 WORD]\n',
        ''.join('  %s\n' % d for d in decls), '\n'.join('  ' + l for l in body))


P1OPND = [o for o in EOPND if o not in ('back', 'fwd')] + ['dA', 'dB', 'dZ', 'SIZEOF dB']


def p1_cases():
    step = 'step: as -u -l -o t.o t.s\n'
    for k, op in enumerate(EOPS):
        pairs = [(a, b) for a in P1OPND for b in P1OPND if opnd_ok(op, b)]
        consts = ['c%03d := %s %s %s' % (n, a, op, b) for n, (a, b) in enumerate(pairs)]
        body = ['ldl rr4,#c%03d' % n for n in range(len(pairs))]
        yield ('p1_const_op%02d' % k, {'t.s': p1_module(consts, [], body)}, step)
        decls = ['a%03d ARRAY [%s %s %s BYTE]' % (n, a, op, b) for n, (a, b) in enumerate(pairs)]
        body = ['ld r5,#SIZEOF a%03d' % n for n in range(len(pairs))]
        yield ('p1_size_op%02d' % k, {'t.s': p1_module([], decls, body)}, step)
    consts = ['u%03d := %s%s' % (n, u, a) for n, (u, a) in
              enumerate((u, a) for u in ('-', '+', 'LNOT ', '- -', 'LNOT LNOT ') for a in P1OPND)]
    consts += ['p%03d := 7 %s 3 %s 2' % (n, o1, o2) for n, (o1, o2) in enumerate((x, y) for x in EOPS for y in EOPS)]
    consts += ['q%03d := (7 %s 3) %s 2' % (n, o1, o2) for n, (o1, o2) in enumerate((x, y) for x in EOPS for y in EOPS)]
    body = ['ldl rr4,#%s' % c.split()[0] for c in consts]
    yield ('p1_const_unary_prec', {'t.s': p1_module(consts, [], body)}, step)
    body = []	# $IF takes one name or constant (condval, direct.p): every operand, and one expression
    for a in P1OPND + ['1 + 1', 'c000']:
        body += ['$IF %s $THEN' % a, 'nop', '$ELSE', 'ld r0,r0', '$FI']
    yield ('p1_if_operands', {'t.s': p1_module(['c000 := 0'], [], body)}, step)
    # compound operands: a symbol not yet placed (type 2 on the stack of expr.p), a symbol plus or minus a constant
    # (type 1: topisnumx), a constant (type 0), on either side of every operator; in CONSTANT (dY dZ are placed later)
    # and in operands (fwd, fwd2 after the code)
    forms = ['dZ', 'dY', '(dZ + 2)', '(2 + dY)', '(dZ - 2)', '(dZ - dY)', '(dY + 2 - dZ)', '3', 'xdat', '(xdat + 1)', 'dA',
             '(dA + 2)']
    for k, op in enumerate(EOPS):
        if op in ('SHL', 'SHR'):
            pairs = [(a, b) for a in forms for b in ('1', '5')]
        else:
            pairs = [(a, b) for a in forms for b in forms]
        consts = ['x%03d := %s %s %s' % (n, a, op, b) for n, (a, b) in enumerate(pairs)]
        body = ['ldl rr4,#x%03d' % n for n in range(len(pairs))]
        src = p1_module(consts, [], body).replace('GLOBAL\n  dZ WORD\n', 'GLOBAL\n  dY WORD\n  dZ WORD\n')
        yield ('p1_fwd_const_op%02d' % k, {'t.s': src}, step)
        codeforms = [f.replace('dZ', 'fwd').replace('dY', 'fwd2').replace('dA', 'back') for f in forms]
        cpairs = [(a, b) for a in codeforms for b in (codeforms if op not in ('SHL', 'SHR') else ('1', '5'))]
        body = ['ld r5,#(%s %s %s)' % (a, op, b) for a, b in cpairs] + ['fwd2: nop']
        yield ('p1_fwd_code_op%02d' % k, {'t.s': expr_module(body)}, step)
    # SIZEOF with selectors (typeof, recur.p): fields, indexes, nested, over variables, type names and arrays of
    # records, in CONSTANT, in operands, in array sizes
    tdecl = ('TYPE\n  TIN RECORD [fp fq BYTE fr WORD fs LONG]\n  TOUT RECORD [h BYTE i TIN j ARRAY [3 TIN] k ARRAY [2 3 WORD]]\n'
             '  TAR ARRAY [4 TOUT]\n  TAW ARRAY [5 WORD]\n')
    vdecl = ['vo TOUT', 'va TAR', 'vw TAW', 'vr ARRAY [3 TOUT]', 'vin TIN', 'vm ARRAY [2 4 LONG]']
    sels = ['vo', 'vo.h', 'vo.i', 'vo.i.fs', 'vo.j', 'vo.j[1]', 'vo.j[1].fr', 'vo.k', 'vo.k[1]', 'vo.k[1][2]', 'vo.k[1 2]',
            'va', 'va[2]', 'va[2].i', 'va[2].j[0].fq', 'vw', 'vw[3]', 'vr[1].k[0]', 'vin.fs', 'vm', 'vm[1]', 'vm[1 3]',
            'TOUT', 'TOUT.i', 'TOUT.j[1]', 'TOUT.k[0]', 'TAR', 'TAR[1]', 'TAR[1].j', 'TIN.fs', 'TAW[2]', 'REC', 'REC.l',
            'vo.zz', 'vw.a', 'vin[1]', 'vo.j[1][2]']
    consts = ['z%02d := SIZEOF %s' % (n, x) for n, x in enumerate(sels)]
    body = ['ldl rr4,#z%02d' % n for n in range(len(sels))] + ['ld r5,#SIZEOF %s' % x for x in sels]
    decls = vdecl + ['sz%02d ARRAY [SIZEOF %s BYTE]' % (n, x) for n, x in enumerate(sels)]
    # the variables first, then the constants and the arrays that use them
    src = ('t MODULE\n%s%sGLOBAL\n%sCONSTANT\n%sGLOBAL\n%stproc PROCEDURE\nENTRY\n%s\n  ret\nEND tproc\nEND t\n' % (
        EHEAD, tdecl, ''.join('  %s\n' % d for d in vdecl), ''.join('  %s\n' % c for c in consts),
        ''.join('  %s\n' % d for d in decls[len(vdecl):]), '\n'.join('  ' + l for l in body)))
    yield ('p1_sizeof_sel', {'t.s': src}, step)
    # label arithmetic: the same section, other sections, externals
    consts = ['l%02d := %s' % (n, e) for n, e in enumerate(
        ['dB - dA', 'dA - dB', 'dZ - dA', 'dA + 2', 'dB - 2', 'dA - xdat', 'xdat - dA', 'xdat - xdat', 'dA + dB',
         'dA * 2', 'dA - other', 'other - dA', 'dZ - dB + 1', '(dB - dA) * 3', 'dA = dA', 'dA < dB', 'SIZEOF dB - 2'])]
    body = ['ldl rr4,#%s' % c.split()[0] for c in consts] + ['ld r5,%s' % c.split()[0] for c in consts]
    yield ('p1_labels', {'t.s': p1_module(consts, [], body)}, step)
    body = []
    for e in ('fwd - back', 'back - fwd', 'dA - back', 'fwd', 'back', 'dB - dA', 'dZ - dA', 'xdat'):
        body += ['$IF %s $THEN' % e, 'nop', '$ELSE', 'ld r0,r0', '$FI', 'ld r5,#%s' % e]
    yield ('p1_labels_code', {'t.s': p1_module([], [], body)}, step)
    # many open jumps in one section: pass 1 decides the jumps (jumpopt) when a section has more than %AF of them
    for n in (170, 176, 200, 400):
        body = ['jp lab%03d' % k for k in range(n)] + ['nop'] + ['lab%03d: nop' % k for k in range(n)]
        yield ('p1_jumps_%d' % n, {'t.s': expr_module(body)}, step)
        body = ['jr lab%03d' % k for k in range(n)] + ['lab%03d: nop' % k for k in range(n)]
        yield ('p1_jumps_jr_%d' % n, {'t.s': expr_module(body)}, step)
        body = ['lab%03d: nop' % k for k in range(n)] + ['jp lab%03d' % k for k in range(n)]
        yield ('p1_jumps_back_%d' % n, {'t.s': expr_module(body)}, step)
        body = ['lab%03d: jp lab%03d' % (k, n - 1 - k) for k in range(n)]
        yield ('p1_jumps_cross_%d' % n, {'t.s': expr_module(body)}, step)
    # the same for JPR and CALLR, the instructions pass 1 sizes (jpr.p: jumpopt, relax, recheck, growall, jmpcond):
    # conditions, offsets (label+k), distances that force the long form for some (filler of n words between), targets
    # backward, forward, in another procedure, external, undefined; segmented and not
    ccs = ['', 'eq,', 'nz,', 'ult,', 'ov,', 'ge,']
    for seg in ('ns', 'ss'):
        head = '$SEGMENTED\n' if seg == 'ss' else ''
        for n in (176, 300):
            body = []
            for k in range(n):
                body.append('jpr %sjl%03d' % (ccs[k % len(ccs)], k))
                if k % 7 == 0:
                    body.append('callr jl%03d' % ((k * 3) % n))
                if k % 11 == 0:
                    body += ['nop'] * (k % 5 * 13)
            body += ['jl%03d: nop' % k for k in range(n)]
            yield ('p1_jpr_%s_%d' % (seg, n), {'t.s': expr_module(body, head)}, step)
            body = ['jl%03d: nop' % k for k in range(n)]
            for k in range(n):
                body += ['jpr %sjl%03d%s' % (ccs[k % len(ccs)], k, ('', '+2', '-4', '+6')[k % 4])] + ['nop'] * (k % 3)
            yield ('p1_jpr_back_%s_%d' % (seg, n), {'t.s': expr_module(body, head)}, step)
            body = []
            for k in range(n):	# mixed: near and far, other procedures, externals, undefined names, offsets
                t = ('jl%03d' % ((k * 7) % n), 'xdat', 'tproc', 'jl%03d+2' % k, 'back', 'fwd', 'nolab')[k % 7]
                body += ['jl%03d: jpr %s%s' % (k, ccs[k % len(ccs)], t)] + ['nop'] * ((k * 37) % 60)
                if k % 13 == 0:
                    body.append('callr %s' % t)
            yield ('p1_jpr_mix_%s_%d' % (seg, n), {'t.s': expr_module(body, head)}, step)
    # jumpopt runs when the next procedure starts (procdef, declare.p) and the section holds more than %AF jumps: a
    # module of several procedures, the jumps of the first ones to their own labels, to later procedures and back;
    # filler that pushes some beyond the short form; sections switched between them
    for seg in ('ns', 'ss'):
        head = '$SEGMENTED\n' if seg == 'ss' else ''
        for n, fill in ((180, 0), (180, 40), (300, 23)):	# 400 jumps: the table finds room or not by the layout
            procs = []
            for p in range(4):
                body = []
                for k in range(n // 4 if p else n):
                    t = ('q%d_%03d' % (p, k), 'q%d_%03d' % ((p + 1) % 4, k % 20), 'pr%d' % ((p + 2) % 4), 'xdat',
                         'q%d_%03d+4' % (p, k))[k % 5]
                    body.append('jpr %s%s' % (('', 'nz,', 'ult,')[k % 3], t) if k % 9 else 'callr %s' % t)
                    body += ['nop'] * ((k * fill) % 97 if fill else 0)
                body += ['q%d_%03d: nop' % (p, k) for k in range(n)]
                sect = '$SECTION sec%d\n' % (p % 2) if p >= 2 else ''
                procs.append('%spr%d PROCEDURE\nENTRY\n%s\n  ret\nEND pr%d\n' % (
                    sect, p, '\n'.join('  ' + l for l in body), p))
            src = 't MODULE\n%s%sGLOBAL\n%sEND t\n' % (head, EHEAD, ''.join(procs))
            yield ('p1_jpr_procs_%s_%d_%d' % (seg, n, fill), {'t.s': src}, step)


# group 4c: the EPU (as -f): every F mnemonic of the permanent names (pst.s) with every operand form: F and FF registers,
# word, long and byte registers, indirect, immediate, address, indexed, based, the names of the control registers,
# the flag groups, the exception flags (one and several), the rounding modes, DBL and SGL, FLAGS; the F conditions in
# JP, JR, RET, TCC, CALL, CALR and IF; each mnemonic in a block of its own (the listing shows each line's code
# or error), segmented and not, and once without -f
EPUMN = ['fabs', 'fabsd', 'fabss', 'fadd', 'faddd', 'fadds', 'fclr', 'fcp', 'fcpd', 'fcps', 'fcpx', 'fcpxd', 'fcpxs',
         'fcpf', 'fcpfx', 'fcpz', 'fcpzx', 'fdiv', 'fdivd', 'fdivs', 'fexm', 'fint', 'fintd', 'fints', 'fld', 'fldd',
         'flds', 'fldbcd', 'fldctl', 'fldctlb', 'fldil', 'fldiq', 'fldtl', 'fldtq', 'fmul', 'fmuld', 'fmuls', 'fneg',
         'fnegd', 'fnegs', 'fnorm', 'fnormd', 'fnorms', 'fremstep', 'fresflg', 'frestrap', 'fsetflg', 'fsetmode',
         'fsettrap', 'fsub', 'fsubd', 'fsubs', 'fsqr', 'fsqrd', 'fsqrs']
EPUOPND = ['f0', 'f7', 'ff0', 'ff6', 'r4', 'rr4', 'rh4', 'rq4', '@r4', '@rr4', '#%4120', '#%41200000', '#2', 'other', 'other(r4)',
           'r4(#2)', 'r4(r5)', '|other|']
EPUNAMES = ['scon', 'pc1', 'pc2', 'traps', 'fflags', 'user', 'fop1', 'fop2', 'ouflg', 'invflg', 'intflg', 'sysflg',
            'cmpflg', 'inv', 'fov', 'un', 'dz', 'inx', 'de', 'nan', 'ix', 'inv fov', 'un dz inx de nan ix', 'rn', 'rz',
            'rp', 'rm', 'aff', 'proj', 'rn aff', 'dbl', 'sgl', 'flags']
FCC = ['feq', 'fneu', 'flt', 'fle', 'fgt', 'fge', 'flu', 'fleu', 'fgu', 'fgeu', 'ford', 'fun']


def epu_lines(mn):
    lines = [mn]
    for a in EPUOPND + EPUNAMES:
        lines.append('%s %s' % (mn, a))
    for a in EPUOPND[:4] + ['r4', '@r4']:
        for b in EPUOPND + EPUNAMES:
            lines.append('%s %s,%s' % (mn, a, b))
    for a in EPUNAMES + ['other', '#2', 'rr4', 'rh4', 'other(r4)', 'r4(#2)', 'r4(r5)']:
        for b in ('f0', 'r4', '@r4'):
            lines.append('%s %s,%s' % (mn, a, b))
    lines += ['%s f0,f1,f2' % mn, '%s f0,@r4,#2' % mn, '%s f0,r4,#4' % mn, '%s @r4,f0,#2' % mn]
    return lines


def epu_cases():
    step = 'step: as -u -f -l -o t.o t.s\n'
    for seg in ('ns', 'ss'):
        head = '$SEGMENTED\n' if seg == 'ss' else ''
        for mn in EPUMN:
            yield ('epu_%s_%s' % (seg, mn), {'t.s': expr_module(epu_lines(mn), head)}, step)
        body = []
        for c in FCC + ['FEQ', 'nz']:
            body += ['jp %s,back' % c, 'jr %s,back' % c, 'ret %s' % c, 'tcc %s,r4' % c, 'IF %s THEN' % c, 'nop', 'FI',
                     'call %s,back' % c, 'calr %s,back' % c, 'jp %s,@r4' % c]
        yield ('epu_%s_fcc' % seg, {'t.s': expr_module(body, head)}, step)
    yield ('epu_nof', {'t.s': expr_module(epu_lines('fadd') + ['jp feq,back'])}, 'step: as -u -l -o t.o t.s\n')


# group 5: structured statements and directives. IF with every condition, with and without ELSE; the select IF reg
# CASE .. with byte, word and long registers and many and repeated values; DO with EXIT and REPEAT, FROM a label of an
# outer loop; nesting to depth 60; the mistakes (a missing FI or OD, EXIT outside a loop, an unknown label); every
# directive ($ABS, $REL, $SECTION, $SDEFAULT, $IF/$THEN/$ELSE/$FI, $LISTON/$LISTOFF, $PAGE, $EVEN, $CODE, $DATA, $BEX, $TTY,
# $SEGMENTED, $NONSEGMENTED) in code and data; BVAL, WVAL, LVAL; numbered labels ($1).
def stmt_cases():
    step = 'step: as -u -l -o t.o t.s\n'
    for seg in ('ns', 'ss'):
        head = '$SEGMENTED\n' if seg != 'ns' else ''
        for nm, ccs in (('ifcc', [c for c in CC if c not in ('f', 't')]), ('ifcc_ft', ['f', 't'])):
            body = []
            for c in ccs:
                body += ['IF %s THEN' % c, '  inc r3', 'FI', 'IF %s THEN' % c, '  inc r3', 'ELSE', '  dec r3', 'FI']
            yield ('stmt_%s_%s' % (seg, nm), {'t.s': module('t', body, head=head)}, step)
        for reg in ('rl5', 'r5', 'rr4', 'rh5', '@r5', 'r15'):
            for n in (1, 2, 8, 40, 130):
                body = ['IF %s' % reg] + sum([['CASE %d THEN' % k, '  inc r3,#%d' % (k % 16 + 1)] for k in range(n)], []) + \
                    ['CASE 1000 2000 %FFFF THEN', '  nop', 'CASE K K+1 THEN', '  nop', 'ELSE', '  dec r3', 'FI']
                yield ('stmt_%s_case_%s_%d' % (seg, reg.replace('@', 'i'), n),
                       {'t.s': module('t', body, head=head + 'CONSTANT\nK := 7\n')}, step)
        body = ['IF r5', 'CASE 1 THEN', 'CASE 1 THEN', '  nop', 'FI', 'IF r5', 'ELSE', '  nop', 'FI', 'IF rl5', 'CASE 300 THEN',
                'FI', 'IF r5', 'CASE ext THEN', 'FI', 'IF r5', 'CASE fwdlab THEN', 'FI', 'fwdlab:']
        yield ('stmt_%s_case_odd' % seg, {'t.s': module('t', body, head=head)}, step)
        body = ['outer: DO', '  inner: DO', '    IF z THEN EXIT FROM outer FI', '    IF c THEN REPEAT FROM outer FI',
                '    IF nc THEN EXIT FI', '    IF ov THEN REPEAT FI', '    EXIT FROM inner', '    REPEAT FROM inner', '  OD',
                '  EXIT', 'OD', 'DO', 'OD', 'DO', '  EXIT', 'OD', 'DO', '  REPEAT', 'OD']
        yield ('stmt_%s_do' % seg, {'t.s': module('t', body, head=head)}, step)
        for depth in (5, 20, 40, 60):
            body = ['IF z THEN'] * depth + ['nop'] + ['FI'] * depth
            yield ('stmt_%s_nestif_%d' % (seg, depth), {'t.s': module('t', body, head=head)}, step)
            body = ['DO'] * depth + ['EXIT'] + ['OD'] * depth
            yield ('stmt_%s_nestdo_%d' % (seg, depth), {'t.s': module('t', body, head=head)}, step)
            body = sum([['l%d: DO' % k] for k in range(depth)], []) + ['EXIT FROM l0', 'REPEAT FROM l%d' % (depth // 2)] + \
                ['OD'] * depth
            yield ('stmt_%s_nestfrom_%d' % (seg, depth), {'t.s': module('t', body, head=head)}, step)
            body = sum([['IF r%d' % (k % 14 + 1), 'CASE %d THEN' % k] for k in range(depth)], []) + ['nop'] + ['FI'] * depth
            yield ('stmt_%s_nestcase_%d' % (seg, depth), {'t.s': module('t', body, head=head)}, step)
    bad = {
        'nofi': ['IF z THEN', 'nop'], 'nood': ['DO', 'nop'], 'extrafi': ['nop', 'FI'], 'extraod': ['OD'],
        'exitout': ['EXIT'], 'repeatout': ['REPEAT'], 'fromunknown': ['DO', 'EXIT FROM nolab', 'OD'],
        'fromnotloop': ['lab:', 'DO', 'EXIT FROM lab', 'OD'], 'elsetwice': ['IF z THEN', 'ELSE', 'ELSE', 'FI'],
        'casenoif': ['CASE 1 THEN', 'nop'], 'thennoif': ['THEN'], 'ifnothen': ['IF z', 'nop', 'FI'],
        'ifbadcc': ['IF q THEN', 'FI'], 'odfi': ['DO', 'IF z THEN', 'OD', 'FI'],
    }
    for name, body in sorted(bad.items()):
        yield ('stmt_bad_%s' % name, {'t.s': module('t', body)}, step)
    # directives
    dirs = {
        'abs': ['$ABS', 'nop', '$ABS %100', 'nop', '$REL', 'nop', '$REL %20', 'nop', '$ABS K', 'nop', '$REL'],
        'section': ['$SECTION s1', 'nop', '$SECTION s2', 'nop', '$SECTION s1', 'nop', '$SDEFAULT', 'nop'],
        'cond': ['$IF 1 $THEN', 'nop', '$ELSE', 'inc r3', '$FI', '$IF 0 $THEN', 'nop', '$ELSE', 'inc r3', '$FI',
                 '$IF K = 7 $THEN', '$IF K > 8 $THEN', 'nop', '$FI', '$FI', '$IF 0 $THEN', '$IF 1 $THEN', 'nop', '$ELSE',
                 'nop', '$FI', '$FI'],
        'list': ['$LISTOFF', 'nop', 'nop', '$LISTON', 'nop', '$PAGE', 'nop', '$TTY', 'nop', '$BEX', 'nop'],
        'even': ['bval 1', '$EVEN', 'nop', 'bval 1', 'bval 2', '$EVEN', 'nop'],
        'codedata': ['$DATA', 'nop', '$CODE', 'nop'],
        'segswitch': ['$SEGMENTED', 'ld r5,ext', 'call ext', '$NONSEGMENTED', 'ld r5,ext', 'call ext'],
        'vals': ['bval 1', 'bval %FF', 'bval -1', 'bval 256', 'wval 1', 'wval %FFFF', 'wval -1', 'wval %10000', 'lval 1',
                 'lval %FFFFFFFF', 'lval -1', 'bval K', 'wval ext', 'lval ext', 'wval fwd', 'lval fwd', 'bval fwd', 'fwd:'],
        'numlabels': ['$1:', 'jr $2', '$2:', 'jr $1', 'DO', '$3: nop', 'OD'],
        'condbad': ['$IF 1 $THEN', 'nop', '$ELSE', '$ELSE', '$FI', '$FI', '$THEN', '$IF ext $THEN', '$FI'],
        'unknown': ['$FOO', '$', '$ABS ext', '$SECTION', '$REL fwd', 'fwd:'],
    }
    for name, body in sorted(dirs.items()):
        yield ('dir_%s' % name, {'t.s': module('t', body, head='CONSTANT\nK := 7\nEXTERNAL\next WORD\n')}, step)
    # directives outside a procedure: around declarations
    src = ('t MODULE\n$SECTION d1\nGLOBAL\n  a WORD := 1\n$ABS %200\n  b WORD := 2\n$REL\n$SDEFAULT\n  c WORD := 3\n'
           '$IF 0 $THEN\n  d WORD\n$ELSE\n  e WORD\n$FI\n$EVEN\n  f BYTE\n$LISTOFF\n  g BYTE\n$LISTON\n  h WORD\n'
           'tproc PROCEDURE\nENTRY\n  ld r5,a\n  ld r5,b\n  ld r5,e\n  ret\nEND tproc\nEND t\n')
    yield ('dir_data', {'t.s': src}, step)



# group 6: the options. Every generated case again with -z (zobj by /lib/asz2); the options one by one and together on
# a small module and on its errors: -l (t.l), -p (the listing on stdout), -f (EPU instructions), -u, -o; without -o as
# calls the loader (a.out, t.out with -z); unknown options, no file, a missing or unreadable file, names of every length
# (the listing name is the source name with .l), a source without .s, two sources.
SMALL = module('t', ['ld r5,#1', 'call ext', 'ld r5,dat', 'ret'], head='EXTERNAL\next PROCEDURE\nGLOBAL\n  dat WORD := 5\n')
SMALLERR = module('t', ['ld r5,#1', 'call undef', 'ld r99,dat', 'ret'], head='GLOBAL\n  dat WORD := 5\n')
EPU = module('t', ['fadd f0,f1', 'fld f2,@r3', 'fldctl fflags,r4', 'fcp f0,f1', 'fsqr f1,f2', 'ret'])


def opt_cases():
    for name, files, text in OPTS:
        yield name, files, text


OPTS = []
for _o in ('', '-u', '-l', '-p', '-f', '-z', '-u -l', '-u -p', '-u -l -p', '-u -z -l', '-u -z -p', '-u -f -l', '-l -u',
           '-ul', '-u -u', '-x', '-o', '-u -o x.o', '-u -z -o x.o',
           # the other options of cmdline.p (options): -j, -v (the version line), -^ (trace), -@, -i (the intermediate
           # file), -r, -d TITLE (the title of the listing, 19 characters at most), upper case, with -z and -l
           '-u -j', '-u -v', '-u -^', '-u -@', '-u -i', '-u -r', '-u -i -r -l', '-u -z -i', '-u -z -r', '-u -z -^',
           '-u -z -@ -l', '-u -@ -l', '-u -@ -p', '-u -^ -l', '-u -v -z', '-U -L', '-u -d T -l', '-u -d Title -l',
           '-u -d ' + 'T' * 19 + ' -l', '-u -d ' + 'T' * 20 + ' -l', '-u -d -l', '-u -dX -l', '-u -z -d Title -l',
           '-u -d Title -p'):
    _n = _o.replace('-', '').replace('^', 'caret').replace('@', 'at').replace(' ', '_') or 'none'
    for _src, _sn in ((SMALL, 'ok'), (SMALLERR, 'err'), (EPU, 'epu')):
        _step = 'step: as %s t.s\n' % _o if '-o' in _o else 'step: as %s -o t.o t.s\n' % _o
        OPTS.append(('opt_%s_%s' % (_n, _sn), {'t.s': _src}, _step))
    OPTS.append(('opt_%s_ld' % _n, {'t.s': SMALL.replace('call ext', 'nop')},
                 'step: as %s t.s\n' % _o.replace('-o', '').replace('x.o', '')))
OPTS += [
    ('opt_nofile', {'t.s': SMALL}, 'step: as\n'),
    ('opt_nofile_u', {'t.s': SMALL}, 'step: as -u\n'),
    ('opt_missing', {'t.s': SMALL}, 'step: as -u -o t.o nosuch.s\n'),
    ('opt_unreadable', {'t.s': SMALL}, 'host: chmod 0 t.s\nstep: as -u -o t.o t.s\nhost: chmod 644 t.s\n'),
    ('opt_nosuffix', {'t': SMALL}, 'step: as -u -l -o t.o t\n'),
    ('opt_othersuffix', {'t.x': SMALL}, 'step: as -u -l -o t.o t.x\n'),
    ('opt_two', {'t.s': SMALL, 'u.s': SMALL.replace('t MODULE', 'u MODULE').replace('END t', 'END u')},
     'step: as -u -o t.o t.s u.s\n'),
    # not here: a directory as the source: as reads its entries, whose inode numbers come from the host, so its
    # errors and object differ from run to run
    ('opt_outdir', {'t.s': SMALL}, 'host: mkdir o.o\nstep: as -u -o o.o t.s\n'),
    ('opt_empty', {'t.s': ''}, 'step: as -u -l -o t.o t.s\n'),
    ('opt_nomodule', {'t.s': 'nop\n'}, 'step: as -u -l -o t.o t.s\n'),
]
# the files as a user (machine: user 100 10, the kernel's permission rules): a directory without write permission for
# the object and the listing, an object or listing that cannot be written, a directory that does not exist; the forms of
# a source file: CR LF, no last line end, a NUL, bytes above %7F, tabs and form feeds, a line of 300 characters, only
# blank lines, only a comment
_U = 'machine: user 100 10\n'
_LL2 = SMALL.replace('ld r5,#1', 'ld r5,#' + '+'.join(['1'] * 150), 1)
OPTS += [
    ('io_rodir', {'t.s': SMALL}, _U + 'host: mkdir ro\nhost: cp t.s ro/t.s\nhost: chmod 555 ro\n'
     'step: as -u -l -o ro/t.o ro/t.s\nhost: chmod 755 ro\n'),
    ('io_rodir_z', {'t.s': SMALL}, _U + 'host: mkdir ro\nhost: cp t.s ro/t.s\nhost: chmod 555 ro\n'
     'step: as -u -z -o ro/t.o ro/t.s\nhost: chmod 755 ro\n'),
    ('io_rodir_obj', {'t.s': SMALL}, _U + 'host: mkdir ro\nhost: chmod 555 ro\nstep: as -u -o ro/t.o t.s\n'
     'host: chmod 755 ro\n'),
    ('io_rodir_lst', {'t.s': SMALL}, _U + 'host: mkdir ro\nhost: cp t.s ro/t.s\nhost: chmod 555 ro\n'
     'step: as -u -l -o t.o ro/t.s\nhost: chmod 755 ro\n'),
    ('io_rodir_lst_p', {'t.s': SMALL}, _U + 'host: mkdir ro\nhost: cp t.s ro/t.s\nhost: chmod 555 ro\n'
     'step: as -u -p -o t.o ro/t.s\nhost: chmod 755 ro\n'),
    ('io_nodir_obj', {'t.s': SMALL}, 'step: as -u -o nodir/t.o t.s\n'),
    ('io_nodir_obj_z', {'t.s': SMALL}, 'step: as -u -z -o nodir/t.o t.s\n'),
    ('io_roobj', {'t.s': SMALL}, _U + 'host: cp t.s t.o\nhost: chmod 444 t.o\nstep: as -u -o t.o t.s\n'),
    ('io_roobj_z', {'t.s': SMALL}, _U + 'host: cp t.s t.o\nhost: chmod 444 t.o\nstep: as -u -z -o t.o t.s\n'),
    ('io_rolst', {'t.s': SMALL}, _U + 'host: cp t.s t.l\nhost: chmod 444 t.l\nstep: as -u -l -o t.o t.s\n'),
    ('io_user_ok', {'t.s': SMALL}, _U + 'step: as -u -l -o t.o t.s\n'),
    ('src_crlf', {'t.s': SMALL.replace('\n', '\r\n')}, 'step: as -u -l -o t.o t.s\n'),
    ('src_noeol', {'t.s': SMALL.rstrip('\n')}, 'step: as -u -l -o t.o t.s\n'),
    ('src_nul', {'t.s': SMALL.replace('ld r5,#1', 'ld r5,\x00#1', 1)}, 'step: as -u -l -o t.o t.s\n'),
    ('src_high', {'t.s': SMALL.replace('ld r5,#1', 'ld r5,#1 ! \xe4\xf6\xfc !', 1)}, 'step: as -u -l -o t.o t.s\n'),
    ('src_highname', {'t.s': SMALL.replace('ld r5,#1', 'ld r5,#\xe4', 1)}, 'step: as -u -l -o t.o t.s\n'),
    ('src_tabs', {'t.s': SMALL.replace(' ', '\t').replace('ld\tr5,#1', '\x0cld r5,#1\t', 1)}, 'step: as -u -l -o t.o t.s\n'),
    ('src_longline', {'t.s': SMALL.replace('ld r5,#1', 'ld r5,#1 ' + '!' + 'x' * 300 + '!', 1)}, 'step: as -u -l -o t.o t.s\n'),
    ('src_longline2', {'t.s': _LL2}, 'step: as -u -l -o t.o t.s\n' + ec_fixed(_LL2)),
    ('src_blank', {'t.s': '\n\n   \n\t\n'}, 'step: as -u -l -o t.o t.s\n'),
    ('src_comment', {'t.s': '! only a comment !\n'}, 'step: as -u -l -o t.o t.s\n'),
]
# the overlay loader (dsasov.c): the files of pass 2 missing, of another format, too short (in the layer of the case,
# the tree stays as it is)
# (3.5.16: the original names the code file also for an error of the data file; the shipped build the data file)
for _z, _c, _d in (('', '/lib/as2', '/lib/as2d'), ('_z', '/lib/asz2', '/lib/asz2d')):
    _st = 'step: as -u%s -o t.o t.s\n' % (' -z' if _z else '')
    _df = "fixed: output 'Overlay file: %s\\n' 'Overlay file: %s\\n'\n" % (_c, _d)
    OPTS += [
        ('ovl_nodata' + _z, {'t.s': SMALL}, 'step: /bin/rm %s\n%s%s' % (_d, _st, _df)),
        ('ovl_nocode' + _z, {'t.s': SMALL}, 'step: /bin/rm %s\n%s' % (_c, _st)),
        ('ovl_baddata' + _z, {'t.s': SMALL}, 'step: /bin/cp /bin/as %s\n%s%s' % (_d, _st, _df)),
        ('ovl_shortdata' + _z, {'t.s': SMALL}, 'step: /bin/cp t.s %s\n%s%s' % (_d, _st, _df)),
        ('ovl_emptydata' + _z, {'t.s': SMALL}, 'step: /bin/cp /dev/null %s\n%s%s' % (_d, _st, _df)),
        ('ovl_badcode' + _z, {'t.s': SMALL}, 'step: /bin/cp t.s %s\n%s' % (_c, _st)),
        ('ovl_otherdata' + _z, {'t.s': SMALL}, 'step: /bin/cp /usr/lib/plzcg2 %s\n%s%s' % (_d, _st, _df)),	# E705, another program
    ]
# a word of more than 68 characters in a command line error (cmdline.p, error: 69 bytes from a buffer of 68, the 69th
# is the CR of the next message; 3.5.11): the shipped build writes 68, one line end less before "Assembler abort"
_CL = "fixed: output '\\n\\nAssembler abort' '\\nAssembler abort'\n"
OPTS += [
    ('opt_longoption', {'t.s': SMALL}, 'step: as -u -' + 'q' * 80 + ' t.s\n' + _CL),
    ('opt_longsource', {'t.s': SMALL}, 'step: as -u -o t.o ' + 'a' * 80 + '.s\n' + _CL),
    ('opt_option68', {'t.s': SMALL}, 'step: as -u -' + 'q' * 67 + ' t.s\n'),
    ('opt_option69', {'t.s': SMALL}, 'step: as -u -' + 'q' * 68 + ' t.s\n' + _CL),
]
for _k in range(1, 16):
    _f = ('n' * _k) + '.s'
    OPTS.append(('opt_name%02d' % _k, {_f: SMALL}, 'step: as -u -l -o t.o %s\n' % _f))
    OPTS.append(('opt_name%02d_z' % _k, {_f: SMALL}, 'step: as -u -z -o t.o %s\n' % _f))


def zvariants(gen):
    """every case, and again with -z"""
    for name, files, text in gen:
        yield name, files, text
        if 'as -u' in text and '-z' not in text:
            zt = text.replace('as -u', 'as -u -z', 1)
            for a, b in ZFIXED.items():
                zt = zt.replace(a, b)
            yield name + '_z', files, zt



# group 7: errors. A case per suspected cause of every error number of the sources (error, eolerror, saverror of pass 1
# and pass 2), the limits included (a full symbol table, a full hash, long names, strings and lines, deep parentheses).
EHEAD7 = """CONSTANT
  K := 7
TYPE
  REC RECORD [a b BYTE w WORD]
EXTERNAL
  ext WORD
GLOBAL
  wv WORD
  arr ARRAY [4 WORD]
  arr2 ARRAY [2 3 BYTE]
  rec REC
"""


def err_module(body, decls=''):
    return 't MODULE\n%s%sGLOBAL\ntproc PROCEDURE\nENTRY\n%s\n  ret\nEND tproc\nEND t\n' % (
        EHEAD7, decls, '\n'.join('  ' + l for l in body))


ERRS = {
    'badchar': (['ld r5,#1 @@', 'ld r5,#1 `', 'ld r5,#1 {', 'ld r5,#1 \x01', 'ld r5,#1 \x7f', 'ld r5,#1 ~'], ''),
    'radix': (['ld r5,#%(17)10', 'ld r5,#%(2)102', 'ld r5,#%(1)0', 'ld r5,#%(0)0', 'ld r5,#%(16)FF', 'ld r5,#%(8)777',
               'ld r5,#%(36)Z', 'ld r5,#%()1', 'ld r5,#%(2', 'ld r5,#%G'], ''),
    'bignum': (['ldl rr4,#4294967296', 'ldl rr4,#99999999999', 'ldl rr4,#%123456789', 'ld r5,#123456'], ''),
    'strings': (["ld r5,#'%q'", "ld r5,#'%G1'", "ld r5,#'%(300)'", "ld r5,#'abc", "ld r5,#''", "ld r5,#'%%%'",
                 "ld r5,#'%R%L%T%P%Q%%'", "ld r5,#'%41'", "ld r5,#'ABC'"], ''),
    'paren': (['ld r5,#(3+4', 'ld r5,arr(r3', 'ld r5,#((1)', 'ld r5,#)', 'ld r5,arr[1', 'ld r5,arr[', 'ld r5,#arr[]',
               'ld r5,rec.', 'ld r5,rec.zz', 'ld r5,wv[1]', 'ld r5,arr[1 2]', 'ld r5,arr2[1]', 'ld r5,arr2[1 2 3]',
               'ld r5,rec[1]', 'ld r5,arr.a'], ''),
    'sizeof': (['ld r5,#SIZEOF 5', 'ld r5,#SIZEOF wv', 'ld r5,#SIZEOF [', 'ld r5,#SIZEOF ]', 'ld r5,#SIZEOF', 'ld r5,#SIZEOF K',
                'ld r5,#SIZEOF ext'], ''),
    'operand': (['ld r5,#', 'ld r5,', 'ld r5', 'ld r5,@', 'ld r5,@r0', 'ld ,r5', 'ld r5,r6,r7', 'ld r5,#1,', 'ld r5,(r3)',
                 'ld r5,arr(r0)', 'ld r5,r3(#2)', 'ld r5,r3(r4)', 'ld r5,rr3', 'ldl rr3,rr4', 'ld r16,r5', 'ld r5,#K K'], ''),
    'select': (['IF rq0 CASE 1 THEN', 'FI', 'IF rr4', 'CASE 1 THEN', 'FI', 'IF @rr4', 'CASE 1 THEN', 'FI', 'IF #3', 'CASE 1 THEN',
                'FI', 'IF wv', 'CASE 1 THEN', 'FI', 'IF fcw', 'CASE 1 THEN', 'FI'], ''),
    'arraytype': ([], '  a1 ARRAY [4 WORD\n  a2 ARRAY [4 * WORD]\n  a3 ARRAY [* ARRAY [* BYTE]] := [\'ab\']\n'
                      '  a4 RECORD [f ARRAY [* BYTE]] := [\'ab\']\n  a5 ARRAY [0 WORD]\n  a6 ARRAY [-1 WORD]\n'
                      '  a7 ARRAY [ext WORD]\n  a8 ARRAY [4]\n  a9 RECORD [f WORD\n  a10 RECORD []\n'
                      '  a11 ARRAY [* WORD]\n  a12 ARRAY [70000 WORD]\n  a13 ARRAY [2 2 2 2 2 2 2 2 2 BYTE]\n'),
    'constdec': ([], 'CONSTANT\n  c1 := ext\n  c2 := fwdl\n  c3 WORD\n  c4 :=\n  c5 := wv\n  K := 8\n  c6 := c6 + 1\n'),
    'redecl': (['ld r5,wv'], '  wv WORD\n  arr BYTE\nTYPE\n  REC WORD\n  WORD BYTE\nGLOBAL\n  K WORD\n  ext WORD\n'),
    'strinit': ([], "  s1 ARRAY [3 BYTE] := 'abcdef'\n  s2 ARRAY [3 WORD] := 'ab'\n  s3 WORD := 'abc'\n"
                    "  s4 BYTE := 'ab'\n  s5 ARRAY [2 REC] := 'ab'\n  s6 LONG := 'abcde'\n"),
    'procdef': ([], '  p2 PROCEDURE\n  p3 PROCEDURE\n  ENTRY\n  END p4\n  p5 PROCEDURE\n  LOCAL\n  x WORD := 1\n  ENTRY\n'
                    '  END p5\n  tproc PROCEDURE\n  ENTRY\n  END tproc\n'),
    'section': (['$SECTION wv', '$SECTION ext', '$SECTION K', '$SECTION tproc', '$SECTION s1', '$ABS fwdl',
                 '$IF fwdl $THEN', '$FI', '$IF ext $THEN', '$FI', '$IF wv $THEN', '$FI', '$REL ext', 'fwdl:'], ''),
    'datastmt': ([], '  bval 1\n  wval 2\n  lval 3\n'),
    'longtok': (['ld r5,#' + 'a' * 300, 'ld r5,#' + '1' * 300, "ld r5,#'" + 'x' * 300 + "'", 'l' + 'b' * 200 + ':',
                 'ld r5,#' + '+'.join(['1'] * 200), 'ld r5,#' + '(' * 60 + '1' + ')' * 60,
                 'ld r5,#' + '-' * 100 + '1'], ''),
    'endname': (['nop'], ''),
    'nested_ext': (['ld r5,ext[1]', 'ld r5,ext.a', 'ld r5,#SIZEOF ext', 'jp wv', 'call arr', 'jr ext', 'djnz r3,ext',
                    'calr wv', 'ldr r5,ext', 'callr wv'], ''),
    # the errors no other case gives, from the condition at each call in the source (1, 11, 43, 82, 171, 172, 183,
    # 186, 236, 242; 72 below); 33, 71, 180, 181, 229 are not reachable (KNOWLEDGE.md, quirks of /bin/as)
    'adjacent': (["ld r5,wv%", "ld r5,wv'a'", "ld r5,#'ab'x", "ld r5,#'ab'5", "ld r5,#1 ^"], ''),
    'typehead': ([], '  a1 ARRAY 4 WORD\n  a2 ARRAY (4 WORD)\n  r1 RECORD a WORD\n'),
    'typeinit': ([], 'TYPE\n  T1 WORD := 1\n  T2 ARRAY [2 WORD] := [1 2]\nGLOBAL\n'),
    'ifcond': (['$IF REC $THEN', '$FI', '$IF $LISTON $THEN', '$FI', '$IF ARRAY $THEN', '$FI', '$IF r3 $THEN', '$FI',
                '$IF tproc $THEN', '$FI'], ''),
    'segaddr': (['$SEGMENTED', 'ld r5,|ext', 'ld r5,|ext+2', 'ld r5,|ext(r3)', 'ld r5,#|ext', 'ld r5,|ext|(r3)',
                 'ld r5,<<3 5', 'ld r5,<<3>5', 'ld r5,<<3>>5'], ''),
    'sections': ([l for k in range(16) for l in ('$SECTION s%02d' % k, 'nop')], ''),
    # pass 2 (ofilerr, sout.p): code in a section of kind 2 (its name ends in _B) 84; the offset of a short segmented
    # external above %FF 226; 227 (an external above number 4095) is not reachable: the symbol table is full first
    'bsssect': (['$SECTION d_b', 'nop', 'wval 1', 'bval 1', '$SECTION d_B', 'lval 1', 'ld r5,#1'], ''),
    'segshort': (['$SEGMENTED', 'ld r5,|ext+%FF|', 'ld r5,|ext+%100|', 'ld r5,|ext+300|', 'ld r5,|ext+%10000|',
                  'ld r5,|ext-1|', 'ldl rr4,|ext+%100|'], ''),
    'exprdepth': ([], ''.join('CONSTANT\n  c%d := %s\nGLOBAL\n  a%d ARRAY [%s WORD]\n' % (n, '1+(' * n + '1' + ')' * n,
                                                                                    n, '1+(' * n + '1' + ')' * n)
                              for n in (9, 10, 11))),
}


def err_cases():
    step = 'step: as -u -l -o t.o t.s\n'
    for name, (body, decls) in sorted(ERRS.items()):
        yield ('err_%s' % name, {'t.s': err_module(body, decls)}, step + (FIELD_FIX if name == 'paren' else ''))
        for k, line in enumerate(body):	# each line alone: the error it gives without the others
            src = err_module([line], decls)
            fx = ec_fixed(src) if (name, k) == ('longtok', 4) else FIELD_FIX if (name, k) in (('paren', 7), ('paren', 8)) else SEL02_FIX if (name, k) == ('select', 2) else ''
            yield ('err_%s_%02d' % (name, k), {'t.s': src}, step + fx)
    yield ('err_endname_wrong', {'t.s': err_module(['nop']).replace('END tproc', 'END other')}, step)
    yield ('err_endmodule_wrong', {'t.s': err_module(['nop']).replace('END t\n', 'END u\n')}, step)
    yield ('err_noend', {'t.s': err_module(['nop']).replace('END t\n', '')}, step)
    yield ('err_after_end', {'t.s': err_module(['nop']) + 'nop\nx WORD\n'}, step)
    yield ('err_nested_proc', {'t.s': err_module(['q PROCEDURE', 'ENTRY', 'END q'])}, step)
    # SIZEOF of a label or procedure (the postfix %CA, getoperand of pass 2): placed before, later, external, the own
    src = ('t MODULE\nEXTERNAL\nxp PROCEDURE\nGLOBAL\nq1 PROCEDURE\nENTRY\nnop\nnop\nret\nEND q1\ntproc PROCEDURE\nENTRY\n'
           'back: nop\n' + ''.join('%s\n' % l for l in (
               'ld r5,#SIZEOF q1', 'ld r5,#SIZEOF tproc', 'ld r5,#SIZEOF q2', 'ld r5,#SIZEOF back', 'ld r5,#SIZEOF fwd',
               'ld r5,#SIZEOF xp', 'ld r5,#SIZEOF q1+2', 'ldl rr4,#SIZEOF q2', 'wval SIZEOF q1', 'ld r5,SIZEOF q1(r3)'))
           + 'fwd: ret\nEND tproc\nq2 PROCEDURE\nENTRY\nnop\nret\nEND q2\nEND t\n')
    # 3.5.5: the original gives the index of the symbol as the value (0836 of q2, 083B of fwd); the shipped build 0
    fx = ''.join("fixed: file t.l '%s' '0000'\nfixed: file t.o '%s' '\\x00\\x00'\n" % (v, '\\x%s\\x%s' % (v[:2].lower(), v[2:].lower()))
                 for v in ('0836', '083B'))
    yield ('err_sizeof_label', {'t.s': src}, step + fx)
    # the options of $LISTON and $LISTOFF (listctl, direct.p: $TTY the short listing, $BEX): every combination,
    # with code, data, long values, errors and initialised data in each mode; $TTY and $BEX alone
    lo = []
    for d in ('$LISTON $TTY', '$LISTOFF $TTY', '$LISTON $BEX', '$LISTOFF $BEX', '$LISTON $TTY $BEX', '$LISTOFF $BEX $TTY',
              '$LISTON', '$LISTOFF', '$LISTON $TTY $TTY', '$LISTON 5', '$LISTOFF $PAGE', '$TTY', '$BEX'):
        lo += [d, 'ld r5,#1', 'ldl rr4,#%12345678', 'ld r99,#1', 'lval %12345678', 'bval 1', 'wval 2', 'nop']
    yield ('dir_listopts', {'t.s': err_module(lo, '  ia ARRAY [6 WORD] := [1 2 3 4 5 6]\n')}, step)
    yield ('dir_listopts_p', {'t.s': err_module(lo)}, 'step: as -u -p -o t.o t.s\n')
    yield ('dir_listopts_head', {'t.s': err_module(['nop']).replace('t MODULE\n', '$LISTON $TTY\nt MODULE\n', 1)
                                 .replace('GLOBAL\n  wv WORD', 'GLOBAL\n$LISTON $BEX\n  wv WORD := 7', 1)}, step)
    # one initial value for a whole array (initarr, putrep: records of 255 at most, between %13 and %12 beyond):
    # sizes at the bounds, every element type, more dimensions, records; in the listing modes
    decls = ''
    for k, (n, t, v) in enumerate((nt for n in (1, 2, 3, 254, 255, 256, 510, 511, 1000)
                                   for nt in ((n, 'BYTE', '7'), (n, 'WORD', '%1234'), (n, 'LONG', '%12345678')))):
        decls += '  ir%02d ARRAY [%d %s] := %s\n' % (k, n, t, v)
    decls += '  irm1 ARRAY [2 300 BYTE] := 1\n  irm2 ARRAY [3 100 WORD] := 2\n  irr ARRAY [300 REC] := 0\n'
    for mode in ('', '$LISTON $BEX\n', '$LISTON $TTY\n'):
        yield ('init_repeat%s' % ('_' + mode[8:11].lower() if mode else ''),
               {'t.s': err_module(['nop'], mode + decls)}, step)
    # absolute code in a section that has JPR labels (the records %28 %29 of advpc, ifile.p; gettag of pass 2), and
    # fields and indexes of data in other sections and absolute places (%45 with a label of each kind)
    body = ['jpr fw1', 'ld r5,#1', 'fw1: nop', '$ABS %1000', 'jpr fw2', 'ld r5,#2', 'fw2: ld r5,arr[2]', 'ld r5,rec.w',
            'ld r5,ab[1]', 'ld r5,ab.w', 'ld r5,#ab[1]', 'lda r5,rec.w', 'jpr fw1', '$REL', 'jpr fw3', 'ld r5,ab[3]',
            'fw3: nop']
    decls = '$ABS %2000\n  ab ARRAY [4 WORD]\n$REL\n$SECTION sd\n  sv ARRAY [3 REC]\n'
    yield ('abs_jpr', {'t.s': err_module(body + ['ld r5,sv[1].w', 'ld r5,#sv[2].a', 'lda r5,sv[1]'], decls)}, step)
    yield ('abs_jpr_ss', {'t.s': err_module(['$SEGMENTED'] + body + ['ld r5,sv[1].w', 'ld r5,|sv[2].w|'], decls)}, step)
    # blocks: $CODE outside a procedure (a code block of the module, up to $DATA or END), $DATA inside one (data up to
    # $CODE, END or the end of the file), doubled, before MODULE; LOCAL names that hide a global variable, label,
    # procedure or constant (addlocal, declare.p)
    blocks = {
        'modcode': 't MODULE\nGLOBAL\n  wv WORD\n$CODE\nlab1: ld r5,#1\n  jp lab1\n  ld r5,wv\n$SECTION cs\n  nop\n'
                   '$CODE\n  nop\n$DATA\n  w2 WORD := 3\n$CODE\n  ret\n$DATA\nGLOBAL\npp1 PROCEDURE\nENTRY\n  call lab1\n'
                   '  ret\nEND pp1\nEND t\n',
        'modcode_end': 't MODULE\nGLOBAL\n  wv WORD\n$CODE\n  ld r5,#1\nEND t\n',
        'modcode_eof': 't MODULE\nGLOBAL\n  wv WORD\n$CODE\n  ld r5,#1\n',
        'modcode_first': '$CODE\n  nop\nt MODULE\nGLOBAL\n  wv WORD\nEND t\n',
        'modcode_double': 't MODULE\n$CODE\n$CODE\n  nop\n$DATA\n$DATA\nGLOBAL\n  wv WORD\nEND t\n',
        'modcode_dir': 't MODULE\n$CODE\n$LISTON $TTY\n  nop\n$ABS %100\n  nop\n$REL\n$EVEN\n  bval 1\n$EVEN\n  nop\n'
                       '$IF 1 $THEN\n  nop\n$ELSE\n  halt\n$FI\n$DATA\nEND t\n',
        'procdata': 't MODULE\nGLOBAL\npp1 PROCEDURE\nENTRY\n  ld r5,dv\n$DATA\n  dv WORD := 1\n  da ARRAY [3 BYTE] := [1 2 3]\n'
                    '$CODE\n  ld r5,da[1]\n$DATA\n$DATA\n  dw WORD\n$CODE\n  ret\nEND pp1\nEND t\n',
        'procdata_end': 't MODULE\nGLOBAL\npp1 PROCEDURE\nENTRY\n  nop\n$DATA\n  dv WORD := 1\nEND pp1\nEND t\n',
        'procdata_eof': 't MODULE\nGLOBAL\npp1 PROCEDURE\nENTRY\n  nop\n$DATA\n  dv WORD := 1\n',
        'procdata_sect': 't MODULE\nGLOBAL\npp1 PROCEDURE\nENTRY\n  nop\n$DATA\n$SECTION ds_b\n  dv WORD\n$SDEFAULT\n'
                         '  dw WORD := 2\n$CODE\n  ld r5,dv\n  ret\nEND pp1\nEND t\n',
        'shadow': 't MODULE\nCONSTANT\n  kc := 5\nGLOBAL\n  gw WORD\n  ga ARRAY [2 WORD]\nq1 PROCEDURE\nENTRY\n  ret\n'
                  'END q1\npp1 PROCEDURE\nLOCAL\n  gw BYTE\n  q1 WORD\n  ga LONG\n  kc WORD\n  pp1 WORD\nENTRY\n'
                  '  ld r5,gw\n  ld r5,q1\n  ldl rr4,ga\n  ld r5,kc\n  ret\nEND pp1\npp2 PROCEDURE\nENTRY\n  ld r5,gw\n'
                  '  call q1\n  ret\nEND pp2\nEND t\n',
    }
    for k, src in sorted(blocks.items()):
        yield ('block_%s' % k, {'t.s': src}, step)
    # field names in expressions: their offset (kinds %69, %6A of a LOCAL record: evalexpr, expr.p), in CONSTANT,
    # array sizes, $IF, operands, as an index register's displacement; SIZEOF of a field
    src = ('t MODULE\nTYPE\n  TRR RECORD [fa BYTE fb WORD fc LONG fd ARRAY [3 WORD] fe BYTE]\n'
           '  TRN RECORD [na BYTE nb TRR nc WORD]\nGLOBAL\n  rv TRR\n  rn TRN\nCONSTANT\n  c1 := fb\n  c2 := fc + 1\n'
           '  c3 := fc - fb\n  c4 := fe * 2\n  c5 := nc - nb\n  c6 := fd + SIZEOF TRR\nGLOBAL\n  af ARRAY [fc BYTE]\n'
           '  ag ARRAY [fe - fa WORD]\npp1 PROCEDURE\nLOCAL\n  lr RECORD [ga BYTE gb LONG gc WORD]\nENTRY\n'
           + ''.join('  %s\n' % l for l in (
               'ldl rr4,#c1', 'ldl rr4,#c2', 'ldl rr4,#c3', 'ldl rr4,#c4', 'ldl rr4,#c5', 'ldl rr4,#c6',
               'ld r5,#fc', 'ld r5,#gb', 'ld r5,#gc - ga', 'ld r5,fb(r3)', 'ld r5,rv(r3)', 'ld r5,rv.fd[1]',
               'ld r5,#SIZEOF fc', 'ld r5,#SIZEOF af', 'ld r5,#SIZEOF ag', 'ld r5,lr.gc', 'ld r5,rn.nb.fc',
               '$IF fb $THEN', 'nop', '$FI', '$IF fa $THEN', 'nop', '$ELSE', 'halt', '$FI'))
           + '  ret\nEND pp1\nEND t\n')
    yield ('p1_fields', {'t.s': src}, step)
    # an absolute label (attr 1: defined under $ABS) in an expression pass 1 evaluates (evalexpr: jumpopt of its section
    # first, then its address): CONSTANT, array sizes and initial values after it, with JPR in the section
    src = ('t MODULE\nGLOBAL\npp1 PROCEDURE\nENTRY\n  jpr l2\n$ABS %1000\nl1: nop\n  jpr l1\nl2: nop\n$REL\n  ret\n'
           'END pp1\nCONSTANT\n  c1 := l1\n  c2 := l2 - l1\n  c3 := l2 + 4\nGLOBAL\n  da ARRAY [l2 - l1 BYTE]\n'
           '  db WORD := l2\n$ABS %2000\n  dx WORD\n$REL\nCONSTANT\n  c4 := dx\n  c5 := dx - l1\nGLOBAL\n'
           'pp2 PROCEDURE\nENTRY\n' + ''.join('  ldl rr4,#c%d\n' % k for k in range(1, 6)) +
           '  ld r5,#SIZEOF da\n  ret\nEND pp2\nEND t\n')
    yield ('p1_abslabel', {'t.s': src}, step)
    # not here: no room left for the table of the jumps (borrowsym fails: alllong, jpr.p, makes every JPR long; measured
    # with 242 names of 115 characters and 300 JPR): where the symbol space ends depends on the layout of the build
    # (getmem gives the space from _end on; the shipped build has its bss higher), so no case is at that edge
    # the kind of a section from the end of its name (secstmt, direct.p): _P code, _B kind 2, else data; upper and
    # lower case, the bare suffix, longer names
    body = []
    for n in ('sx_p', 'sy_P', 'sz_b', 'sw_B', 's_x', '_p', '_b', 'p_', 'sp', 'sec_pp', 'long_section_name_p'):
        body += ['$SECTION %s' % n, 'ld r5,#1', 'wval 2']
    yield ('sect_kinds', {'t.s': err_module(body, '$SECTION gd_p\n  gv WORD := 3\n$SECTION gb_b\n  gb WORD\n')}, step)
    # comments: ! .. ! anywhere (also over lines, in operands, beside strings), // to the end of the line, an open !
    com = ['! a comment !', 'ld r5,#1 ! after !', 'ld ! between ! r5,#2', 'ld r5,! in ! #3', '! over', 'lines !',
           "ld r5,#'!' ! a string with ! !", 'ld r5,#4 // to the end', '// alone', 'ld r5,#5 / 2 // with a division',
           '!!', '! ! nop', 'ld r5,#6 !! nop', 'ld r5,#7 ! // ! nop', 'ld r5,#8 // ! nop']
    # not here: a wrong escape at the end of the line (ld r5,#'%): the original loops without end (scanner.p, quirks
    # table of KNOWLEDGE.md); what a step shows up to a timeout depends on the speed, so no case compares it
    yield ('comments', {'t.s': err_module(com)}, step)
    yield ('comments_open', {'t.s': err_module(['nop', '! open to the end'])}, step)
    yield ('comments_head', {'t.s': '! before the module !\n// line\n' + err_module(['nop'])}, step)
    yield ('err_endname_number', {'t.s': err_module(['nop']).replace('END tproc', 'END 5')}, step)
    for n in (20, 21, 25):	# an external declared again: its old size in a table of 20 records per declaration
        names = ' '.join('e%02d' % k for k in range(n))
        for scope in ('GLOBAL', 'EXTERNAL', 'INTERNAL'):
            yield ('err_extagain_%s_%d' % (scope.lower(), n),
                   {'t.s': err_module(['nop'], 'EXTERNAL\n  %s WORD\n%s\n  %s WORD\n' % (names, scope, names))}, step)
    # limits: many names (symbol table and hash), many labels, a long module
    for n in (500, 1000, 2000, 2100, 3000, 5000):
        decls = ''.join('  n%04d WORD\n' % k for k in range(n))
        yield ('limit_names_%d' % n, {'t.s': err_module(['ld r5,n0000'], decls)}, step)
    for n in (500, 1000, 2000):
        body = ['lb%04d: nop' % k for k in range(n)] + ['jp lb0000']
        yield ('limit_labels_%d' % n, {'t.s': err_module(body)}, step)
    for n in (100, 300):	# 600 fill the symbol space: where it ends depends on the layout of the build
        decls = ''.join('  nm%03d%s WORD\n' % (k, 'x' * 100) for k in range(n))
        yield ('limit_longnames_%d' % n, {'t.s': err_module(['nop'], decls)}, step)
    yield ('limit_bigmodule', {'t.s': err_module(['ld r5,#%d' % (k % 7) for k in range(16000)])}, step)
    # the listing beyond statement 9999 (listdecword, listio.p: four digits; 3.5.6)
    yield ('limit_bigmodule_l', {'t.s': err_module(['ld r5,#%d' % (k % 7) for k in range(10020)])}, step)



# the cases whose original overflows its stack (getmem, 3.5.15: "Memory fault", no listing, no object): nest.txt
# (mknest.py) holds them with the result the fixed program gives
NEST = {'%s%s' % (n, z) for n in ['stmt_%s_nestcase_%d' % (g, d) for g in ('ns', 'ss') for d in (20, 40, 60)] +
        ['err_longtok', 'err_longtok_05'] for z in ('', '_z')}


def cases():
    """every case but those of NEST"""
    return (c for c in all_cases() if c[0] not in NEST)


def all_cases():
    yield from zvariants(op_cases())
    yield from zvariants(rel_cases())
    yield from zvariants(decl_cases())
    yield from zvariants(expr_cases())
    yield from zvariants(p1_cases())
    yield from zvariants(epu_cases())
    yield from zvariants(blk_cases())
    yield from zvariants(bound_cases())
    yield from zvariants(stmt_cases())
    yield from opt_cases()
    yield from zvariants(err_cases())
