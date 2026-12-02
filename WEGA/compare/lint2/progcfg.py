"""Configuration of the recon toolkit (host/recon/progcfg.py) for lint2 (nonsegmented); written by host/recon/setup.py."""
NAME = 'lint2'
ORIG = 'usr/lib/lint2'
OWN_LIM = 0x0e10    # the own code: crt0 and the program; the first libc function (freopen) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # measured: ccv1 (1 block), v1q 7, v1r 18, v1c 13
