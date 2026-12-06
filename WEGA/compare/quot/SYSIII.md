# quot against System III

`/usr/bin/quot` of WEGA: System III has no quot. Measured 2026-12-06.

## The source

- `usr/src/cmd/quot.c` of V7 (32V the same) with the SCCS line of WEGA `@[$]quot.c\t2.4 11/18/83 16:28:27 - 87wega3.2`
  in front, and the changes of WEGA:
  - the options by getopt ("nfc", `int optind; char *optarg;` as in System III ct.c); no file system: the usage; the
    default file system of V7 (dargv) is gone;
  - a table of 1000 users (NUID), found by uid (uidindex, the name guessed: the uid, or the first free slot with uid
    -1); the users of /etc/passwd from setpwent; more than 1000: "user table overflow";
  - the file systems of the command line are first looked up in /etc/mnttab (getnmount of df: _Nmount of /wega through
    /dev/kmem; a name equal to /dev/NAME, the device or the mount point is checked under /dev/NAME and blanked), the rest
    after that; the counts are cleared for each file system;
  - the messages "cannot open" and "read error" go to stderr; check closes the file system.
- Built by ccvm with the libc of the system (-lc). Every function but main is byte-identical.
- Open (partial): main: the layout of popt (the last loop not inverted, the return moved behind the usage, the body of
  the mnttab loop at the end), no source form found; the bss has 2 unreferenced bytes behind nfiles.
