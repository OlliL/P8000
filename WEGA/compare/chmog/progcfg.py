"""Configuration of the recon toolkit (host/recon/progcfg.py) for chmog (nonsegmented); written by host/recon/setup.py."""
NAME = 'chmog'
ORIG = 'etc/chmog'
OWN_LIM = 0x029a    # the own code: crt0 and the program; the first libc function (getgrnam) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # the candidate of the dating (D1 slots); old compilers under WEGA_ROOT=$OLDROOT
