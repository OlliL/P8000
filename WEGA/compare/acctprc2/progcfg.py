"""Configuration of the recon toolkit (host/recon/progcfg.py) for acctprc2 (nonsegmented); written by host/recon/setup.py."""
NAME = 'acctprc2'
ORIG = 'usr/lib/acct/acctprc2'
OWN_LIM = 0x099a    # the own code: crt0 and the program; the first libc function (rdwr) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # the candidate of the dating (D1 slots); old compilers under WEGA_ROOT=$OLDROOT
import os
SRCDIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'src', 'cmd', 'acct')
