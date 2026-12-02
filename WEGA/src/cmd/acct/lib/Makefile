# acct/lib: a.a, the library of the accounting programs (System III acct/lib, its order of FILES); ccv1r (01/83)

CCV1R = ccv1r
AR = ar
CFLAGS = -O
OBJS = pnpsplit.o copyn.o devtolin.o expand.o lintodev.o namtouid.o tmless.o tmsecs.o uidtonam.o substr.o cat.o regex.o regcmp.o

a.a: $(OBJS)
	rm -f a.a ; $(AR) r a.a $(OBJS)

pnpsplit.o: pnpsplit.c
	$(CCV1R) $(CFLAGS) -I.. -c pnpsplit.c

copyn.o: copyn.c
	$(CCV1R) $(CFLAGS) -I.. -c copyn.c

devtolin.o: devtolin.c
	$(CCV1R) $(CFLAGS) -I.. -c devtolin.c

expand.o: expand.c
	$(CCV1R) $(CFLAGS) -I.. -c expand.c

lintodev.o: lintodev.c
	$(CCV1R) $(CFLAGS) -I.. -c lintodev.c

namtouid.o: namtouid.c
	$(CCV1R) $(CFLAGS) -I.. -c namtouid.c

tmless.o: tmless.c
	$(CCV1R) $(CFLAGS) -I.. -c tmless.c

tmsecs.o: tmsecs.c
	$(CCV1R) $(CFLAGS) -I.. -c tmsecs.c

uidtonam.o: uidtonam.c
	$(CCV1R) $(CFLAGS) -I.. -c uidtonam.c

substr.o: substr.c
	$(CCV1R) $(CFLAGS) -I.. -c substr.c

cat.o: cat.c
	$(CCV1R) $(CFLAGS) -I.. -c cat.c

regex.o: regex.c
	$(CCV1R) $(CFLAGS) -I.. -c regex.c

regcmp.o: regcmp.c
	$(CCV1R) $(CFLAGS) -I.. -c regcmp.c

clean:
	rm -f a.a *.o

.PHONY: clean
