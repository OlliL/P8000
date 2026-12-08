/*
 * queuer.h: the files and structures of the spooler (dqueuer, nq, xq). No source is known: the layouts are those the
 * binaries use (offsets, sizes); the names are guessed.
 */

#define QDIR	"/usr/spool/queuer"
#define CONFIG	"/usr/spool/queuer/config"
#define ACF	"/usr/spool/queuer/activeconfig"
#define REQDIR	"/usr/spool/queuer/requestdir/"
#define LOGFILE	"/usr/spool/queuer/logfile"
#define STATDIR	"/usr/spool/queuer/statusdir/"

/* the offset of a member: the difference of two addresses, as the sources write it (the compiler does not fold it) */
#define OFF(s, m)	((char *)&(s).m - (char *)&(s))

/* log severities */
#define FATAL	0
#define WARN	1
#define INFO	2

/* the head of the active configuration file (18 bytes); in memory the offsets of the file become pointers */
struct acfhdr {
	int	h_magic;		/* AMAGIC */
	int	h_pid;			/* the pid of dqueuer, locked while it runs */
	int	h_lock;			/* 4: locked by dqueuer */
	int	h_seq;			/* 6: the sequence number of the requests */
	int	h_count;		/* 8: the requests waiting */
	union {
		long	off;
		struct class *p;
	} h_class;			/* 0xa: the first device class */
	union {
		long	off;
		struct class *p;
	} h_other;			/* 0xe */
};
#define AMAGIC	0xAB00

/* the status of a device class in the status directory (6 bytes) */
struct cstat {
	int	cs_state;
	int	cs_prio;
	int	cs_select;
};

/* a device class (86 bytes) */
struct class {
	char	c_name[10];
	union {
		long	off;
		struct class *p;
	} c_next;			/* 0xa */
	union {
		long	off;
		struct device *p;
	} c_dev;			/* 0xe: its first device */
	char	c_stat[66];		/* 0x12: the name of its status file */
	char	*c_sp;			/* 0x54: the status read from it (6 bytes) */
};

/* a device (276 bytes) */
struct device {
	char	d_name[10];
	union {
		long	off;
		struct device *p;
	} d_next;			/* 0xa */
	char	d_stat[65];		/* 0xe: the name of its status file */
	char	d_dev[65];		/* 0x4f: the special file */
	char	d_back[65];		/* 0x90: the backend */
	char	d_opts[65];		/* 0xd1: the options of the backend */
	struct Dstat *d_sp;		/* 0x112: the status read from it */
};

/* the status of a device in the status directory (30 bytes): struct Dstat of <spool.h> */
typedef struct ippid {
	int	pide;			/* pid element */
	int	accesse;		/* access element */
} ippid;

struct Dstat {
	int	Dstatus;		/* 0 */
	int	Duid;
	char	Dform[9];		/* 4 */
	long	last_dispatched;	/* 0xe: when it was dispatched */
	int	retrys;			/* 0x12 */
	ippid	Dpid;			/* 0x14: the pid of the backend, locked while it runs */
	int	Dpgsdone;		/* 0x18 */
	int	Dseqn;			/* 0x1a: the sequence number of the request */
	int	Dpercentd;		/* 0x1c */
};

/* a request in a request file (470 bytes); the requests of a file are chained by rq_next */
struct request {
	int	rq_pid;			/* 0: the process that handles it (locked while it runs) */
	int	rq_lock;		/* 2 */
	char	rq_user[9];		/* 4 */
	char	rq_x0d[9];		/* 0xd */
	int	rq_x16;
	int	rq_x18;
	char	rq_cls[9];		/* 0x1a: the device class (destination "class:device") */
	char	rq_dev[9];		/* 0x23: the device */
	unsigned rq_b0 : 1;		/* 0x2c: switches */
	unsigned rq_b1 : 1;
	unsigned rq_b2 : 1;		/* the request is held */
	unsigned rq_b3 : 1;
	unsigned rq_b4 : 1;
	unsigned rq_b5 : 1;
	unsigned : 10;
	int	rq_seq;			/* 0x2e: the sequence number */
	int	rq_prio;		/* 0x30 */
	char	rq_x32[65];
	char	rq_x73[65];
	char	rq_xb4[130];		/* 0xb4: the working directory of nq */
	int	rq_state;		/* 0x136: 5 dispatched, 6 waiting */
	long	rq_dsptime;		/* 0x138 */
	char	rq_form[10];		/* 0x13c */
	long	rq_x146;
	int	rq_x14a;
	long	rq_x14c;
	char	rq_x150[65];
	char	rq_x191[65];
	long	rq_next;		/* 0x1d2: the offset of the next request, 0 at the end */
};

/* a list of names (tmp files) */
struct nlist {
	char	nl_name[66];
	struct nlist *nl_next;
};
