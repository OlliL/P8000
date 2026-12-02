# oldlibc/endopen: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o 0_3.o 0_4.o 0_5.o 0_6.o

0_1.o: 0_5.c
	-@mkdir 0_1.d 2>/dev/null
	cd 0_1.d ; $(CCV1L) -O -I../../../../head/oldv7 -c ../0_5.c ; mv 0_5.o ../0_1.o

0_2.o: ../../libc/common/stdio/endopen.c
	$(CCV1) -O -I../../libc/common/stdio -c ../../libc/common/stdio/endopen.c ; mv endopen.o 0_2.o

0_3.o: 0_3.c
	$(CCV0P) -O -c 0_3.c

0_4.o: ../../libc/common/stdio/endopen.c
	$(CCV0P) -O -I../../libc/common/stdio -c ../../libc/common/stdio/endopen.c ; mv endopen.o 0_4.o

0_5.o: 0_5.c
	$(CCV1R) -O -I../../../head/oldv7 -c 0_5.c

0_6.o: 0_3.c
	-@mkdir 0_6.d 2>/dev/null
	cd 0_6.d ; $(CCV1R) -O -I../../../../head/oldv7 -c ../0_3.c ; mv 0_3.o ../0_6.o

.PHONY: objs
