/* Top level of the orbit ladder for the descendants S = Qs/U of order 3^9 with |P_2(S)| = 3 of a parent of order 3^8
   (codimension 1; ladder3.g writes the nodes, cand3.g the data of the tier-1 filter filt3.h), the port of enum9.c,
   8 December 2026.  Points: p' (m x 1, the image of the adapted basis in Z = M/U = GF(3)), normalised by the first
   non-zero entry of the nucleus part = 1.  For each node (an orbit of truncated points, rows 1 .. m - F fixed) its
   stabiliser H acts on the F top coordinates c (rows m - F + 1 .. m) by affine maps c -> L c + t.  The translations
   among the generators span T (ladder3.g puts generators of the full translation part of H first); the orbits on
   F_3^F / T are found by breadth-first search.  Each orbit gives one descendant: U = left kernel of p = C^-1 p'.
   |Stab_{G_M}(U)| = |H| / (orbit size mod T * 3^dim T), so ord3p = K3P * 3'(|H|) / 3'(orbit size mod T) is the
   3'-part of |Aut(S)| (K3P = the 3'-part of |ker(Aut(Q) -> G_M)|); aut3 iff ord3p = 1.  detok (Lemma X2d; X2e is the
   same for dim Z = 1): every element of Stab_{G_M}(U) acts trivially on Z = M/U, from the parity of chi (the scalar
   of h on Z, from the node file) along the BFS tree.
   Modes:
     enum3 -c nodes [first last]              count the orbits only
     enum3 data nodes [first last]            tier 1 on every orbit; residual U to stdout as "R <m digits of p> <ord3p>[d]
                                              <node> <orbit size mod T> <residual candidate ids, comma-separated>"
     enum3 -s N data nodes [first last]       every N-th orbit as a sample line "S <k> <ord3p>[d] <m digits> 0" (cand3.g SMPIN)
     enum3 -p N data nodes [first last]       tier 1 on every N-th orbit only (rates)
   Statistics to stderr.  cc -O2 -march=native -o enum3 enum3.c */
