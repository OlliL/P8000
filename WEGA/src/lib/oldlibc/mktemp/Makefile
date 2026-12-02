# oldlibc/mktemp: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1Q = ccv1q
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o 0_3.o

0_1.o: ../../libc/common/gen/mktemp.c
	$(CCV1) -O -I../../libc/common/gen -c ../../libc/common/gen/mktemp.c ; mv mktemp.o 0_1.o

0_2.o: ../../libc/common/gen/mktemp.c
	$(CCV0P) -O -I../../libc/common/gen -c ../../libc/common/gen/mktemp.c ; mv mktemp.o 0_2.o

0_3.o: 0_3.s
	$(CAS) -u -o 0_3.o 0_3.s

.PHONY: objs
