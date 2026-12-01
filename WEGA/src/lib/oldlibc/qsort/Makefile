# oldlibc/qsort: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CAS = cas

objs: 0_1.o 0_2.o 0_3.o

# 0_1 (ls 02/83): V7's qsort.c (0_1.c), ccv1
0_1.o: 0_1.c
	$(CCV1) -O -c 0_1.c

0_2.o: ../../libc/common/gen/qsort.c
	$(CCV0P) -O -c ../../libc/common/gen/qsort.c ; mv qsort.o 0_2.o

# 0_3 (upkeep 11/83): 0_2 without the unused local foo2 (qs1 of the original has a frame 2 bytes smaller), ccv0p
0_3.o: 0_3.c
	$(CCV0P) -O -c 0_3.c

.PHONY: objs
