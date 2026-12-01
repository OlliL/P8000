"""Configuration of the recon toolkit (host/recon/progcfg.py) for acctmerg (nonsegmented); written by host/recon/setup.py."""
NAME = 'acctmerg'
ORIG = 'usr/lib/acct/acctmerg'
OWN_LIM = 0x0a30    # the own code: crt0 and the program; the first libc function (rdwr) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT
import os
SRCDIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'src', 'cmd', 'acct')
