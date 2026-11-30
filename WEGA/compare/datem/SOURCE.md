# datem: the source

`/etc/datem` of WEGA (SCCS `@[$]datem.c	1.6  03/03/83 19:56:37 - 87wega3.2`) has no known source; `src/cmd/datem.c` is
written from the binary and `datem(M)`: it shows the date of the clock, asks for the date (MM/DD/YY or DD-mon-YY, or an
empty line) and the time (HH:MM), checks them and executes `/bin/date MMDDhhmmYY`; a SIGALRM after 2 minutes without
the first answer ends it ("Timeout"). Built by ccv1 with libc-v6 (clrerr added for it, owner 2026-11-30).
Byte-identical, measured 2026-11-30.

Forms the bytes decide: the parameters of date and tim copied into register variables; the order of the declarations
for the register slots of ccv1. The corpus: `tests.txt` (13 cases; /bin/date of the case is /bin/echo).
