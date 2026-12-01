"""Configuration of the recon toolkit (host/recon/progcfg.py) for accton (nonsegmented); written by host/recon/setup.py."""
NAME = 'accton'
ORIG = 'usr/lib/acct/accton'
OWN_LIM = 0x013c    # the own code: crt0 and the program; the first libc function (printf) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT
import os
SRCDIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'src', 'cmd', 'acct')   # src/cmd/acct
