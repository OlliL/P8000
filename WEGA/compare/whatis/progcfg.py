"""Configuration of the recon toolkit (host/recon/progcfg.py) for whatis (nonsegmented); written by host/recon/setup.py."""
NAME = 'whatis'
ORIG = 'usr/bin/whatis'
OWN_LIM = 0x0348    # the own code: crt0 and the program; the first libc function (freopen) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # ccv0 with $(PLZ)
