static char sccsid[] = "@[$]atrun.c\t1.3  07/23/82 18:03:40 - 87wega3.2";
/*
 * Run programs submitted by at.
 */
#include <stdio.h>
#include <sys/types.h>
#include <sys/dir.h>
#include <time.h>
#include <sys/stat.h>

# define DIR "/usr/spool/at"
# define PDIR	"past"
# define LASTF "/usr/spool/at/lasttimedone"

int	nowdate;
int	nowtime;
int	nowyear;
int	uniqno;		/* the name is a guess: a word of bss in the original that no code uses */
int	cshflag;
FILE	*fp;

main(argc, argv)
char **argv;
{
	struct stat stbuf;
	char c;
	int tt, day, year, uniq;
	struct direct dirent;
	char file[DIRSIZ+1];
	FILE *dirf;

	chdir(DIR);
	makenowtime();
	if ((dirf = fopen(".", "r")) == NULL) {
		fprintf(stderr, "Cannot read at directory\n");
		exit(1);
	}
	while (fread((char *)&dirent, sizeof(dirent), 1, dirf) == 1) {
		if (dirent.d_ino==0)
			continue;
		strncpy(file, dirent.d_name, DIRSIZ);
		file[DIRSIZ] = '\0';
		if (sscanf(file, "%2d.%3d.%4d.%2d", &year, &day, &tt, &uniq) != 4)
			continue;
		if (nowyear < year)
			continue;
		if (nowyear==year && nowdate < day)
			continue;
		if (nowyear==year && nowdate==day && nowtime < tt)
			continue;
		stat(file, &stbuf);
		if (stbuf.st_mode != 0100440) {
			fprintf(stderr, "atrun: Cannot execute at file, bad magic number.\n");
			unlink(file);
			continue;
		}
		fp = fopen(file, "r");
		c = getc(fp);
		cshflag = c == '#' ? 1 : 0;
		ungetc(c, fp);
		close(fp);
		run(file);
	}
	fclose(dirf);
	updatetime(nowtime);
	exit(0);
}

makenowtime()
{
	long t;
	struct tm *localtime();
	register struct tm *tp;

	time(&t);
	tp = localtime(&t);
	nowtime = tp->tm_hour*100 + tp->tm_min;
	nowdate = tp->tm_yday;
	nowyear = tp->tm_year;
}

updatetime(t)
{
	FILE *tfile;

	tfile = fopen(LASTF, "w");
	if (tfile == NULL) {
		fprintf(stderr, "can't write lastfile\n");
		exit(1);
	}
	fprintf(tfile, "%04d\n", t);
}

run(file)
char *file;
{
	struct stat stbuf;
	register pid, i;
	char sbuf[64];

	if (fork()!=0)
		return;
	for (i=0; i<15; i++)
		close(i);
	dup(dup(open("/dev/null", 0)));
	sprintf(sbuf, "/bin/mv %.14s %s", file, PDIR);
	system(sbuf);
	chdir(PDIR);
	if (stat(file, &stbuf) == -1)
		exit(3);
	setgid(stbuf.st_gid);
	setuid(stbuf.st_uid);
	if (pid = fork()) {
		if (pid == -1)
			exit(4);
		wait((int *)0);
		unlink(file);
		exit(0);
	}
	nice(3);
	if (cshflag == 1) {
		execl("/bin/csh", "csh", file, 0);
		execl("/usr/bin/csh", "csh", file, 0);
	} else {
		execl("/bin/sh", "sh", file, 0);
		execl("/usr/bin/sh", "sh", file, 0);
	}
	fprintf(stderr, "Can't execl shell\n");
	exit(5);
}
