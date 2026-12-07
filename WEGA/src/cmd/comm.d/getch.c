/* the second module of SEND (no SCCS line): getch and the buffers of substr and getn of SEND.c */
#include <stdio.h>

char	hbuf[4] = "";
char	nbuf[6] = "";

getch()
{
	return(getchar());
}
