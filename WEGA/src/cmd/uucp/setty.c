#include "uucp.h"
#define Version version	/* the symbol of the original is _version: the uucpdefs.h of setty.c spelled it in lower case */
#include "uucpdefs.h"
#undef Version
#include <utmp.h>

/*
 * setty.c: uusetty - give a line of uucp to init and take it back (WEGA, D. Gierth, 02/22/89); written from the binary
 * /usr/lib/uucp/uusetty (not stripped: the names of the functions,
 * the globals and of the object setty.o are its own).
 *
 *	uusetty tty !		when nobody is logged in on tty: the line "2:...:/etc/UGETTY tty speed" of /etc/inittab
 *				gets the action k (killed), the speed field "!"; init is told (init 2), /dev/tty gets mode 0666;
 *				then the line is made a respawn line "2:tty..." again. Exit status: the speed (0: none found).
 *	uusetty tty speed	the line of tty gets "c:/etc/UGETTY tty speed"; init 2.
 */
char	copyright[] = "D.Gierth      uusetty  02/22/89 ZFT-KEAW";
char	inittab[] = "/etc/inittab";
char	inittmp[] = "/etc/inittab.tmp";

main(argc, argv)
char **argv;
{
	struct utmp ut;
	int n, left, fd, i;
	char *p, *s;
	FILE *fi, *fo;
	char line[300];
	char buf[52];
	int status, ok;

	if (argv[2][0] == '!') {
		if ((fd = open("/etc/utmp", 0)) < 0)
			exit(0);
		for (;;) {
			for (left = sizeof ut, p = (char *)&ut; left > 0; left -= n, p += n)
				if ((n = read(fd, p, left)) <= 0)
					break;
			if (n <= 0)
				break;
			if (strcmp(argv[1], ut.ut_line) == 0) {
				if (ut.ut_name[0] == '\0')
					break;
				exit(0);
			}
		}
		close(fd);
		ok = 0;
		sprintf(buf, "/etc/UGETTY %s ", argv[1]);
		fi = fopen(inittab, "r");
		fo = fopen(inittmp, "w+");
		while ((s = fgets(line, 300, fi)) != NULL) {
			if (line[0] == '2' && strncmp(&line[7], buf, 16) == 0) {
				line[5] = 'k';
				line[17] = '1';
				ok = atoi(&line[24]);
				line[24] = '!';
			}
			fputs(line, fo);
		}
		fclose(fi);
		fclose(fo);
		if (ok == 0) {
			printf("tspeed==0\n");
			unlink(inittmp);
			exit(0);
		}
		mv();
		sprintf(buf, "/dev/%s", argv[1]);
		chmod(buf, 0666);
		if (fork() == 0) {
			execl("/etc/init", "init", "2", 0);
			exit(100);
		}
		wait(&status);
		sprintf(buf, "/etc/UGETT1 %s ", argv[1]);
		fi = fopen(inittab, "r");
		fo = fopen(inittmp, "w+");
		while ((s = fgets(line, 300, fi)) != NULL) {
			if (line[0] == '2' && strncmp(&line[7], buf, 16) == 0) {
				line[5] = ':';
				strcpy(&line[6], argv[1]);
				line[10] = '\n';
				line[11] = '\0';
			}
			fputs(line, fo);
		}
		fclose(fi);
		fclose(fo);
		mv();
		exit(ok);
	} else {
		fi = fopen(inittab, "r");
		fo = fopen(inittmp, "w+");
		while ((s = fgets(line, 300, fi)) != NULL) {
			if (strncmp(&line[6], argv[1], 4) == 0) {
				sprintf(buf, "c:/etc/UGETTY %s %s\n", argv[1], argv[2]);
				strcpy(&line[5], buf);
				line[26] = '\0';
			}
			fputs(line, fo);
		}
		fclose(fi);
		fclose(fo);
		mv();
		chmod(buf, 0622);
		if (fork() == 0) {
			execl("/etc/init", "init", "2", 0);
			exit(100);
		}
		exit(0);
	}
}

mv()
{
	unlink(inittab);
	link(inittmp, inittab);
	unlink(inittmp);
}
