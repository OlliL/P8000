/* drv_md.c - md, the hard disk (src/uts/dev/md.c): block and raw, the partitions md0..md4 by the minor. Today the
 * partition is the image of its model (increment 162 step 3: the partitions of one disk). */
#include "wega.h"

const Driver drv_md = { "md", backend_open, backend_close, drv_noioctl };
