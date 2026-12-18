# acct/lib: a.a, the library of the accounting programs of 01/83 (System III acct/lib, its order of FILES); the compiler
# of each module measured in the originals (acctmerg, acctprc1, acctcms): copyn, tmless, tmsecs ccv0, expand, pnpsplit,
# uidtonam ccv1j (the compiler of 01/04/83); the others are in no program of 01/83 (ccv1j). a1.a: the library of acctcon1 (03/83), every module by ccv1l
# (measured: copyn, lintodev, namtouid, tmless, tmsecs, pnpsplit2); pnpsplit2.c is WEGA's pnpsplit of 03/83 (it reads
# /usr/lib/acct/holidays), drafted from acctcon1. cat.c, regex.c, regcmp.c, substr.c are WEGA's of libPW (the Z8000 forms with
# _cat and _zregex; System III's acct/lib had copies of the older libPW), regex.c as of 01/83 with two debug printf in
# _zregex (measured in acctcom of 01/83, which links a1.a; no other accounting program links them)

CCV0 = ccv0
CCV1L = ccv1l
CCV1J = ccv1j
AR = ar
CFLAGS = -O
OBJS1 = o1/pnpsplit2.o o1/copyn.o o1/devtolin.o o1/expand.o o1/lintodev.o o1/namtouid.o o1/tmless.o o1/tmsecs.o o1/uidtonam.o o1/substr.o o1/cat.o o1/regex.o o1/regcmp.o
OBJS = pnpsplit.o copyn.o devtolin.o expand.o lintodev.o namtouid.o tmless.o tmsecs.o uidtonam.o substr.o cat.o regex.o regcmp.o

all: a.a a1.a

a.a: $(OBJS)
	rm -f a.a ; $(AR) r a.a $(OBJS)

pnpsplit.o: pnpsplit.c
	$(CCV1J) $(CFLAGS) -I.. -c pnpsplit.c

copyn.o: copyn.c
	$(CCV0) $(CFLAGS) -I.. -c copyn.c

devtolin.o: devtolin.c
	$(CCV1J) $(CFLAGS) -I.. -c devtolin.c

expand.o: expand.c
	$(CCV1J) $(CFLAGS) -I.. -c expand.c

lintodev.o: lintodev.c
	$(CCV1J) $(CFLAGS) -I.. -c lintodev.c

namtouid.o: namtouid.c
	$(CCV1J) $(CFLAGS) -I.. -c namtouid.c

tmless.o: tmless.c
	$(CCV0) $(CFLAGS) -I.. -c tmless.c

tmsecs.o: tmsecs.c
	$(CCV0) $(CFLAGS) -I.. -c tmsecs.c

uidtonam.o: uidtonam.c
	$(CCV1J) $(CFLAGS) -I.. -c uidtonam.c

substr.o: substr.c
	$(CCV1J) $(CFLAGS) -I.. -c substr.c

cat.o: cat.c
	$(CCV1J) $(CFLAGS) -I.. -c cat.c

regex.o: regex.c
	$(CCV1J) $(CFLAGS) -I.. -c regex.c

regcmp.o: regcmp.c
	$(CCV1J) $(CFLAGS) -I.. -c regcmp.c

a1.a: $(OBJS1)
	rm -f a1.a ; $(AR) r a1.a $(OBJS1)

o1/pnpsplit2.o: pnpsplit2.c
	cd o1 ; $(CCV1L) $(CFLAGS) -I../.. -c ../pnpsplit2.c

o1/copyn.o: copyn.c
	cd o1 ; $(CCV1L) $(CFLAGS) -I../.. -c ../copyn.c

o1/devtolin.o: devtolin.c
	cd o1 ; $(CCV1L) $(CFLAGS) -I../.. -c ../devtolin.c

o1/expand.o: expand.c
	cd o1 ; $(CCV1L) $(CFLAGS) -I../.. -c ../expand.c

o1/lintodev.o: lintodev.c
	cd o1 ; $(CCV1L) $(CFLAGS) -I../.. -c ../lintodev.c

o1/namtouid.o: namtouid.c
	cd o1 ; $(CCV1L) $(CFLAGS) -I../.. -c ../namtouid.c

o1/tmless.o: tmless.c
	cd o1 ; $(CCV1L) $(CFLAGS) -I../.. -c ../tmless.c

o1/tmsecs.o: tmsecs.c
	cd o1 ; $(CCV1L) $(CFLAGS) -I../.. -c ../tmsecs.c

o1/uidtonam.o: uidtonam.c
	cd o1 ; $(CCV1L) $(CFLAGS) -I../.. -c ../uidtonam.c

o1/substr.o: substr.c
	cd o1 ; $(CCV1L) $(CFLAGS) -I../.. -c ../substr.c

o1/cat.o: cat.c
	cd o1 ; $(CCV1L) $(CFLAGS) -I../.. -c ../cat.c

o1/regex.o: regex.c
	cd o1 ; $(CCV1L) $(CFLAGS) -I../.. -c ../regex.c

o1/regcmp.o: regcmp.c
	cd o1 ; $(CCV1L) $(CFLAGS) -I../.. -c ../regcmp.c

clean:
	rm -f a.a a1.a
	rm -f cat.o copyn.o devtolin.o expand.o lintodev.o namtouid.o pnpsplit.o regcmp.o regex.o substr.o tmless.o tmsecs.o uidtonam.o
	rm -f o1/cat.o o1/copyn.o o1/devtolin.o o1/expand.o o1/lintodev.o o1/namtouid.o o1/pnpsplit2.o o1/regcmp.o o1/regex.o o1/substr.o o1/tmless.o o1/tmsecs.o o1/uidtonam.o

.PHONY: clean
