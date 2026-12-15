/* ftime (sc 35): the time as time() gives it, Timezone -60 and Dstflag 0 of the kernel, the millisecond below 1000 */
struct timeb { long time; unsigned short millitm; short timezone; short dstflag; } tb;
long time();

main()
{
	long t;

	t = time((long *)0);
	printf("%d\n", ftime(&tb));
	printf("%d %d %d %d\n", tb.time >= t && tb.time <= t + 2, tb.millitm < 1000, tb.timezone, tb.dstflag);
	exit(0);
}
