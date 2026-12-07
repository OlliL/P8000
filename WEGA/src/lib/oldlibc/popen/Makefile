# oldlibc/popen: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o 0_2.o 0_3.o

0_1.o: ../../libc/common/stdio/popen.c
	$(CCV0P) -O -I../../../head/oldv7 -c ../../libc/common/stdio/popen.c ; mv popen.o 0_1.o

# 0_2: the same source by ccv0 (ex2.13preserve, 10/82)
0_2.o: ../../libc/common/stdio/popen.c
	$(CCV0) -O -I../../../head/oldv7 -c ../../libc/common/stdio/popen.c ; mv popen.o 0_2.o

# 0_3: cut from awk (03/11/83; 0_1 with larger frames in popen and pclose)
0_3.o: 0_3.s
	$(CAS) -u -o 0_3.o 0_3.s

.PHONY: objs
