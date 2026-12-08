"""Configuration of the recon toolkit (host/recon/progcfg.py) for nq (nonsegmented); written by host/recon/setup.py."""
NAME = 'nq'
ORIG = 'usr/bin/nq'
OWN_LIM = 0x29b0    # the own code: crt0 and the program; the first libc function (__callex) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccvm'    # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT
