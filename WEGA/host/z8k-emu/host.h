/* host.h - the differences of the hosts (Linux, macOS) */
#ifndef HOST_H
#define HOST_H

#ifdef __APPLE__
/* macOS: other names of the host's struct stat times; no SIGPWR (SIGINFO is the host signal for WEGA's 19: a guess);
   devname() of <sys/stat.h> clashes with the device name table below */
#define st_atim st_atimespec
#define st_mtim st_mtimespec
#define st_ctim st_ctimespec
#ifndef SIGPWR
#define SIGPWR SIGINFO
#endif
#define devname z8k_devname
#endif

#endif
