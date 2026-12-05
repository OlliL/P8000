"""Configuration of the recon toolkit (host/recon/progcfg.py) for tabs (nonsegmented); written by host/recon/setup.py."""
NAME = 'tabs'
ORIG = 'usr/bin/tabs'
OWN_LIM = 0x07f2    # the own code: crt0 and the program; the first libc function (__callex) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # the candidate of the dating (D1 -); old compilers under WEGA_ROOT=$OLDROOT
