#include <stdio.h>
#include "filt425_v3.h"
/* reads unit lines "idx digits mask ...", prints idx old new (old = version 2 flags, new = with the pattern32 skip in I.2-4) */
int main(void) {
    char buf[512];
    while (fgets(buf, sizeof buf, stdin)) {
        G425 g; int i, f2, f3; long idx; char dig[64];
        if (sscanf(buf, "%ld %63s", &idx, dig) != 2 || strlen(dig) != 39) continue;
        for (i = 0; i < 13; i++) g.P[i] = (dig[3*i] - '0') + 3 * (dig[3*i+1] - '0') + 9 * (dig[3*i+2] - '0');
        f3 = f425_flags(&g);
        printf("%ld %d\n", idx, f3);
    }
    return 0;
}
