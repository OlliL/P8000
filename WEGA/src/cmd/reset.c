static char sccsid[] = "@[$]reset.c\t1.3  12/13/83 18:10:53 - 87wega3.2.";

/*
 * reset - set the teletype mode bits to be sensible
 *
 */
#include <termio.h>

main()
{
	struct termio buf;

	ioctl(2, TCGETA, &buf);

	buf.c_cc[VERASE] = CERASE;
	buf.c_cc[VKILL] = CKILL;
	buf.c_cc[VQUIT] = CQUIT;
	buf.c_cc[VINTR] = CINTR;
	buf.c_cc[VEOF] = CEOF;
	buf.c_cc[VEOL] = CNUL;
	buf.c_iflag = IGNBRK | ISTRIP | ICRNL | IXON;
	buf.c_oflag = OPOST | ONLCR | TAB3;
	buf.c_cflag &= CBAUD;
	buf.c_cflag |= (CS8 | CSTOPB | CREAD | HUPCL | CLOCAL);
	buf.c_lflag = ISIG | ICANON | ECHO | ECHOE | ECHOK | ECHONL;

	ioctl(2, TCSETA, &buf);
}
