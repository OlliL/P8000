# sccs/lib: comobj.a, the modules the SCCS commands share (System III lib/comobj.mk: the same members in the same order),
# by v1 (ccv1); auxf by ccv1l. WEGA's changes against System III (compare/<command>/SYSIII.md name them per command):
#   - no SCCSID line in any module (as in libPW);
#   - dodelt.c doixg, pf_ab.c: alloc (the USXALLOC wrapper of each command) for alloca, which WEGA's libc has not, and
#     free() where alloca freed by itself: doixg frees v behind the move; pf_ab frees xp in front of the return test and
#     again at the end (pf_ilist and pf_elist point into that buffer: kept, KNOWLEDGE.md quirks);
#   - rdmod.c: the queue has a head node of its own (the first addq allocates it, pkt->p_q points to it) in place of
#     &pkt->p_q; addq and setkeep test cur and q before they follow q_next; remq frees the head when it is the last; the
#     loops of chkix stop at head->q_next, the head node itself (so chkix returns 0 behind apply: kept);
#   - putline.c xrm: Xcreate = Xiop = 0 (the order of the stores).
#
#   make              comobj.a
#   make clean

CCV1 = ccv1
CCV1L = ccv1l
AR = ar
CFLAGS = -O -I../../../head/oldv7 -I../../../head

OBJ1 = chkid.o chksid.o del_ba.o date_ba.o dodelt.o
OBJ2 = del_ab.o dofile.o dohist.o doie.o dolist.o eqsid.o flushto.o newstats.o
OBJ3 = permiss.o logname.o pf_ab.o date_ab.o rdmod.o setup.o
OBJ4 = sid_ab.o sid_ba.o sidtoser.o sinit.o stats_ab.o
OBJ5 = fmterr.o getline.o putline.o auxf.o

all: comobj.a

comobj.a: $(OBJ1) $(OBJ2) $(OBJ3) $(OBJ4) $(OBJ5)
	rm -f comobj.a
	$(AR) r comobj.a $(OBJ1) $(OBJ2) $(OBJ3) $(OBJ4) $(OBJ5)

.c.o:
	$(CCV1) $(CFLAGS) -c $<

# auxf: the frame of v1 with the jumps of the popt of v1r (the end of the switch behind the first case): ccv1l
auxf.o: auxf.c
	$(CCV1L) $(CFLAGS) -c auxf.c

clean:
	rm -f comobj.a $(OBJ1) $(OBJ2) $(OBJ3) $(OBJ4) $(OBJ5)

.PHONY: all clean