#include <time.h>
#include "filt3.h"
#define MAXF 20
#define MAXG 256
static int L[MAXG][MAXF][MAXF], tv[MAXG][MAXF], isid[MAXG], cb[MAXG], ng, F;
static int Tb[MAXF][MAXF], Tp[MAXF], dT;
static int fr[MAXF], nf;
static void reduceT(int *v) { int i, k, c; for (i = 0; i < dT; i++) { c = v[Tp[i]]; if (c) for (k = 0; k < F; k++) v[k] = (v[k] + 9 - c * Tb[i][k]) % 3; } }
static void addT(const int *v) {
    int w[MAXF], k, i, p, inv, c;
    memcpy(w, v, sizeof w); reduceT(w);
    for (p = 0; p < F && !w[p]; p++);
    if (p == F) return;
    inv = w[p];
    for (k = 0; k < F; k++) w[k] = w[k] * inv % 3;
    for (i = 0; i < dT; i++) { c = Tb[i][p]; if (c) for (k = 0; k < F; k++) Tb[i][k] = (Tb[i][k] + 9 - c * w[k]) % 3; }
    memcpy(Tb[dT], w, sizeof w); Tp[dT] = p; dT++;
}
static long long encode(const int *v) { int i; long long x = 0; for (i = nf - 1; i >= 0; i--) x = 3 * x + v[fr[i]]; return x; }
static void decode(long long x, int *v) { int i; memset(v, 0, MAXF * sizeof(int)); for (i = 0; i < nf; i++) { v[fr[i]] = (int)(x % 3); x /= 3; } }
static unsigned long long part3prime(unsigned long long x) { while (x && x % 3 == 0) x /= 3; return x; }
int main(int argc, char **argv) {
    FILE *f; static char line[1 << 16]; int ai = 1, count = 0, i, j, k, m, nN, ker3, node = 0, first = 1, last = 1 << 30, a;
    long long severy = 0, sctr = 0, pevery = 0, pctr = 0, expect, nnodes; unsigned long long gmord, k3p = 0; int nh;
    long long totorb = 0, totpts = 0, nres = 0, ncomp = 0, ncand = 0, naut3 = 0, nres_aut3 = 0, ntest = 0, ntest_aut3 = 0;
    long whyc[R_NONE + 1] = { 0 };
    int PIDh, PORDh; v3 Crow[64]; int P0[64];
    uint64_t *vis = NULL, *par = NULL; long long *queue = NULL; long long qcap = 0; long long ndetok = 0;
    static int cid[100000], seen[100000]; int stamp = 0; long long ndup = 0;
    clock_t c0 = clock();
    if (argc > 1 && !strcmp(argv[1], "-c")) { count = 1; ai = 2; }
    else if (argc > 2 && !strcmp(argv[1], "-s")) { severy = atoll(argv[2]); ai = 3; }
    else if (argc > 2 && !strcmp(argv[1], "-p")) { pevery = atoll(argv[2]); ai = 3; }
    if (argc < ai + (count ? 1 : 2)) { fprintf(stderr, "usage: enum3 [-c nodes | [-s N | -p N] data nodes] [first last]\n"); return 1; }
    if (!count) f9_load(argv[ai++]);
    f = fopen(argv[ai], "r"); if (!f) { perror(argv[ai]); return 1; }
    if (argc >= ai + 3) { first = atoi(argv[ai + 1]); last = atoi(argv[ai + 2]); }
    if (!fgets(line, sizeof line, f) || (nh = sscanf(line, "L3 %d %d %d %d %d %d %lld %lld %llu %llu", &PORDh, &PIDh, &m, &nN, &F, &ker3, &expect, &nnodes, &gmord, &k3p)) < 9) { fprintf(stderr, "bad header\n"); return 1; }
    if (nh < 10) { fprintf(stderr, "header without K3P\n"); return 1; }
    if (k3p != part3prime(k3p) || (k3p == 1) != (ker3 == 1)) { fprintf(stderr, "bad K3P\n"); return 1; }
    if (F > MAXF || m > 64) { fprintf(stderr, "F = %d or m = %d too large\n", F, m); return 1; }
    if (!count && (F9pid != PIDh || F9pord != PORDh || F9m != m || F9n != nN)) { fprintf(stderr, "data file does not match the nodes\n"); return 1; }
    a = m - F;
    { char dig[64 * 64 + 8];
      if (!fgets(line, sizeof line, f) || sscanf(line, "C %4100s", dig) != 1 || (int)strlen(dig) != m * m) { fprintf(stderr, "bad C line\n"); return 1; }
      for (i = 0; i < m; i++) { Crow[i].h = Crow[i].l = 0; for (j = 0; j < m; j++) v3set(&Crow[i], j, dig[m * i + j] - '0'); } }
    fprintf(stderr, "%d#%d: m = %d, n = %d, F = %d, KER3 = %d, K3P = %llu, %lld nodes, expected %lld orbits\n", PORDh, PIDh, m, nN, F, ker3, k3p, nnodes, expect);
    while (fgets(line, sizeof line, f)) {
        char dig[160], ord[64], chis[MAXG + 8]; int ngen, nn, chiknown = 0, chih = 0; unsigned long long ordH, p3H; long long npts, x, orbs = 0;
        if (line[0] != 'N') continue;
        if ((nn = sscanf(line, "N %159s %d %63s %263s", dig, &ngen, ord, chis)) != 4 || (int)strlen(dig) != m || ngen > MAXG || strlen(ord) > 19) { fprintf(stderr, "bad node line\n"); return 1; }
        /* "x<chi of each generator line>h<chi on all of H>" (chi = det on M/U: 1 or 2 = -1), absent in old node files */
        {
            if (chis[0] != 'x' || (int)strlen(chis) != ngen + 3 || chis[ngen + 1] != 'h') { fprintf(stderr, "bad chi token\n"); return 1; }
            chiknown = 1; chih = chis[ngen + 2] == '1';
            for (j = 0; j < ngen; j++) cb[j] = chis[1 + j] == '2';
        }
        ordH = strtoull(ord, NULL, 10); p3H = part3prime(ordH);
        node++;
        if (node > last) { node--; break; }
        for (i = 0; i < m; i++) P0[i] = dig[i] - '0';
        ng = ngen;
        for (j = 0; j < ngen; j++) {
            static char A[512], b[64];
            if (!fgets(line, sizeof line, f)) { fprintf(stderr, "bad generator line\n"); return 1; }
            if (F == 0) continue;
            if (sscanf(line, "G %500s %60s", A, b) != 2 || (int)strlen(A) != F * F || (int)strlen(b) != F) { fprintf(stderr, "bad generator line\n"); return 1; }
            for (i = 0; i < F; i++) for (k = 0; k < F; k++) L[j][i][k] = A[F * i + k] - '0';
            for (i = 0; i < F; i++) tv[j][i] = b[i] - '0';
        }
        if (node < first) continue;
        for (i = a; i < m; i++) if (P0[i]) { fprintf(stderr, "node %d: top rows not zero\n", node); return 1; }
        dT = 0;
        for (j = 0; j < (F ? ng : 0); j++) {
            isid[j] = 1;
            for (i = 0; i < F && isid[j]; i++) for (k = 0; k < F; k++) if (L[j][i][k] != (i == k)) { isid[j] = 0; break; }
            if (isid[j]) addT(tv[j]);
        }
        nf = 0; for (k = 0; k < F; k++) { int piv = 0; for (i = 0; i < dT; i++) if (Tp[i] == k) piv = 1; if (!piv) fr[nf++] = k; }
        if (nf > 18) { fprintf(stderr, "node %d: %d free coordinates\n", node, nf); return 1; }
        npts = 1; for (i = 0; i < nf; i++) npts *= 3;
        { size_t nw = (size_t)(npts + 63) / 64; free(vis); vis = calloc(nw, 8); free(par); par = NULL;
          if (chiknown && !chih && F > 0) par = calloc(nw, 8);   /* parity of chi along the BFS tree (Lemma X2d) */
          if (!vis || (chiknown && !chih && F > 0 && !par)) { fprintf(stderr, "out of memory\n"); return 1; } }
        totpts += npts;
        for (x = 0; x < npts; x++) {
            long long qh = 0, qt = 0, y; int v[MAXF], w[MAXF], aut3, conflict = 0, detok; unsigned long long p3q; long long ord3p;
            if (vis[x >> 6] >> (x & 63) & 1) continue;
            orbs++; vis[x >> 6] |= 1ULL << (x & 63);
            if (qcap < 1) { qcap = 1024; queue = malloc(qcap * sizeof(long long)); }
            queue[qt++] = x;
            while (qh < qt) {
                long long xv = queue[qh++]; int pv = par ? (int)(par[xv >> 6] >> (xv & 63) & 1) : 0;
                decode(xv, v);
                for (j = 0; j < ng; j++) {
                    if (isid[j]) continue;
                    for (i = 0; i < F; i++) { int s = tv[j][i]; for (k = 0; k < F; k++) s += L[j][i][k] * v[k]; w[i] = s % 3; }
                    reduceT(w); y = encode(w);
                    if (!(vis[y >> 6] >> (y & 63) & 1)) {
                        vis[y >> 6] |= 1ULL << (y & 63);
                        if (par && (pv ^ cb[j])) par[y >> 6] |= 1ULL << (y & 63);
                        if (qt == qcap) { qcap *= 2; queue = realloc(queue, qcap * sizeof(long long)); if (!queue) { fprintf(stderr, "out of memory\n"); return 1; } }
                        queue[qt++] = y;
                    } else {
                        if (par && !conflict && (int)(par[y >> 6] >> (y & 63) & 1) != (pv ^ cb[j])) conflict = 1;   /* a Schreier generator with chi = -1 */
                    }
                }
            }
            /* detok: chi = det on Z = M/U is trivial on Stab_H(U) (translations have chi = 1; for F = 0, Stab_H(U) = H) */
            detok = chiknown && (chih || (F > 0 && !conflict));
            if (count) continue;
            p3q = part3prime((unsigned long long)qt);
            if (p3H % p3q) { fprintf(stderr, "node %d: 3'-part of the orbit size does not divide |H|\n", node); return 1; }
            ord3p = (long long)(k3p * (p3H / p3q));
            aut3 = (ord3p == 1);
            naut3 += aut3; ndetok += detok && !aut3;
            if (severy && ++sctr % severy) continue;
            if (pevery && ++pctr % pevery) continue;
            {   /* the point P' and P = C^-1 P' */
                uctx u; v3 col; int nc, allok = 1, rescid[64], nrc = 0;
                decode(x, v);
                col.h = col.l = 0;
                for (i = 0; i < a; i++) v3set(&col, i, P0[i]);
                for (i = 0; i < F; i++) v3set(&col, a + i, v[i]);
                u.p[0].h = u.p[0].l = 0;
                for (i = 0; i < m; i++) v3set(&u.p[0], i, v3dot(Crow[i], col));
                if (severy) {
                    printf("S %lld %lld%s ", sctr / severy, ord3p, detok ? "d" : "");
                    for (i = 0; i < m; i++) printf("%d", v3get(u.p[0], i));
                    printf(" 0\n");
                    continue;
                }
                ntest++; ntest_aut3 += aut3;
                nc = f9_cands(&u, cid);
                if (nc < 0) { fprintf(stderr, "node %d: an x with k > KMAX\n", node); return 1; }
                if (F9ncu + F9ncl > 100000) { fprintf(stderr, "too many candidates\n"); return 1; }
                stamp++;
                for (i = 0; i < nc; i++) {
                    verdict vd;
                    if (seen[cid[i]] == stamp) { ndup++; continue; }   /* the same candidate again (another x or line) */
                    seen[cid[i]] = stamp;
                    vd = tier1(&F9C[cid[i]], &u, ord3p, detok, 15);
                    whyc[vd.why]++; ncand++;
                    if (vd.v == V_RES) {
                        int dup = 0, r;
                        allok = 0;
                        for (r = 0; r < nrc; r++) if (rescid[r] == cid[i]) dup = 1;
                        if (!dup && nrc < 64) rescid[nrc++] = cid[i];
                    }
                }
                if (allok) { ncomp++; continue; }
                nres++; nres_aut3 += aut3;
                printf("R ");
                for (i = 0; i < m; i++) printf("%d", v3get(u.p[0], i));
                printf(" %lld%s %d %lld ", ord3p, detok ? "d" : "", node, qt);
                for (i = 0; i < nrc; i++) printf(i ? ",%d" : "%d", rescid[i]);
                printf("\n");
            }
        }
        totorb += orbs;
    }
    fprintf(stderr, "%d#%d nodes %d..%d: orbits %lld, points mod T %lld", PORDh, PIDh, first, node, totorb, totpts);
    if (!count) {
        static const char *nm[] = { "Udrop", "Ucert", "rk", "nc", "kPhi", "kO1", "O1Z", "Z", "verb", "verbO", "iiiO", "iiiZ", "iiiV", "Mov1", "GCnc", "GCc", "GC3", "GC3t", "X1i", "X1ia", "GCo", "X2c", "X2d", "X2n", "X1ib", "X2e", "X2m", "kO1F", "kQ", "X1F", "kQn", "A5", "GLT", "res" };
        fprintf(stderr, ", aut3 %lld, trivial on Z (not aut3) %lld; tested %lld (aut3 %lld): complete in tier 1 %lld, residual %lld (aut3 %lld), %.1f distinct candidates per U (%.1f repeats), %.1f us per U; reasons",
                naut3, ndetok, ntest, ntest_aut3, ncomp, nres, nres_aut3, ntest ? (double)ncand / ntest : 0.0, ntest ? (double)ndup / ntest : 0.0, ntest ? 1e6 * (double)(clock() - c0) / CLOCKS_PER_SEC / ntest : 0.0);
        for (i = 0; i <= R_NONE; i++) if (whyc[i]) fprintf(stderr, " %s %ld", nm[i], whyc[i]);
    }
    fprintf(stderr, " (%.1f s)\n", (double)(clock() - c0) / CLOCKS_PER_SEC);
    if (first == 1 && node == nnodes) fprintf(stderr, "%s: all %lld nodes, %lld orbits, expected %lld\n", totorb == expect ? "COUNT OK" : "COUNT MISMATCH", nnodes, totorb, expect);
    return 0;
}
