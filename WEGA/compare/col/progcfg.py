"""Configuration of the recon toolkit (host/recon/progcfg.py) for col (nonsegmented); written by host/recon/setup.py."""
NAME = 'col'
ORIG = 'usr/bin/col'
OWN_LIM = 0x07ac    # the own code: crt0 and the program; the first libc function (printf) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # ccv0 with $(PLZ)
