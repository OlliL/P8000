# oldlibc/ttyname: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o 0_3.o

0_1.o: ../../libc/common/gen/ttyname.c
	$(CCV1R) -O -I../../../head/oldv7 -c ../../libc/common/gen/ttyname.c ; mv ttyname.o 0_1.o

0_2.o: ../../libc/common/gen/ttyname.c
	$(CCV1) -O -I../../../head/oldv7 -c ../../libc/common/gen/ttyname.c ; mv ttyname.o 0_2.o

0_3.o: ../../libc/common/gen/ttyname.c
	$(CCV0P) -O -I../../../head/oldv7 -c ../../libc/common/gen/ttyname.c ; mv ttyname.o 0_3.o

.PHONY: objs
