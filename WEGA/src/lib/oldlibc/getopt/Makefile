# oldlibc/getopt: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o

0_1.o: ../../libc/common/gen/getopt.c
	$(CCV1) -O -I../../../head/oldv7 -c ../../libc/common/gen/getopt.c ; mv getopt.o 0_1.o

# 0_2 (getopt, mesg, deroff 07/82): 0_2.c, ccv0 -O with the oldv7 stdio.h; -:a-H: the commons in the order of the old
# cas -H (optarg in front of optopt, as mesg has them; host/OLDCC.md D17)
0_2.o: 0_2.c
	$(CCV0) -:a-H -O -I../../../head/oldv7 -c 0_2.c

.PHONY: objs
