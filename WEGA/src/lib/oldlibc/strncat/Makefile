# oldlibc/strncat: the modules of the libraries, made by ../Makefile (target objs)

CC = cc
CCV1 = ccv1
CCV0 = ccv0
CAS = cas

objs: 0_1.o 0_2.o

# 0_1 (ls 02/83): the strncat.c of libc, ccv1
0_1.o: ../../libc/common/gen/strncat.c
	$(CCV1) -O -I../../libc/common/gen -c ../../libc/common/gen/strncat.c ; mv strncat.o 0_1.o

# 0_2: the same source by ccv0 (zmenu, zmprint)
0_2.o: ../../libc/common/gen/strncat.c
	-@mkdir 0_2.d 2>/dev/null
	cd 0_2.d ; $(CCV0) -O -I../../../libc/common/gen -c ../../../libc/common/gen/strncat.c ; mv strncat.o ../0_2.o

.PHONY: objs
