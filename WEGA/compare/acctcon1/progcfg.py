"""Configuration of the recon toolkit (host/recon/progcfg.py) for acctcon1 (nonsegmented); written by host/recon/setup.py."""
NAME = 'acctcon1'
ORIG = 'usr/lib/acct/acctcon1'
OWN_LIM = 0x0ba0    # the own code: crt0 and the program; the first libc function (getpwnam) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # the candidate of the dating (D1 slots); old compilers under WEGA_ROOT=$OLDROOT
