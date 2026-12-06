static char sccsid[] = "@[$]whoami.c\t1.2  11/18/83 15:04:40 - 87wega3.2";
#include <pwd.h>
/*
 * whoami
 */
struct	passwd *getpwuid();

main()
{
	register struct passwd *pp;
	int uid;

	uid = getuid();
	pp = getpwuid(uid);
	if (pp == 0) {
		printf("/etc/passwd file is corrupt\n");
		exit(1);
	}
	printf("%s\n", pp->pw_name);
	exit(0);
}
