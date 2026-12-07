# oldlibc/getlogin: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o

0_1.o: 0_1.c
	$(CCV1) -O -c 0_1.c

# 0_2: the same source by ccv0 (zmenu, zmprint)
0_2.o: 0_1.c
	-@mkdir 0_2.d 2>/dev/null
	cd 0_2.d ; $(CCV0) -O -I../../../../head/oldv7 -c ../0_1.c ; mv 0_1.o ../0_2.o

.PHONY: objs
