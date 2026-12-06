# man: the source

`/usr/bin/man` of WEGA (man.c 1.10 09/28/83) is a C program of WEGA's own. System III and Plexus have the shell script
man.sh; no man.c of the unix-history-archive (1BSD .. 4.4BSD, V8, V10, Ultrix-3.1, SunOS, Minix, AUSAM) has its
messages, its section order "16M23457", neqn/eqn, view, getuid/setuid or -d. The BSD man (2.9BSD, 4.1cBSD) shares the
idea of the formatted pages and the message "Reformatting", nothing of the code.

`src/cmd/man.c` is reconstructed from the binary (2026-12-06): data, bss and the functions by their order and frames
(the names are guesses); the shipped cc, libc-v12. Two globals of 40 bytes are not used by the code (the bss of the
original has them: `args`, `buf`). Every function is equal masked but the section loop of manual (findings.json: popt
inverts our loop, 4 bytes); with it the data addresses of the strict comparison still lie 4 bytes off.
