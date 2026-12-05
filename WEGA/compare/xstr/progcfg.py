"""Configuration of the recon toolkit (host/recon/progcfg.py) for xstr (nonsegmented); written by host/recon/setup.py."""
NAME = 'xstr'
ORIG = 'usr/bin/xstr'
OWN_LIM = 0x098e    # the own code: crt0 and the program; the first libc function (freopen) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0p'   # xstr.c 1.1 11/01/82: ccv0p (-:a-H, oldv7), libc-v11
