# oldlibc/ungetc: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o

0_1.o: ../../libc/common/stdio/ungetc.c
	$(CCV0P) -O -I../../libc/common/stdio -c ../../libc/common/stdio/ungetc.c ; mv ungetc.o 0_1.o

0_2.o: ../../libc/common/stdio/ungetc.c
	$(CCV1R) -O -I../../libc/common/stdio -c ../../libc/common/stdio/ungetc.c ; mv ungetc.o 0_2.o

.PHONY: objs
