"""Configuration of the recon toolkit (host/recon/progcfg.py) for lint1 (nonsegmented); written by host/recon/setup.py."""
NAME = 'lint1'
ORIG = 'usr/lib/lint1'
OWN_LIM = 0x83c8    # the own code: crt0 and the program; the first libc function (fltioc) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # measured: ccv1 (12 blocks); v1q, v1r, v1c, v1l, vl, vm 40
