/* LD_PRELOAD shim: report "ANBERNIC-keys" under a name the game has a profile for. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int ioctl(int fd, unsigned long req, ...)
{
    static int (*real)(int, unsigned long, ...);
    va_list ap;
    va_start(ap, req);
    void *arg = va_arg(ap, void *);
    va_end(ap);
    if (!real) real = (int (*)(int, unsigned long, ...))dlsym(RTLD_NEXT, "ioctl");
    int rc = real(fd, req, arg);
    /* EVIOCGNAME: read direction, type 'E', number 0x06 */
    if (rc >= 0 && (req & 0xffff) == 0x4506 && ((req >> 30) & 3) == 2) {
        size_t len = (req >> 16) & 0x3fff;
        const char *alias = getenv("GTASA_PAD_ALIAS");
        if (alias && *alias && len && !strncmp(arg, "ANBERNIC-keys", len)) {
            snprintf(arg, len, "%s", alias);
            fprintf(stderr, "[padalias] ANBERNIC-keys reported as %s\n", alias);
            rc = (int)strlen(arg) + 1;
        }
    }
    return rc;
}
