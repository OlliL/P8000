"""Configuration of the recon toolkit (host/recon/progcfg.py) for ncheck (nonsegmented); written by host/recon/setup.py."""
NAME = 'ncheck'
ORIG = 'etc/ncheck'
OWN_LIM = 0x0754    # the own code: crt0 and the program; the first libc function (fopen) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # the shipped cc (ccvm, the candidate of the dating, adds a frame word to pname, lookup, getline)
