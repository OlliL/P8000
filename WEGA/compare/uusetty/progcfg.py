"""Configuration of the recon toolkit (host/recon/progcfg.py) for uusetty (nonsegmented); written by host/recon/setup.py."""
NAME = 'uusetty'
ORIG = 'usr/lib/uucp/uusetty'
OWN_LIM = 0x0388    # the own code: crt0, main and mv; the first libc function (fgets) starts here
ORIG_LIM = 0x10000  # the original is not stripped (its symbol table names the functions)
CC = '/bin/cc'      # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT
