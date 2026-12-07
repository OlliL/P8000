static char sccsid[] = "@[$]objsu.c	1.3  03/25/83 08:44:18 - 87wega3.2";

/*
 * objsu: deletes the leading underscore of the names in the symbol table of s.out files (objsu.1), and corrects the
 * symbol numbers of the relocation words for the names it drops. A binary of Zilog (ZEUS 3.21 the same); no source in
 * WEGA 3.1: written from the binary, the names are guesses.
 */

#include <stdio.h>
#include <s.out.h>

struct s_exec hdr;
struct s_nlist *sym;
FILE	*tfp, *fp;
int	nsym, idx, cnt;
int	*array;

main(argc, argv)
int argc;
char *argv[];
{
	register int i;
	char *tname;
	int r;

	if (argc < 2) {
		printf("Usage: objsu file_name ... \n");
		exit(2);
	}
	tname = mktemp("/tmp/suXXXXXX");
	if ((tfp = fopen(tname, "w+")) == NULL) {
		printf("Can't create temporary file\n");
		exit(2);
	}
	if (unlink(tname) == -1) {
		printf("Error upon unlinking temp file\n");
		exit(2);
	}
	for (i = 1; i < argc; i++)
		if ((r = objsu(argv[i])) > 1)
			break;
	if (fclose(tfp) == -1)
		printf("Error upon closing tfile\n");
	exit(r);
}

objsu(name)
char *name;
{
	long off, off2;
	int stripped;

	nsym = idx = cnt = 0;
	if ((fp = fopen(name, "r")) == NULL) {
		printf("Can't open %s\n", name);
		return(1);
	}
	if (fseek(fp, 0L, 0) == -1) {
		printf("Seek error\n");
		return(1);
	}
	if (fread(&hdr, sizeof hdr, 1, fp) != 1) {
		printf("Header read error\n");
		return(1);
	}
	if (!goodmagic(hdr.s_magic)) {
		printf("%s not in correct a.out format\n", name);
		return(1);
	}
	if ((array = (int *)calloc(hdr.s_syms / 14, 2)) == 0) {
		printf("Can't allocate relocation info update array");
		return(2);
	}
	stripped = hdr.s_flag & SF_STRIP;
	off = hdr.s_segt + sizeof hdr + (stripped ? 1 : 2) * hdr.s_imsize;
	if (fseek(fp, 0L, 0) == -1 || fseek(tfp, 0L, 0) == -1) {
		printf("Seek error\n");
		return(1);
	}
	if (!copy(name, fp, tfp, off)) {
		printf("Can't copy %s\n", name);
		return(1);
	}
	off2 = hdr.s_segt + sizeof hdr + (stripped ? 1 : 2) * hdr.s_imsize;
	fseek(fp, off2, 0);
	while (idx < hdr.s_syms / 14) {
		if (fread(sym, 14, 1, fp) != 1) {
			printf("Symbol read error\n");
			return(1);
		}
		if (sym->sn_name[0] & 0200) {
			if (!longsym())
				return(1);
		} else {
			if (!shortsym())
				return(1);
		}
	}
	if (cnt > 0) {
		if (!updhdr())
			return(1);
		if (!stripped)
			if (!updrel())
				return(1);
	}
	off = hdr.s_segt + sizeof hdr + hdr.s_syms + (stripped ? 1 : 2) * hdr.s_imsize;
	if (fclose(fp) == -1) {
		printf("Error upon closing %s\n", name);
		return(1);
	}
	if ((fp = fopen(name, "w")) == NULL) {
		printf("Can't write on %s\n", name);
		return(1);
	}
	if (fseek(fp, 0L, 0) == -1 || fseek(tfp, 0L, 0) == -1) {
		printf("Seek error\n");
		return(1);
	}
	if (!copy(name, tfp, fp, off)) {
		if (fclose(fp) == -1)
			return(2);
		return(1);
	}
	if (fclose(fp) == -1) {
		printf("Error upon closing %s\n", name);
		return(1);
	}
	return(0);
}

shortsym()
{
	register int i;

	array[idx] = cnt;
	nsym++;
	idx++;
	if (sym->sn_name[0] == '_' && strcmp(sym->sn_name, "_stkseg")) {
		for (i = 0; i < 7; i++)
			sym->sn_name[i] = sym->sn_name[i+1];
		sym->sn_name[7] = 0;
	}
	if (fwrite(sym, 14, 1, tfp) != 1) {
		printf("Short symbol write error");
		return(0);
	}
	return(1);
}

longsym()
{
	register int i;
	char *p;
	char len;
	int n;

	array[idx] = cnt;
	len = sym->sn_name[0] & 0177;
	n = (len - 8) / 14 + ((len - 8) % 14 ? 1 : 0);
	p = (char *)sym;
	p += 14;
	if (fread(p, 14, n, fp) != n) {
		printf("Long symbol read error");
		return(0);
	}
	sym->sn_name[len] = 0;
	nsym++;
	idx += n + 1;
	if (sym->sn_name[1] == '_') {
		if (len == 10) {
			cnt++;
			for (i = 0; i < 8; i++)
				sym->sn_name[i] = sym->sn_name[i+2];
			if (fwrite(sym, 14, 1, tfp) != 1) {
				printf("Long symbol write error");
				return(0);
			}
		} else if (len % 14 == 9) {
			cnt++;
			for (i = 1; i < len; i++)
				sym->sn_name[i] = sym->sn_name[i+1];
			len--;
			sym->sn_name[0] = len | 0200;
			if (fwrite(sym, 14, n, tfp) != n) {
				printf("Long symbol write error");
				return(0);
			}
		} else {
			for (i = 1; i < len; i++)
				sym->sn_name[i] = sym->sn_name[i+1];
			sym->sn_name[len] = 0;
			len--;
			sym->sn_name[0] = len | 0200;
			if (fwrite(sym, 14, n + 1, tfp) != n + 1) {
				printf("Long symbol write error");
				return(0);
			}
		}
	} else {
		if (fwrite(sym, 14, n + 1, tfp) != n + 1) {
			printf("Long symbol write error");
			return(0);
		}
	}
	return(1);
}

updhdr()
{
	if (fseek(tfp, 0L, 0) == -1 || fseek(fp, 0L, 0) == -1) {
		printf("Header update seek error\n");
		return(0);
	}
	if (fread(&hdr, sizeof hdr, 1, fp) != 1) {
		printf("Header update read error\n");
		return(0);
	}
	hdr.s_syms -= cnt * 14;
	if (fwrite(&hdr, sizeof hdr, 1, tfp) != 1) {
		printf("Header update write error\n");
		return(0);
	}
	return(1);
}

updrel()
{
	register int i;
	unsigned w;
	long off;

	off = (hdr.s_segt + sizeof hdr) + hdr.s_imsize;
	if (fseek(fp, off, 0) == -1 || fseek(tfp, off, 0) == -1) {
		printf("Relo update seek error\n");
		return(0);
	}
	for (i = 0; i < hdr.s_imsize / 2; i++) {
		if (fread(&w, 2, 1, fp) != 1) {
			printf("Relo update read error\n");
			return(0);
		}
		if (w & 010)
			w = (w >> 4) - array[w >> 4] << 4 | w & 017;
		if (fwrite(&w, 2, 1, tfp) != 1) {
			printf("Relo update write error\n");
			return(0);
		}
	}
	return(1);
}

copy(name, from, to, n)
char *name;
FILE *from, *to;
long n;
{
	char buf[512];
	int k;

	while (n) {
		k = n < 512 ? n : 512;
		n -= k;
		if (fread(buf, 1, k, from) < k) {
			printf("Unexpected EOF on %s\n", name);
			return(0);
		}
		if (fwrite(buf, 1, k, to) < k) {
			printf("Write error on %s\n", name);
			return(0);
		}
	}
	return(1);
}
