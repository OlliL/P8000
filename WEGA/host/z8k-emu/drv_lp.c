/* drv_lp.c - lp, the printer (src/uts/dev/lp.c): the device of its model, if a case gives one */
#include "wega.h"

const Driver drv_lp = { "lp", backend_open, backend_close, drv_noioctl, NULL };
