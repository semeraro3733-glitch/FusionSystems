/* compare grp39.h with GAP (arith39.txt from arith39.g) */
#include <stdio.h>
#include <string.h>
#include "grp39.h"
static void rd(const char *s, E39 *g) { int k; for (k = 0; k < 4; k++) g->a[k] = s[k] - '0'; for (k = 0; k < 2; k++) g->w[k] = s[4 + k] - '0'; for (k = 0; k < 3; k++) g->z[k] = s[6 + k] - '0'; }
static int eq(const E39 *a, const E39 *b) { return !memcmp(a, b, sizeof *a); }
int main(void) {
    char ps[64], gs[16], hs[16], ms[16], cs[16], ks[16]; int pid, n = 0, bad = 0;
    FILE *f = fopen("arith39.txt", "r");
    while (fscanf(f, "%d %63s %15s %15s %15s %15s %15s", &pid, ps, gs, hs, ms, cs, ks) == 7) {
        int P[12], l; S39 S; E39 g, h, m, c, k, r;
        for (l = 0; l < 12; l++) P[l] = (ps[3*l] - '0') + 3 * (ps[3*l+1] - '0') + 9 * (ps[3*l+2] - '0');
        s39_init(&S, pid, P);
        rd(gs, &g); rd(hs, &h); rd(ms, &m); rd(cs, &c); rd(ks, &k);
        r = g; e39_mul(&S, &r, &h); if (!eq(&r, &m)) { bad++; if (bad < 5) printf("mul %d %s %s %s\n", pid, gs, hs, ms); }
        e39_cube(&S, &g, &r); if (!eq(&r, &c)) { bad++; if (bad < 5) printf("cube %d %s %s\n", pid, gs, cs); }
        e39_comm(&S, &g, &h, &r); if (!eq(&r, &k)) { bad++; if (bad < 5) printf("comm %d %s %s %s\n", pid, gs, hs, ks); }
        n++;
    }
    printf("%d tests, %d failures\n", n, bad);
    return bad != 0;
}
