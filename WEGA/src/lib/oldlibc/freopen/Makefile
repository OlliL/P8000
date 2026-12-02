# oldlibc/freopen: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o

0_1.o: ../../libc/common/stdio/freopen.c
	$(CCV0P) -O -I../../libc/common/stdio -c ../../libc/common/stdio/freopen.c ; mv freopen.o 0_1.o

0_2.o: 0_2.s
	$(CAS) -u -o 0_2.o 0_2.s

.PHONY: objs
