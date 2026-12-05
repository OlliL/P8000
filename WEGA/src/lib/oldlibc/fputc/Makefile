# oldlibc/fputc: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o

0_1.o: ../../libc/common/stdio/fputc.c
	$(CCV1) -O -I../../../head/oldv7 -c ../../libc/common/stdio/fputc.c ; mv fputc.o 0_1.o

# 0_2 (getopt 07/82): ccv0 -O with the oldv7 stdio.h
0_2.o: ../../libc/common/stdio/fputc.c
	$(CCV0) -O -I../../../head/oldv7 -c ../../libc/common/stdio/fputc.c ; mv fputc.o 0_2.o

.PHONY: objs
