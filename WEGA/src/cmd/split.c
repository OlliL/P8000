static char sccsid[] = "@[$]split.c\t1.4  07/24/82 03:07:27 - 87wega3.2";
#include <stdio.h>

/*
 * WEGA: the System III split with -c (count characters, not lines), the count as a long built from the digits of
 * the option, a message for an unknown key letter, and the output names stopped at "zz" (appended to from there on).
 */
long	count = 0;
int	fnumber;
char	fname[100];
char	*ifil;
char	*ofil;
FILE	*is;
FILE	*os;

main(argc, argv)
char *argv[];
{
	register i, c, f;
	long n;
	char *p;
	int iflg = 0;
	int zz = 0;
	int cflg = 0;

	for(i=1; i<argc; i++)
		if(argv[i][0] == '-') {
			p = argv[i];
			while(*p) {
				if(*p == '\0') {
					iflg = 1;
					break;
				}
				switch(*p) {

				case '-':
					break;

				case '0':
				case '1':
				case '2':
				case '3':
				case '4':
				case '5':
				case '6':
				case '7':
				case '8':
				case '9':
					count = count*10 + *p - '0';
					break;

				case 'c':
					cflg++;
					break;

				default:
					printf("split: Bad key character %c\n", *p);
				}
				p++;
			}
		}
		else if(iflg)
			ofil = argv[i];
		else {
			ifil = argv[i];
			iflg = 2;
		}
	if(iflg != 2)
		is = stdin;
	else
		if((is=fopen(ifil,"r")) == NULL) {
			fprintf(stderr,"cannot open input\n");
			exit(1);
		}
	if(ofil == 0)
		ofil = "x";
	if(count == 0)
		count = cflg ? 10000L : 1000L;

loop:
	f = 1;
	for(n=0; n<count; n++)
	do {
		c = getc(is);
		if(c == EOF) {
			if(f == 0)
				fclose(os);
			exit(0);
		}
		if(f) {
			for(f=0; ofil[f]; f++)
				fname[f] = ofil[f];
			fname[f++] = fnumber/26 + 'a';
			fname[f++] = fnumber%26 + 'a';
			if(fname[f-2] == 'z' && fname[f-1] == 'z')
				zz = 1;
			fname[f] = '\0';
			fnumber++;
			if(!zz)
				if((os=fopen(fname,"w")) == NULL) {
					fprintf(stderr,"Cannot create output\n");
					exit(1);
				}
			if(zz == 1) {
				fname[f-2] = 'z';
				fname[f-1] = 'z';
				if((os=fopen(fname,"a")) == NULL) {
					fprintf(stderr,"Cannot create output\n");
					exit(1);
				}
			}
			f = 0;
		}
		putc(c, os);
	} while(!cflg && c != '\n');
	fclose(os);
	goto loop;
}
