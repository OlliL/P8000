# oldlibc/qsort: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CAS = cas

objs: 0_1.o 0_2.o

# 0_1 (ls 02/83): V7's qsort.c (0_1.c), ccv1
0_1.o: 0_1.c
	$(CCV1) -O -c 0_1.c

0_2.o: ../../libc/common/gen/qsort.c
	$(CCV0P) -O -c ../../libc/common/gen/qsort.c ; mv qsort.o 0_2.o

.PHONY: objs
