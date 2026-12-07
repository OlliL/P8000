"""Configuration of the recon toolkit (host/recon/progcfg.py) for nroff (nonsegmented); written by host/recon/setup.py."""
NAME = 'nroff'
ORIG = 'usr/bin/nroff'
OWN_LIM = 0x7e50    # the own code: crt0 and the program; the first libc function (printf) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccvm'    # 188 of 223 functions of the size of the original by ccvm -O (D12 new, D1 loose; 07/08/83)
SRCDIR = 'src/cmd/text/roff.d'
