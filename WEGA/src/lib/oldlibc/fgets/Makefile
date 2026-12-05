# oldlibc/fgets: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o 0_3.o 0_4.o

0_1.o: ../../libc/common/stdio/fgets.c
	$(CCV1) -O -I../../../head/oldv7 -c ../../libc/common/stdio/fgets.c ; mv fgets.o 0_1.o

0_2.o: ../../libc/common/stdio/fgets.c
	$(CCV0P) -O -I../../../head/oldv7 -c ../../libc/common/stdio/fgets.c ; mv fgets.o 0_2.o

0_3.o: 0_3.s
	$(CAS) -u -o 0_3.o 0_3.s

.PHONY: objs

0_4.o: 0_4.s
	$(CAS) -u -o 0_4.o 0_4.s
