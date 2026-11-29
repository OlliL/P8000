/* drv_mm.c - mm, the memory devices (src/uts/dev/mem.c): minor 0 mem (physical), 1 kmem (kernel), 2 null. Today each one
 * is the image (or host file) of its model (increment 162 step 4: the machine's memory). */
#include "wega.h"

const Driver drv_mm = { "mm", backend_open, backend_close, drv_noioctl, NULL };
