static char sccsid[] = "@[$]update.c\t1.2  03/31/83 12:05:52 - 87wega3.2";
/*
 * Update the file system every 30 seconds.
 * For cache benefit, open certain system directories.
 */

#include <signal.h>

/*
 * update - flush the buffers of the file systems every 30 seconds (written from /etc/update of WEGA, no source known;
 * the form of the update of V7 and System III: the directories kept open, sync from the alarm)
 */
char *dirs[] = { "/bin", "/usr", "/usr/bin", 0, };

main()
{
	char **p;
	int i;

	if(fork())
		exit(0);
	close(0);
	close(1);
	close(2);
	for(p = dirs; *p; p++)
		open(*p, 0);
	for (i = 1; i < 20; i++)
		signal(i, 1);
	dosync();
	for(;;)
		pause();
}

dosync()
{
	sync();
	signal(SIGALRM, dosync);
	alarm(30);
}
