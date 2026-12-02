# acct/lib: a.a, the library of the accounting programs of 01/83 (System III acct/lib, its order of FILES); the compiler
# of each module measured in the originals (acctmerg, acctprc1, acctcms): copyn, tmless, tmsecs ccv0, expand, pnpsplit,
# uidtonam ccv1r; the others are in no program of 01/83 (ccv1r). a1.a: the library of acctcon1 (03/83), every module by ccv1q
# (measured: copyn, lintodev, namtouid, tmless, tmsecs, pnpsplit2); pnpsplit2.c is WEGA's pnpsplit of 03/83 (it reads
# /usr/lib/acct/holidays), drafted from acctcon1

CCV0 = ccv0
CCV1Q = ccv1q
CCV1R = ccv1r
AR = ar
CFLAGS = -O
OBJS1 = o1/pnpsplit2.o o1/copyn.o o1/devtolin.o o1/expand.o o1/lintodev.o o1/namtouid.o o1/tmless.o o1/tmsecs.o o1/uidtonam.o o1/substr.o o1/cat.o o1/regex.o o1/regcmp.o
OBJS = pnpsplit.o copyn.o devtolin.o expand.o lintodev.o namtouid.o tmless.o tmsecs.o uidtonam.o substr.o cat.o regex.o regcmp.o

all: a.a a1.a

a.a: $(OBJS)
	rm -f a.a ; $(AR) r a.a $(OBJS)

pnpsplit.o: pnpsplit.c
	$(CCV1R) $(CFLAGS) -I.. -c pnpsplit.c

copyn.o: copyn.c
	$(CCV0) $(CFLAGS) -I.. -c copyn.c

devtolin.o: devtolin.c
	$(CCV1R) $(CFLAGS) -I.. -c devtolin.c

expand.o: expand.c
	$(CCV1R) $(CFLAGS) -I.. -c expand.c

lintodev.o: lintodev.c
	$(CCV1R) $(CFLAGS) -I.. -c lintodev.c

namtouid.o: namtouid.c
	$(CCV1R) $(CFLAGS) -I.. -c namtouid.c

tmless.o: tmless.c
	$(CCV0) $(CFLAGS) -I.. -c tmless.c

tmsecs.o: tmsecs.c
	$(CCV0) $(CFLAGS) -I.. -c tmsecs.c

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

a1.a: $(OBJS1)
	rm -f a1.a ; $(AR) r a1.a $(OBJS1)

o1/pnpsplit2.o: pnpsplit2.c
	mkdir -p o1 ; cd o1 ; $(CCV1Q) $(CFLAGS) -I../.. -c ../pnpsplit2.c

o1/copyn.o: copyn.c
	mkdir -p o1 ; cd o1 ; $(CCV1Q) $(CFLAGS) -I../.. -c ../copyn.c

o1/devtolin.o: devtolin.c
	mkdir -p o1 ; cd o1 ; $(CCV1Q) $(CFLAGS) -I../.. -c ../devtolin.c

o1/expand.o: expand.c
	mkdir -p o1 ; cd o1 ; $(CCV1Q) $(CFLAGS) -I../.. -c ../expand.c

o1/lintodev.o: lintodev.c
	mkdir -p o1 ; cd o1 ; $(CCV1Q) $(CFLAGS) -I../.. -c ../lintodev.c

o1/namtouid.o: namtouid.c
	mkdir -p o1 ; cd o1 ; $(CCV1Q) $(CFLAGS) -I../.. -c ../namtouid.c

o1/tmless.o: tmless.c
	mkdir -p o1 ; cd o1 ; $(CCV1Q) $(CFLAGS) -I../.. -c ../tmless.c

o1/tmsecs.o: tmsecs.c
	mkdir -p o1 ; cd o1 ; $(CCV1Q) $(CFLAGS) -I../.. -c ../tmsecs.c

o1/uidtonam.o: uidtonam.c
	mkdir -p o1 ; cd o1 ; $(CCV1Q) $(CFLAGS) -I../.. -c ../uidtonam.c

o1/substr.o: substr.c
	mkdir -p o1 ; cd o1 ; $(CCV1Q) $(CFLAGS) -I../.. -c ../substr.c

o1/cat.o: cat.c
	mkdir -p o1 ; cd o1 ; $(CCV1Q) $(CFLAGS) -I../.. -c ../cat.c

o1/regex.o: regex.c
	mkdir -p o1 ; cd o1 ; $(CCV1Q) $(CFLAGS) -I../.. -c ../regex.c

o1/regcmp.o: regcmp.c
	mkdir -p o1 ; cd o1 ; $(CCV1Q) $(CFLAGS) -I../.. -c ../regcmp.c

clean:
	rm -f a.a a1.a *.o ; rm -rf o1

.PHONY: clean
