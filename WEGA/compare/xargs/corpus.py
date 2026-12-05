"""Corpus of xargs (host/recon/corpusrun.py): the original /usr/bin/xargs against the build (src/cmd/xargs), on the cases of
compare/xargs/tests.txt (host/recon/casefile.py): the man page (xargs.1) and every message, option and path of the source (System III xargs.c, ccv1)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'xargs'
ORIG = 'usr/bin/xargs'
PROG = 'xargs'
CANDIDATES = {'wega': 'src/cmd/xargs'}
TIMEOUT = 60



FIRST = ['#lines must be positive int: ', '0 < max-cmd-line-size <= 470: ', '#args must be positive int: ',
         "can't read from tty for -p\n", 'unknown option: ', 'too many args with ', 'arg list too long\n',
         'a single arg was greater than the max arglist size\n', 'missing quote?: ',
         'max arg size with insertion via ', 'insert-buffer overflow\n']


def after_step(argv, rc, out, err, rd):
    """the quirk of ermsg (KNOWLEDGE.md): it walks its arguments from &messages on the stack, but they come in registers:
    behind the first string it prints the frame up to a null word, which moves with the layout of the binary (the shipped
    build has another libc). Every message keeps its first string (one of FIRST, or the command name of " not executed or
    returned -1", which follows every command: the quirk of lcall); the rest up to the next message is cut."""
    if not argv or not argv[0].endswith('xargs') or 'xargs: ' not in err:
        return out, err
    words = [a for a in argv[1:] if not a.startswith('-')]
    first = FIRST + [words[0] if words else '/bin/echo']
    parts = err.split('xargs: ')
    res = parts[0]
    for part in parts[1:]:
        keep = next((f for f in first if part.startswith(f)), '')
        res += 'xargs: ' + keep + ' <frame>\n'
    return out, res


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'xargs')
