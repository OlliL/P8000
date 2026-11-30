"""Configuration of the recon toolkit (host/recon/progcfg.py) for update (nonsegmented); written by host/recon/setup.py."""
NAME = 'update'
ORIG = 'etc/update'
OWN_LIM = 0x00c2    # the own code: crt0 and the program; the first libc function (__callex, then exit, _cleanup) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # the candidate of the dating (D1 -); old compilers under WEGA_ROOT=$OLDROOT
