/* drv_ud.c - ud, the 8-bit part (src/uts/dev/ud.c): a stream to its model program (models/ud8.py), exclusive open */
#include "wega.h"

const Driver drv_ud = { "ud", backend_open, backend_close, drv_noioctl, NULL };
