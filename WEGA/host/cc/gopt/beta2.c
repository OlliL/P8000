/*
 * beta2.c - gopt: the beta table (segment 4): every temporary and every alias class gets an entry; the operands of the
 * quads are renumbered to it. Written from /lib/gopt (no source known); names guessed.
 */
static char sccsid[] __attribute__((unused)) = "@[$]beta2.c\t1.5  01/07/83 13:38:14 Copr. 1981 87wega3.2.";
#include "mfile2.h"


int betainit(void)
{
	struct quad *q;
	struct bt *t;
	int x, y, flag;
	int i;

	betatbl = (struct bt *)tabzalloc(0, 0, 5);
	maxtmp++;
	for (i = 0; i < maxtmp; i++)
		betanew(i);
	nbeta = maxtmp;
	for (q = qhead; q != 0; q = q->next) {
		if (q->c.b2 == OATEMP && ctpos[q->c.w4] == 1) {
			q = delquad(q);
			continue;
		}
		if (q->a.b2 == OATEMP)
			betaset(&q->a);
		if (q->b.b2 == OATEMP)
			betaset(&q->b);
		if (q->c.b2 == OATEMP)
			betaset(&q->c);
		flag = 0;
		switch (q->op) {
		case QADDR:
			flag = 1;
		/* fall through */
		case QINDEX:
			if (q->a.b2 == OABTEMP && bbit(q->a.w4, 11)) {
				if (q->b.b2 == OAICON || q->b.b2 == OALCON)
					flag = 1;
			}
		/* fall through */
		case QIDR:
		case QLOAD:
			if (q->a.b2 == OANAME) {
				x = almap(&q->a, q->op == QINDEX ? 3 : q->op);
				y = q->a.w4;
			} else if (q->a.b2 == OABTEMP) {
				x = betatbl[q->a.w4].x0;
				y = betatbl[q->a.w4].x1;
			} else
				continue;
			goto alloc;
		case QADDFLD:
		case QFIELD:
			if (q->a.b2 == OANAME) {
				x = almap(&q->a, q->op);
				y = q->a.w4;
			} else if (q->a.b2 == OABTEMP) {
				x = betatbl[q->a.w4].x0;
				y = betatbl[q->a.w4].x1;
			} else
				continue;
			if (q->a.b2 == OABTEMP && bbit(q->a.w4, 11))
				flag = 1;
			goto alloc;
		case QCOPY:
			if (q->a.b2 != OANAME || !ISPTR(q->a.w0))
				continue;
			x = almap(&q->a, q->op);
			y = q->a.w4;
			goto alloc;
		default:
			if (q->a.b2 == OABTEMP && q->c.b2 == OATEMP) {
				x = betatbl[q->a.w4].x0;
				y = betatbl[q->a.w4].x1;
				goto alloc;
			}
			if (q->b.b2 != OABTEMP || q->c.b2 != OATEMP)
				continue;
			x = betatbl[q->b.w4].x0;
			y = betatbl[q->b.w4].x1;
		}
	alloc:
		t = (struct bt *)tabzalloc((int)sizeof(struct bt), 10, 5);
		t->x0 = x;
		t->x1 = y;
		t->v.x[0] = q->c.w4;
		t->v.x[1] = -1;
		t->f.b.bopt = 0;
		t->f.b.b12 = 0;
		t->f.b.f15 = 0;
		t->f.b.fl = flag;
		t->f.b.f14 = 0;
		t->f.b.b10 = 0;
		q->c.b2 = OABTEMP;
		q->c.w4 = nbeta;
		nbeta++;
	}
	if (bdebug)
		betaprint();
	nbeta0 = nbeta;
	return 0;	/* host: the original has no return; nobody uses the result */
}

int betaset(struct qa *a)
{
	int i;

	for (i = maxtmp; i < nbeta; i++)
		if (betatbl[i].v.x[0] == a->w4) {
			a->b2 = OABTEMP;
			a->w4 = i;
			break;
		}
	return 0;	/* host: the original has no return; nobody uses the result */
}

int betanew(int n)
{
	struct bt *t;

	t = (struct bt *)tabzalloc((int)sizeof(struct bt), 10, 5);
	t->f.b.f14 = 1;
	t->f.b.f15 = 0;
	t->f.b.bopt = 0;
	t->f.b.b12 = 0;
	t->f.b.b10 = 0;
	t->v.x[0] = n;
	t->v.x[1] = -1;
	t->x0 = 0;
	t->x1 = 0;
	return 1;
}

int betaprint(void)
{
	int i;

	printf("BETA TABLE\n");
	for (i = 0; i < nbeta; i++) {
		printf("// (%d)", i);
		printf("variable = %s, ", ascii + symtab[betatbl[i].x1].nameoff);
		printf("aliaspos = %d, ", betatbl[i].x0);
		printf("tempno = %d, ", betatbl[i].v.x[0]);
		if (!bbit(i, 13))
			printf("boptimize = FALSE\n");
		else
			printf("boptimize = TRUE\n");
	}
	return 0;	/* host: the original has no return; nobody uses the result */
}

int isvarty(int x)
{
	if (x == 1 || x == 2 || x == 7)
		return 1;
	return 0;
}

int eqopnd(struct qa *a, struct qa *b)
{
	if (a->b2 == b->b2)
		if (a->w4 == b->w4)
			return 1;
	return 0;
}
