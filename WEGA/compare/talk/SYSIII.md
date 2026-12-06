# talk against System III

`/usr/bin/talk` of WEGA: System III has no talk; it is not the network talk of 4.2BSD but V7 write with a handshake.
Measured 2026-12-06.

## The source

- `usr/src/cmd/write.c` of V7 with the SCCS line of WEGA `@[$]talk.c\t1.2  07/24/82 03:20:58 - 87wega3.2` in front, and:
  - main prints "Please wait .... " and reads the terminal mode (gtty of 0) before anything else;
  - behind the head (three bells, as V7) it sets CBREAK (stty), prints "ready" and keeps the old flags for eof;
  - the loop reads one character at a time: the end of the input or ^D call eof; ESC sends a newline to the other side,
    ` \n<` to the own terminal and `>` in place of the ESC; the `!` shell escape of write is gone (ex stays, never called);
  - eof puts the terminal mode back (stty) before exit.
- The names of the terminal buffer and of the old flags are guessed: `ttybuf` and `oflags`; the bss order of the
  original is that of the PLZ assembler, and `ttyb` would come first (`host/recon/asorder.py`; `sgbuf`, `ttymode` fit too).
- Built by ccv0 ($(PLZ), oldv7) with libc-v1, byte-identical.
