#include <stdio.h>
#include "filt425.h"
int main(void) {   /* reads lines of 39 digits (P[0..12] as x0 x1 x2), prints flags */
    char buf[256];
    while (fgets(buf, sizeof buf, stdin)) {
        G425 g; int i;
        if (strlen(buf) < 39) continue;
        for (i = 0; i < 13; i++) g.P[i] = (buf[3*i] - '0') + 3 * (buf[3*i+1] - '0') + 9 * (buf[3*i+2] - '0');
        printf("%d\n", f425_flags(&g));
    }
    return 0;
}
