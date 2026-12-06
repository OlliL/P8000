"""Configuration of the recon toolkit (host/recon/progcfg.py) for sed (nonsegmented); written by host/recon/setup.py."""
NAME = 'sed'
ORIG = 'usr/bin/sed'
OWN_LIM = 0x24c4    # the own code: crt0 and the program; the first libc function (fopen) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccvm'    # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT
