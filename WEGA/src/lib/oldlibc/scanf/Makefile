# oldlibc/scanf: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1Q = ccv1q
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o 0_3.o

0_1.o: ../../libc/common/stdio/scanf.c
	$(CCV1R) -O -I../../libc/common/stdio -c ../../libc/common/stdio/scanf.c ; mv scanf.o 0_1.o

0_2.o: ../../libc/common/stdio/scanf.c
	$(CCV0P) -O -I../../libc/common/stdio -c ../../libc/common/stdio/scanf.c ; mv scanf.o 0_2.o

# 0_3: ccv0 (atrun, libc-v1)
0_3.o: ../../libc/common/stdio/scanf.c
	$(CCV0) -O -I../../libc/common/stdio -c ../../libc/common/stdio/scanf.c ; mv scanf.o 0_3.o

.PHONY: objs
