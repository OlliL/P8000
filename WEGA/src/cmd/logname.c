static char sccsid[] = "@[$]logname.c\t2.1  01/24/83 17:57:30 - 87wega3.2";
#include "stdio.h"
main() {
	char *name, *logname();
	name = logname();
	if (name == NULL) {
		fprintf (stderr, "LOGNAME not set\n");
		exit (1);
	}
	printf ("%s\n",name);
	exit (0);
}
