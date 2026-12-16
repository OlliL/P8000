# oldlibc/qsort: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CAS = cas

objs: 0_1.o 0_2.o 0_3.o 0_4.o

# 0_1 (ls 02/83): V7's qsort.c (0_1.c), ccv1
0_1.o: 0_1.c
	$(CCV1) -O -c 0_1.c

0_2.o: ../../libc/common/gen/qsort.c
	$(CCV0P) -O -c ../../libc/common/gen/qsort.c ; mv qsort.o 0_2.o

# 0_3 (upkeep 11/83): the same text as 0_2 since the unused local of qs1 is gone (the word comes from OLD_D1S), ccv0p
0_3.o: 0_3.c
	$(CCV0P) -O -c 0_3.c

# 0_4 (ex2.13recover 10/82): 0_1.c by ccv0 (ccv0p and ccv1 give other registers/frames), -O
0_4.o: 0_1.c
	cp 0_1.c q4.c ; $(CCV0) -O -c q4.c ; mv q4.o 0_4.o ; rm -f q4.c

.PHONY: objs
