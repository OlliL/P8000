"""Configuration of the recon toolkit (host/recon/progcfg.py) for lp_nf (nonsegmented); written by host/recon/setup.py."""
NAME = 'lp_nf'
ORIG = 'usr/lib/lp_nf'
OWN_LIM = 0x0c2a    # the own code: crt0 and the program; the first libc function (__callex) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # measured: ccv1 (v1q, v1r: 40 blocks; v1c: the setopt switch fits, pr1 not)
