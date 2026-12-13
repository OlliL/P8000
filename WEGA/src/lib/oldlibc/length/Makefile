# oldlibc/length: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o 0_3.o 0_4.o 0_5.o

0_1.o: ../../libc/common/gen/length.c
	$(CCV1) -O -I../../libc/common/gen -c ../../libc/common/gen/length.c ; mv length.o 0_1.o

0_2.o: 0_2.c
	$(CCV0P) -O -c 0_2.c

0_5.o: 0_5.c
	$(CCV0P) -O -c 0_5.c

0_3.o: ../../libc/common/gen/length.c
	$(CCV0P) -O -I../../libc/common/gen -c ../../libc/common/gen/length.c ; mv length.o 0_3.o

0_4.o: ../../libc/common/gen/length.c
	$(CCV1R) -O -I../../../head/oldv7 -c ../../libc/common/gen/length.c ; mv length.o 0_4.o

.PHONY: objs
