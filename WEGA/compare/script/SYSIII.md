# script against System III

`/usr/bin/script` of WEGA: System III has no script. Measured 2026-12-06.

## The source

- `usr/src/cmd/script.c` of 3BSD (both "Fork failed" messages; 4BSD has one) with the SCCS line of WEGA
  `@[$]script.c\t1.2  07/24/82 02:58:25 - 87wega3.2` in front, and the changes of WEGA:
  - the test of a nested script is gone (no ttyname: tty stays 0, so fixtty and done change no terminal); its message
    stays in the data: `if (tty < 0)` of the unsigned pointer is dropped by the compiler, the string remains;
  - the shell is the shell of the user in /etc/passwd: `retval = getpw(getuid(), pwbuf)`, getshell skips six colons and
    gives the part behind the last `/`; doshell ignores SIGINT, makes a copy of the environment with IGNOREEXIT=1
    (newenv), sets environ to it and calls `execlp(shell, shell, "-i", 0, env)` (found in PATH);
  - -n and -s are gone (-S, -q, -a stay); done makes the file mode 0644 (3BSD 0664) and calls exit(0).
- Names guessed: getshell, newenv, retval, env (retval and env by the bss order of the PLZ assembler, asorder.py).
- Built by ccv0 ($(PLZ), oldv7) with libc-v1 and getpw 0_1 (ccv0) in front of rew, execlp 0_1 (the execlp.s before 2.2:
  `inc r15,#10`) and execvp in front of ctime, rindex 0_2 (ccv0p) behind index.
- `struct sgttyb ttyb;` (with `<sgtty.h>`) is declared and not used: the original has 6 bytes of bss between ttn and
  tty; the name is guessed (the PLZ order puts ttyb, tbuf or temp there). Byte-identical.
