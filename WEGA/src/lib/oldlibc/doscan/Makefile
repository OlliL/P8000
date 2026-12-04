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

# 0_5: 0_5.s, the output of the codgen of v0 without OLD_D3K2 for 0_1.c (atrun, libc-v1; no driver has that combination, owner 2026-12-04)
0_5.o: 0_5.s
	$(CAS) -u -o 0_5.o 0_5.s

.PHONY: objs
