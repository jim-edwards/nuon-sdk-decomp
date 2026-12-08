/* queue: singly linked queues of elements ordered by priority, the
   elements carved from one block of memory. Each element starts with the
   link and the priority; the queue is a pointer to its head. */

typedef struct QElem {
	struct QElem *next;
	int priority;
} QElem;

typedef struct Queue {
	QElem *head;
} Queue;

/* Links count elements of size bytes in mem into a list; 0 if the
   elements are too small to hold the link and priority. */
QElem *
QInitMem(void *mem, unsigned count, unsigned size)
{
	QElem *e = mem, *prev;
	unsigned i;

	if (size < sizeof(QElem))
		return 0;
	if (count == 0)
		return 0;
	for (i = 0; i < count - 1; i++) {
		prev = e;
		e = (QElem *) ((char *) e + size);
		prev->next = e;
		prev->priority = 0;
	}
	e->next = 0;
	e->priority = 0;
	return mem;
}

void
QInit(Queue *q, QElem *head)
{
	q->head = head;
}

/* Inserts e after every element of the same or lower priority. */
void
QAdd(Queue *q, QElem *e)
{
	QElem *head = q->head, *cur = head, *prev = 0;
	int priority = e->priority;

	while (cur != 0 && cur->priority - priority <= 0) {
		prev = cur;
		cur = cur->next;
	}
	if (prev == 0) {
		e->next = head;
		q->head = e;
	} else {
		e->next = cur;
		prev->next = e;
	}
}

/* Takes e out of q: 0, or -1 if it isn't there. */
int
QRemove(Queue *q, QElem *e)
{
	QElem *p;

	if (q->head == e) {
		q->head = e->next;
		e->next = 0;
		return 0;
	}
	for (p = q->head; p != 0; p = p->next)
		if (p->next == e)
			break;
	if (p == 0)
		return -1;
	p->next = e->next;
	e->next = 0;
	return 0;
}

QElem *
QGetHead(Queue *q)
{
	QElem *e = q->head;

	if (e != 0) {
		q->head = e->next;
		e->next = 0;
	}
	return e;
}

void
QPutHead(Queue *q, QElem *e)
{
	e->next = q->head;
	q->head = e;
}

int
QIsEmpty(Queue *q)
{
	return q->head == 0;
}
