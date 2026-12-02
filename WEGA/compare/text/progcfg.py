"""Configuration of the recon toolkit (host/recon/progcfg.py) for text (nonsegmented); written by host/recon/setup.py."""
NAME = 'text'
ORIG = 'usr/lib/text'
OWN_LIM = 0x126c    # the own code: crt0 and the program; the first libc function (freopen) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # measured: ccv1 (v1q, v1r: 40 blocks; v1c: the setopt switch fits, pr1 not)
