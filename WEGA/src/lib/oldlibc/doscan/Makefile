# oldlibc/doscan: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o 0_3.o 0_4.o 0_5.o

0_1.o: 0_1.c
	$(CCV1) -O -I../../../head/oldv7 -c 0_1.c

0_2.o: 0_2.c
	$(CC) -O -I../../../head/oldnfile40 -c 0_2.c

0_3.o: 0_3.s
	$(CAS) -u -o 0_3.o 0_3.s

0_4.o: 0_1.c
	-@mkdir 0_4.d 2>/dev/null
	cd 0_4.d ; $(CCV0P) -O -I../../../../head/oldv7 -c ../0_1.c ; mv 0_1.o ../0_4.o

# 0_5: ccv0 (atrun, libc-v1; innum not exact: the original keeps the parameters in their registers, phase B)
0_5.o: 0_1.c
	-@mkdir 0_5.d 2>/dev/null
	cd 0_5.d ; $(CCV0) -O -I../../../../head/oldv7 -c ../0_1.c ; mv 0_1.o ../0_5.o

.PHONY: objs
