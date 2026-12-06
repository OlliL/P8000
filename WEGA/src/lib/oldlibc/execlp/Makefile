# oldlibc/execlp: the modules of the libraries, made by ../Makefile (target objs); 0_1.s is execlp.s of
# ../libc before 2.2: it pops 10 bytes (inc r15,#10), 2.2 pops 12 (script 07/82)

CC = cc
CCV1 = ccv1
CCV1L = ccv1l
CCV1R = ccv1r
CCV0 = ccv0
CCV0P = ccv0p
CAS = cas

objs: 0_1.o

0_1.o: 0_1.s
	$(CAS) -u -o 0_1.o 0_1.s

.PHONY: objs
