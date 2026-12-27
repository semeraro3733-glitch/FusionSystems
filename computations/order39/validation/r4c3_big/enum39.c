/* Top level of the orbit ladder for the descendants of 729#PID (PID = 469, 453, 440) with |P_2(S)| = 27 (ladder39.g):
   for each node (a level-1 orbit: nucleus rows 1..4 and cube rows 9..12 fixed) the stabiliser acts on the 12
   coordinates c of the correction rows 5..8 by affine maps c -> L c + t.  The pure translations among the generators
   (they include the kernel K) span T; the orbits on F_3^12 / T are found by breadth-first search.  Each orbit
   representative P is tested by the filter (filt39.h); P with a non-zero mask is written to stdout as
   "<36 digits> <mask> <node> <orbit size mod T>".  Nodes rejected by f39_node (no completion can be flagged) are only
   counted.  With -c nothing is tested (all orbits counted, none written).
   With -s N every N-th orbit is written with its mask (also 0): a uniform sample for soundness controls.
   Usage: enum39 [-c | -s N] PID nodes<PID>.txt [first_node last_node] > survivors; statistics to stderr.  8 December 2026. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "filt39.h"
#define MAXG 64
static int L[MAXG][12][12], tv[MAXG][12], ng;
static int Tb[12][12], Tp[12], dT;
static int fr[12], nf;
static int pw3[13];
static void reduceT(int *v) { int i, k, c; for (i = 0; i < dT; i++) { c = v[Tp[i]]; if (c) for (k = 0; k < 12; k++) v[k] = (v[k] + 9 - c * Tb[i][k]) % 3; } }
static void addT(int *v) {
    int w[12], k, i, p, inv, c;
    memcpy(w, v, sizeof w); reduceT(w);
    for (p = 0; p < 12 && !w[p]; p++);
    if (p == 12) return;
    inv = w[p];
    for (k = 0; k < 12; k++) w[k] = w[k] * inv % 3;
    for (i = 0; i < dT; i++) { c = Tb[i][p]; if (c) for (k = 0; k < 12; k++) Tb[i][k] = (Tb[i][k] + 9 - c * w[k]) % 3; }
    memcpy(Tb[dT], w, sizeof w); Tp[dT] = p; dT++;
}
static int encode(const int *v) { int i, x = 0; for (i = nf - 1; i >= 0; i--) x = 3 * x + v[fr[i]]; return x; }
static void decode(int x, int *v) { int i; memset(v, 0, 12 * sizeof(int)); for (i = 0; i < nf; i++) { v[fr[i]] = x % 3; x /= 3; } }
int main(int argc, char **argv) {
    FILE *f; char line[4096]; int P0[12], node = 0, first = 1, last = 1 << 30, i, j, k, count = 0, ai = 1, pid;
    long long totorb = 0, totpts = 0, nsurv = 0, skipped = 0, cntbit[8] = { 0 }; int dThist[13] = { 0 }, nodesk = 0;
    unsigned char *vis; int *queue;
    long long severy = 0, sctr = 0;
    if (argc > 1 && !strcmp(argv[1], "-c")) { count = 1; ai = 2; }
    else if (argc > 2 && !strcmp(argv[1], "-s")) { severy = atoll(argv[2]); ai = 3; }
    if (argc < ai + 2) { fprintf(stderr, "usage: enum39 [-c] PID nodes [first last]\n"); return 1; }
    pid = atoi(argv[ai]);
    if (argc >= ai + 4) { first = atoi(argv[ai + 2]); last = atoi(argv[ai + 3]); }
    f = fopen(argv[ai + 1], "r"); if (!f) { perror(argv[ai + 1]); return 1; }
    pw3[0] = 1; for (i = 1; i <= 12; i++) pw3[i] = 3 * pw3[i - 1];
    vis = malloc(pw3[12]); queue = malloc(pw3[12] * sizeof(int));
    f39_init(pid);
    fprintf(stderr, "PID %d: %d isotropic planes\n", pid, nil);
    while (fgets(line, sizeof line, f)) {
        char dig[64]; int ngen, isid[MAXG], npts, x, orbs = 0, test; long long ordS;
        if (line[0] != 'N') continue;
        if (sscanf(line, "N %63s %d %lld", dig, &ngen, &ordS) != 3 || strlen(dig) != 36 || ngen > MAXG) { fprintf(stderr, "bad node line\n"); return 1; }
        node++;
        if (node > last) { node--; break; }
        for (i = 0; i < 12; i++) P0[i] = (dig[3*i] - '0') + 3 * (dig[3*i+1] - '0') + 9 * (dig[3*i+2] - '0');
        ng = ngen;
        for (j = 0; j < ngen; j++) {
            char a[256], b[64];
            if (!fgets(line, sizeof line, f) || sscanf(line, "G %255s %63s", a, b) != 2 || strlen(a) != 144 || strlen(b) != 12) { fprintf(stderr, "bad generator line\n"); return 1; }
            for (i = 0; i < 12; i++) for (k = 0; k < 12; k++) L[j][i][k] = a[12 * i + k] - '0';
            for (i = 0; i < 12; i++) tv[j][i] = b[i] - '0';
        }
        if (node < first || node > last) continue;
        for (i = 4; i < 8; i++) if (P0[i]) { fprintf(stderr, "node %d: correction rows not zero\n", node); return 1; }
        test = !count && f39_node(P0);
        if (!count && !test) nodesk++;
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
            int qh = 0, qt = 0, v[12], w[12], y, Pt[12], mask;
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
            if (severy) {   /* sample mode: every severy-th orbit with its mask (0 included) */
                if (++sctr % severy) continue;
                decode(x, v);
                memcpy(Pt, P0, sizeof Pt);
                for (i = 0; i < 4; i++) Pt[4 + i] = v[3*i] + 3 * v[3*i+1] + 9 * v[3*i+2];
                mask = test ? f39_flags(Pt) : 0;
                for (i = 0; i < 12; i++) printf("%d%d%d", Pt[i] % 3, Pt[i] / 3 % 3, Pt[i] / 9);
                printf(" %d %d %d\n", mask, node, qt);
                continue;
            }
            if (!test) { skipped++; continue; }
            decode(x, v);
            memcpy(Pt, P0, sizeof Pt);
            for (i = 0; i < 4; i++) Pt[4 + i] = v[3*i] + 3 * v[3*i+1] + 9 * v[3*i+2];
            mask = f39_flags(Pt);
            if (mask) {
                nsurv++;
                for (k = 0; k < 8; k++) if (mask >> k & 1) cntbit[k]++;
                for (i = 0; i < 12; i++) printf("%d%d%d", Pt[i] % 3, Pt[i] / 3 % 3, Pt[i] / 9);
                printf(" %d %d %d\n", mask, node, qt);
            }
        }
        totorb += orbs;
    }
    fprintf(stderr, "PID %d nodes %d (range %d..%d): orbits %lld, points mod T %lld, untested (node rejected) %lld in %d nodes, survivors %lld; bits",
            pid, node, first, last, totorb, totpts, skipped, nodesk, nsurv);
    for (k = 0; k < 8; k++) fprintf(stderr, " %lld", cntbit[k]);
    fprintf(stderr, "; dim T histogram");
    for (k = 0; k <= 12; k++) if (dThist[k]) fprintf(stderr, " %d:%d", k, dThist[k]);
    fprintf(stderr, "\n");
    return 0;
}
