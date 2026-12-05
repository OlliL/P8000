"""Configuration of the recon toolkit (host/recon/progcfg.py) for yacc (segmented, E611, one code segment); by hand."""
NAME = 'yacc'
ORIG = 'usr/bin/yacc'
OWN_LIM = 0x10000   # set when the library start is known
ORIG_LIM = 0x10000  # the original is stripped
SEG = True
CC = '/bin/sccv1'   # y1.c .. y4.c 06/03/83, crt0 07/21/83: sccv1 (packed strings, S-COMP-VERSION)
CODESEGS = {0: (0, 28928)}
MODULES = ['y1', 'y2', 'y3', 'y4']
