"""Configuration of the recon toolkit (host/recon/progcfg.py) for script (nonsegmented); written by host/recon/setup.py."""
NAME = 'script'
ORIG = 'usr/bin/script'
OWN_LIM = 0x0548    # the own code: crt0 and the program; the first libc function (getpw 0_1) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # the candidate of the dating (D1 tight); old compilers under WEGA_ROOT=$OLDROOT
