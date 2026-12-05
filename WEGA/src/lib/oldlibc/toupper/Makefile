# oldlibc/toupper: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o

# 0_1 (ex): toupper and tolower of System III in one file
0_1.o: 0_1.c
	$(CCV0) -O -c 0_1.c

.PHONY: objs

0_2.o: ../../libc/common/gen/toupper.c
	$(CCV0) -O -c ../../libc/common/gen/toupper.c ; mv toupper.o 0_2.o
