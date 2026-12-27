/* Level 4 of the orbit ladder for the descendants of 729#425 (ladder425.g): for each node (a level-3 orbit) the
   stabiliser S3 acts on the 12 coordinates c of rows 6..9 (w, gam_a, gam_b, gam_c) by affine maps c -> L c + t.
   The pure translations among the generators (they include the kernel K) span T; the orbits of S3 on F_3^12 are
   computed on F_3^12 / T by breadth-first search.  For each orbit the representative P is tested by the filter
   (filt425.h); P with a non-zero mask is written to stdout as "<39 digits> <mask> <node> <orbit size mod T>".
   Usage: enum425 nodes425.txt [first_node last_node] > survivors; statistics to stderr. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "filt425.h"
#define MAXG 64
static int L[MAXG][12][12], tv[MAXG][12], ng;
static int Tb[12][12], Tp[12], dT;   /* RREF basis of T with pivots */
static int fr[12], nf;              /* free coordinates */
static int pw3[13];
static void reduceT(int *v) { int i, k, c; for (i = 0; i < dT; i++) { c = v[Tp[i]]; if (c) for (k = 0; k < 12; k++) v[k] = (v[k] + 3 * 3 - c * Tb[i][k]) % 3; } }
static void addT(int *v) {          /* add v to T (RREF) */
    int w[12], k, i, p, inv, c;
    memcpy(w, v, sizeof w); reduceT(w);
    for (p = 0; p < 12 && !w[p]; p++);
    if (p == 12) return;
    inv = w[p];  /* 1 or 2, its own inverse mod 3 */
    for (k = 0; k < 12; k++) w[k] = w[k] * inv % 3;
    for (i = 0; i < dT; i++) { c = Tb[i][p]; if (c) for (k = 0; k < 12; k++) Tb[i][k] = (Tb[i][k] + 9 - c * w[k]) % 3; }
    memcpy(Tb[dT], w, sizeof w); Tp[dT] = p; dT++;
}
static int encode(const int *v) { int i, x = 0; for (i = nf - 1; i >= 0; i--) x = 3 * x + v[fr[i]]; return x; }
static void decode(int x, int *v) { int i; memset(v, 0, 12 * sizeof(int)); for (i = 0; i < nf; i++) { v[fr[i]] = x % 3; x /= 3; } }
int main(int argc, char **argv) {
    FILE *f; char line[4096]; int P0[13], node = 0, first = 1, last = 1 << 30, i, j, k;
    long long totorb = 0, totpts = 0, nsurv = 0, cntbit[7] = { 0 }; int dThist[13] = { 0 };
    unsigned char *vis = NULL; int *queue = NULL;
    if (argc < 2) { fprintf(stderr, "usage\n"); return 1; }
    if (argc >= 4) { first = atoi(argv[2]); last = atoi(argv[3]); }
    f = fopen(argv[1], "r"); if (!f) { perror(argv[1]); return 1; }
    pw3[0] = 1; for (i = 1; i <= 12; i++) pw3[i] = 3 * pw3[i - 1];
    vis = malloc(pw3[12]); queue = malloc(pw3[12] * sizeof(int));
    f425_init(); lines_init();
    while (fgets(line, sizeof line, f)) {
        char dig[64]; int ngen, isid[MAXG], npts, x, orbs = 0; long long ordS;
        if (line[0] != 'N') continue;
        if (sscanf(line, "N %63s %d %lld", dig, &ngen, &ordS) != 3 || strlen(dig) != 39 || ngen > MAXG) { fprintf(stderr, "bad node line\n"); return 1; }
        node++;
        if (node > last) { node--; break; }
        for (i = 0; i < 13; i++) P0[i] = (dig[3*i] - '0') + 3 * (dig[3*i+1] - '0') + 9 * (dig[3*i+2] - '0');
        ng = ngen;
        for (j = 0; j < ngen; j++) {
            char a[256], b[64];
            if (!fgets(line, sizeof line, f) || sscanf(line, "G %255s %63s", a, b) != 2 || strlen(a) != 144 || strlen(b) != 12) { fprintf(stderr, "bad generator line\n"); return 1; }
            for (i = 0; i < 12; i++) for (k = 0; k < 12; k++) L[j][i][k] = a[12 * i + k] - '0';
            for (i = 0; i < 12; i++) tv[j][i] = b[i] - '0';
        }
        if (node < first || node > last) continue;
        dT = 0;
        for (j = 0; j < ng; j++) {
            isid[j] = 1;
            for (i = 0; i < 12 && isid[j]; i++) for (k = 0; k < 12; k++) if (L[j][i][k] != (i == k)) { isid[j] = 0; break; }
            if (isid[j]) addT(tv[j]);
        }
        dThist[dT]++;
        nf = 0; for (k = 0; k < 12; k++) { int piv = 0; for (i = 0; i < dT; i++) if (Tp[i] == k) piv = 1; if (!piv) fr[nf++] = k; }
        npts = pw3[nf]; memset(vis, 0, npts); totpts += npts;
        for (x = 0; x < npts; x++) {
            int qh = 0, qt = 0, v[12], w[12], y; G425 g; int mask;
            if (vis[x]) continue;
            orbs++; vis[x] = 1; queue[qt++] = x;
            while (qh < qt) {
                decode(queue[qh++], v);
                for (j = 0; j < ng; j++) {
                    if (isid[j]) continue;
                    for (i = 0; i < 12; i++) { int s = tv[j][i]; for (k = 0; k < 12; k++) s += L[j][i][k] * v[k]; w[i] = s % 3; }
                    reduceT(w); y = encode(w);
                    if (!vis[y]) { vis[y] = 1; queue[qt++] = y; }
                }
            }
            decode(x, v);
            memcpy(g.P, P0, sizeof g.P);
            for (i = 0; i < 4; i++) g.P[5 + i] = v[3*i] + 3 * v[3*i+1] + 9 * v[3*i+2];
            mask = f425_flags(&g);
            if (mask) {
                nsurv++;
                for (k = 0; k < 7; k++) if (mask >> k & 1) cntbit[k]++;
                for (i = 0; i < 13; i++) printf("%d%d%d", g.P[i] % 3, g.P[i] / 3 % 3, g.P[i] / 9);
                printf(" %d %d %d\n", mask, node, qt);
            }
        }
        totorb += orbs;
    }
    fprintf(stderr, "nodes %d (range %d..%d): orbits %lld, points mod T %lld, survivors %lld; bits", node, first, last, totorb, totpts, nsurv);
    for (k = 0; k < 7; k++) fprintf(stderr, " %lld", cntbit[k]);
    fprintf(stderr, "; dim T histogram");
    for (k = 0; k <= 12; k++) if (dThist[k]) fprintf(stderr, " %d:%d", k, dThist[k]);
    fprintf(stderr, "\n");
    return 0;
}
