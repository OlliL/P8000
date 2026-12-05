# oldlibc/getpass: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o

0_1.o: ../../libc/common/stdio/getpass.c
	$(CCV1) -O -I../../../head/oldv7 -c ../../libc/common/stdio/getpass.c ; mv getpass.o 0_1.o

# 0_2 (crypt 10/82): V7's getpass.c (0_2.c), ccv0p -O with the oldv7 stdio.h
0_2.o: 0_2.c
	$(CCV0P) -O -I../../../head/oldv7 -c 0_2.c

.PHONY: objs
