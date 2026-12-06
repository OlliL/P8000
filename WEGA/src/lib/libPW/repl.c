/*
	Replace each occurrence of `old' with `new' in `str'.
	Return `str'.
*/

repl(str,old,new)
char *str;
char old,new;
{
#ifdef SHIPPED
	char o[2], n[2];

	o[0] = old;
	o[1] = 0;
	n[0] = new;
	n[1] = 0;
	return(trnslat(str, o, n, str));
#else
	return(trnslat(str, &old, &new, str));
#endif
}
