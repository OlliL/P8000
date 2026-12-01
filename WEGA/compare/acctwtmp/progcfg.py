"""Configuration of the recon toolkit (host/recon/progcfg.py) for acctwtmp (nonsegmented); written by host/recon/setup.py."""
NAME = 'acctwtmp'
ORIG = 'usr/lib/acct/acctwtmp'
OWN_LIM = 0x00aa    # the own code: crt0 and main; fseek (libc) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # the candidate of the dating (D1 slots); old compilers under WEGA_ROOT=$OLDROOT
