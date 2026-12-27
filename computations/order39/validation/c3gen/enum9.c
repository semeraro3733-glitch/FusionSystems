/* Top level of the orbit ladder for the descendants S = Qs/U of order 3^9 with |P_2(S)| = 9 of a parent of order 3^7
   (ladder9.g writes the nodes, cand9.g the data of the tier-1 filter filt9.h), 8 December 2026.
   For each node (an orbit of truncated points P', rows 1 .. m - F/2 fixed) its stabiliser H acts on the F top
   coordinates c (rows m - F/2 + 1 .. m of P', row-major) by affine maps c -> L c + t.  The translations among the
   generators span T (ladder9.g puts generators of the full translation part of H first, so T is normalised by H);
   the orbits on F_3^F / T are found by breadth-first search.  Each orbit gives one descendant: U = left kernel of
   P = C^-1 P' (in the basis of the data file).  |Stab_{G_M}(U)| = |H| / (orbit size mod T * 3^dim T), so the 3'-part
   of |Aut(S)| = |Stab_{Aut(Q)}(U)| (3-group kernel) is ord3p = K3P * 3'(|H|) / 3'(orbit size mod T), with K3P the
   3'-part of |ker(Aut(Q) -> G_M)| (header field 11; if absent, 1 when KER3 and unknown (ord3p = 0) otherwise).
   Aut(S) is a 3-group (aut3) iff ord3p = 1.
   Modes:
     enum9 -c nodes [first last]              count the orbits only
     enum9 data nodes [first last]            tier 1 on every orbit; the U not decided ("residual") are written to
                                              stdout as "R <2m digits of P, row-major> <ord3p>[d] <node> <orbit size mod T>
                                              <residual candidate ids, comma-separated>" (suffix d: every element of
                                              Stab_{G_M}(U) has determinant 1 on Z = M/U, for Lemma X2d; found by the
                                              parity of chi = det along the BFS tree, chi from the node file)
     enum9 -s N data nodes [first last]       every N-th orbit as a sample line "S <k> <ord3p>[d]r<refl> <2m digits> 0"
                                              (for cand9.g with SMPIN; refl as below, 15 if unknown), no tier 1
     enum9 -p N data nodes [first last]       tier 1 on every N-th orbit only (rates), residual lines as above
   Lemma X2e: refl = the set of lines l of Z (bit i for line i: (1,0), (1,1)... as LAMZ in ladder9.g) such that some
   element of Stab_{G_M}(U) acts on Z (z -> z A, z = v P) as a reflection (determinant -1) with (-1)-eigenline l.
   The node file gives A_h for the generator lines (token "a..r<rH>"); A is a homomorphism on H and the action on the
   points is a right action, so for the breadth-first tree (w(y) = w(x) h_j) the Schreier generator of a non-tree
   edge x -> y = x h_j has A = A_w(x) A_j A_w(y)^-1.  Translations have A = +-1, central; with the Schreier generators
   they generate the image A_Z of Stab_{G_M}(U) on Z.  Node files without the token: refl = 15 (X2e off).
   Statistics to stderr.  cc -O2 -march=native -o enum9 enum9.c */
#include <time.h>
#include "filt9.h"
#define MAXF 20
#define MAXG 256
static int L[MAXG][MAXF][MAXF], tv[MAXG][MAXF], isid[MAXG], cb[MAXG], Aj[MAXG], ng, F;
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
/* GL_2(3): a matrix [[a, b], [c, d]] as a + 3 b + 9 c + 27 d (0 .. 80); tables for the invertible ones */
static unsigned char G2mul[81][81], G2inv[81]; static signed char G2det[81], G2rl[81];
static int g2mat(int e, int i, int j) { int k = 2 * i + j; while (k--) e /= 3; return e % 3; }
static int g2enc(int a, int b, int c, int d) { return a + 3 * b + 9 * c + 27 * d; }
static void g2init(void) {
    int x, y, i, j, k; static const int LZ[4][2] = { { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, 2 } };
    for (x = 0; x < 81; x++) {
        G2det[x] = (signed char)((g2mat(x, 0, 0) * g2mat(x, 1, 1) + 2 * g2mat(x, 0, 1) * g2mat(x, 1, 0)) % 3);
        G2rl[x] = -1;
        if (G2det[x] == 2) for (i = 0; i < 4; i++) {   /* (-1)-eigenline of a reflection: l A = -l (row vector) */
            int u0 = (LZ[i][0] * g2mat(x, 0, 0) + LZ[i][1] * g2mat(x, 1, 0)) % 3, u1 = (LZ[i][0] * g2mat(x, 0, 1) + LZ[i][1] * g2mat(x, 1, 1)) % 3;
            if (u0 == (3 - LZ[i][0]) % 3 && u1 == (3 - LZ[i][1]) % 3) G2rl[x] = (signed char)i;
        }
    }
    for (x = 0; x < 81; x++) for (y = 0; y < 81; y++) {
        int m[2][2];
        for (i = 0; i < 2; i++) for (j = 0; j < 2; j++) { m[i][j] = 0; for (k = 0; k < 2; k++) m[i][j] += g2mat(x, i, k) * g2mat(y, k, j); m[i][j] %= 3; }
        G2mul[x][y] = (unsigned char)g2enc(m[0][0], m[0][1], m[1][0], m[1][1]);
    }
    for (x = 0; x < 81; x++) { G2inv[x] = 0; if (G2det[x]) for (y = 0; y < 81; y++) if (G2mul[x][y] == g2enc(1, 0, 0, 1)) G2inv[x] = (unsigned char)y; }
}
/* the subgroup of GL_2(3) generated by grp (n elements, closed) and g; returns the new size */
static int g2close(unsigned char *grp, int n, int g, unsigned char *in) {
    int i, j, added;
    if (in[g]) return n;
    grp[n++] = (unsigned char)g; in[g] = 1;
    do {
        added = 0;
        for (i = 0; i < n; i++) for (j = 0; j < n; j++) { int z = G2mul[grp[i]][grp[j]]; if (!in[z]) { in[z] = 1; grp[n++] = (unsigned char)z; added = 1; } }
    } while (added);
    return n;
}
static int g2refl(const unsigned char *grp, int n) { int i, r = 0; for (i = 0; i < n; i++) if (G2rl[grp[i]] >= 0) r |= 1 << G2rl[grp[i]]; return r; }

int main(int argc, char **argv) {
    FILE *f; static char line[1 << 16]; int ai = 1, count = 0, i, j, k, m, nN, ker3, node = 0, first = 1, last = 1 << 30, a;
    long long severy = 0, sctr = 0, pevery = 0, pctr = 0, expect, nnodes; unsigned long long gmord, k3p = 0; int nh;
    long long totorb = 0, totpts = 0, nres = 0, ncomp = 0, ncand = 0, naut3 = 0, nres_aut3 = 0, ntest = 0, ntest_aut3 = 0;
    long whyc[R_NONE + 1] = { 0 };
    int PIDh, PORDh; v3 Crow[64]; int P0[64][2];
    uint64_t *vis = NULL, *par = NULL; long long *queue = NULL; long long qcap = 0; long long ndetok = 0;
    unsigned char *amat = NULL; long long nreflk = 0, nrefl0 = 0;
    static int cid[100000], seen[100000]; int stamp = 0; long long ndup = 0;
    clock_t c0 = clock();
    g2init();
    if (argc > 1 && !strcmp(argv[1], "-c")) { count = 1; ai = 2; }
    else if (argc > 2 && !strcmp(argv[1], "-s")) { severy = atoll(argv[2]); ai = 3; }
    else if (argc > 2 && !strcmp(argv[1], "-p")) { pevery = atoll(argv[2]); ai = 3; }
    if (argc < ai + (count ? 1 : 2)) { fprintf(stderr, "usage: enum9 [-c nodes | [-s N] data nodes] [first last]\n"); return 1; }
    if (!count) f9_load(argv[ai++]);
    f = fopen(argv[ai], "r"); if (!f) { perror(argv[ai]); return 1; }
    if (argc >= ai + 3) { first = atoi(argv[ai + 1]); last = atoi(argv[ai + 2]); }
    if (!fgets(line, sizeof line, f) || (nh = sscanf(line, "H9 %d %d %d %d %d %d %lld %lld %llu %llu", &PORDh, &PIDh, &m, &nN, &F, &ker3, &expect, &nnodes, &gmord, &k3p)) < 9) { fprintf(stderr, "bad header\n"); return 1; }
    if (nh == 9) k3p = ker3 ? 1 : 0;
    if (k3p != part3prime(k3p) || (k3p == 1) != (ker3 == 1)) { fprintf(stderr, "bad K3P\n"); return 1; }
    if (F > MAXF || m > 64 || F % 2) { fprintf(stderr, "F = %d or m = %d too large\n", F, m); return 1; }
    if (!count && (F9pid != PIDh || F9pord != PORDh || F9m != m || F9n != nN)) { fprintf(stderr, "data file does not match the nodes\n"); return 1; }
    a = m - F / 2;
    { char dig[64 * 64 + 8];
      if (!fgets(line, sizeof line, f) || sscanf(line, "C %4100s", dig) != 1 || (int)strlen(dig) != m * m) { fprintf(stderr, "bad C line\n"); return 1; }
      for (i = 0; i < m; i++) { Crow[i].h = Crow[i].l = 0; for (j = 0; j < m; j++) v3set(&Crow[i], j, dig[m * i + j] - '0'); } }
    fprintf(stderr, "%d#%d: m = %d, n = %d, F = %d, KER3 = %d, K3P = %llu, %lld nodes, expected %lld orbits\n", PORDh, PIDh, m, nN, F, ker3, k3p, nnodes, expect);
    while (fgets(line, sizeof line, f)) {
        char dig[160], ord[64], chis[MAXG + 8], ats[4 * MAXG + 16]; int ngen, x2, nn, chiknown = 0, chih = 0, aknown = 0, rH = 15, rK = 0; unsigned long long ordH, p3H; long long npts, x, orbs = 0;
        unsigned char grpK[96], inK[81]; int nK = 0;
        if (line[0] != 'N') continue;
        if ((nn = sscanf(line, "N %159s %d %63s %263s %1039s", dig, &ngen, ord, chis, ats)) < 3 || (int)strlen(dig) != 2 * m || ngen > MAXG || strlen(ord) > 19) { fprintf(stderr, "bad node line\n"); return 1; }
        /* "a<4 digits of A_h per generator line>r<rH>" (Lemma X2e), absent in old node files */
        if (nn == 5) {
            char *rp = strchr(ats, 'r');
            if (ats[0] != 'a' || !rp || (int)(rp - ats) != 1 + 4 * ngen) { fprintf(stderr, "bad A token\n"); return 1; }
            aknown = 1; rH = atoi(rp + 1);
            for (j = 0; j < ngen; j++) { const char *q = ats + 1 + 4 * j; Aj[j] = g2enc(q[0] - '0', q[1] - '0', q[2] - '0', q[3] - '0'); if (!G2det[Aj[j]]) { fprintf(stderr, "singular A\n"); return 1; } }
        }
        /* "x<chi of each generator line>h<chi on all of H>" (chi = det on M/U: 1 or 2 = -1), absent in old node files */
        if (nn >= 4) {
            if (chis[0] != 'x' || (int)strlen(chis) != ngen + 3 || chis[ngen + 1] != 'h') { fprintf(stderr, "bad chi token\n"); return 1; }
            chiknown = 1; chih = chis[ngen + 2] == '1';
            for (j = 0; j < ngen; j++) cb[j] = chis[1 + j] == '2';
        }
        ordH = strtoull(ord, NULL, 10); p3H = part3prime(ordH);
        node++;
        if (node > last) { node--; break; }
        for (i = 0; i < m; i++) { P0[i][0] = dig[2 * i] - '0'; P0[i][1] = dig[2 * i + 1] - '0'; }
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
        for (i = a; i < m; i++) if (P0[i][0] || P0[i][1]) { fprintf(stderr, "node %d: top rows not zero\n", node); return 1; }
        dT = 0;
        for (j = 0; j < (F ? ng : 0); j++) {
            isid[j] = 1;
            for (i = 0; i < F && isid[j]; i++) for (k = 0; k < F; k++) if (L[j][i][k] != (i == k)) { isid[j] = 0; break; }
            if (isid[j]) addT(tv[j]);
        }
        if (aknown) {   /* A_K (translations: +-1) and a check of rH against the image of H */
            unsigned char grpH[96], inH[81]; int nH = 0;
            memset(inK, 0, sizeof inK); memset(inH, 0, sizeof inH);
            nK = g2close(grpK, 0, g2enc(1, 0, 0, 1), inK); nH = g2close(grpH, 0, g2enc(1, 0, 0, 1), inH);
            for (j = 0; j < (F ? ng : 0); j++) {
                nH = g2close(grpH, nH, Aj[j], inH);
                if (isid[j]) { if (Aj[j] != g2enc(1, 0, 0, 1) && Aj[j] != g2enc(2, 0, 0, 2)) { fprintf(stderr, "node %d: translation with A not +-1\n", node); return 1; } nK = g2close(grpK, nK, Aj[j], inK); }
            }
            rK = g2refl(grpK, nK);
            if (F > 0 && ng > 0 && g2refl(grpH, nH) != rH) { fprintf(stderr, "node %d: rH %d from the file, %d from the generators\n", node, rH, g2refl(grpH, nH)); return 1; }
        }
        nf = 0; for (k = 0; k < F; k++) { int piv = 0; for (i = 0; i < dT; i++) if (Tp[i] == k) piv = 1; if (!piv) fr[nf++] = k; }
        if (nf > 18) { fprintf(stderr, "node %d: %d free coordinates\n", node, nf); return 1; }
        npts = 1; for (i = 0; i < nf; i++) npts *= 3;
        { size_t nw = (size_t)(npts + 63) / 64; free(vis); vis = calloc(nw, 8); free(par); par = NULL; free(amat); amat = NULL;
          if (chiknown && !chih && F > 0) par = calloc(nw, 8);   /* parity of chi along the BFS tree (Lemma X2d) */
          if (aknown && rH && F > 0 && !count) amat = malloc((size_t)npts);   /* A_w(x) along the BFS tree (Lemma X2e) */
          if (!vis || (chiknown && !chih && F > 0 && !par) || (aknown && rH && F > 0 && !count && !amat)) { fprintf(stderr, "out of memory\n"); return 1; } }
        totpts += npts;
        for (x = 0; x < npts; x++) {
            long long qh = 0, qt = 0, y; int v[MAXF], w[MAXF], aut3, conflict = 0, detok, refl; unsigned long long p3q; long long ord3p;
            unsigned char grpZ[96], inZ[81]; int nZ = 0;
            if (vis[x >> 6] >> (x & 63) & 1) continue;
            orbs++; vis[x >> 6] |= 1ULL << (x & 63);
            if (amat) { memcpy(inZ, inK, sizeof inZ); memcpy(grpZ, grpK, nK); nZ = nK; amat[x] = (unsigned char)g2enc(1, 0, 0, 1); }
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
                        if (amat) amat[y] = G2mul[amat[xv]][Aj[j]];
                        if (qt == qcap) { qcap *= 2; queue = realloc(queue, qcap * sizeof(long long)); if (!queue) { fprintf(stderr, "out of memory\n"); return 1; } }
                        queue[qt++] = y;
                    } else {
                        if (par && !conflict && (int)(par[y >> 6] >> (y & 63) & 1) != (pv ^ cb[j])) conflict = 1;   /* a Schreier generator with chi = -1 */
                        if (amat && nZ < 48) { int sg = G2mul[G2mul[amat[xv]][Aj[j]]][G2inv[amat[y]]]; if (!inZ[sg]) nZ = g2close(grpZ, nZ, sg, inZ); }
                    }
                }
            }
            /* detok: chi = det on Z = M/U is trivial on Stab_H(U) (translations have chi = 1; for F = 0, Stab_H(U) = H) */
            detok = chiknown && (chih || (F > 0 && !conflict));
            if (count) continue;
            /* refl (Lemma X2e): the reflection lines of A_Z */
            if (!aknown) refl = 15;
            else if (F == 0) refl = rH;
            else if (!amat) refl = 0;
            else {
                int dk = 1; refl = g2refl(grpZ, nZ);
                for (i = 0; i < nZ; i++) if (G2det[grpZ[i]] != 1) dk = 0;
                if (chiknown && dk != detok) { fprintf(stderr, "node %d: detok %d from chi, %d from A\n", node, detok, dk); return 1; }
            }
            if (aknown) { nreflk++; nrefl0 += (refl == 0); }
            p3q = part3prime((unsigned long long)qt);
            if (p3H % p3q) { fprintf(stderr, "node %d: 3'-part of the orbit size does not divide |H|\n", node); return 1; }
            ord3p = (long long)(k3p * (p3H / p3q));
            aut3 = (ord3p == 1);
            naut3 += aut3; ndetok += detok && !aut3;
            if (severy && ++sctr % severy) continue;
            if (pevery && ++pctr % pevery) continue;
            {   /* the point P' and P = C^-1 P' */
                uctx u; v3 col[2]; int nc, allok = 1, rescid[64], nrc = 0;
                decode(x, v);
                col[0].h = col[0].l = col[1].h = col[1].l = 0;
                for (i = 0; i < a; i++) { v3set(&col[0], i, P0[i][0]); v3set(&col[1], i, P0[i][1]); }
                for (i = 0; i < F; i++) v3set(&col[i % 2], a + i / 2, v[i]);
                u.p[0].h = u.p[0].l = u.p[1].h = u.p[1].l = 0;
                for (i = 0; i < m; i++) { v3set(&u.p[0], i, v3dot(Crow[i], col[0])); v3set(&u.p[1], i, v3dot(Crow[i], col[1])); }
                if (severy) {
                    printf("S %lld %lld%sr%d ", sctr / severy, ord3p, detok ? "d" : "", refl);
                    for (i = 0; i < m; i++) printf("%d%d", v3get(u.p[0], i), v3get(u.p[1], i));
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
                    vd = tier1(&F9C[cid[i]], &u, ord3p, detok, refl);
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
                for (i = 0; i < m; i++) printf("%d%d", v3get(u.p[0], i), v3get(u.p[1], i));
                printf(" %lld%s %d %lld ", ord3p, detok ? "d" : "", node, qt);
                for (i = 0; i < nrc; i++) printf(i ? ",%d" : "%d", rescid[i]);
                printf("\n");
            }
        }
        (void)x2;
        totorb += orbs;
    }
    fprintf(stderr, "%d#%d nodes %d..%d: orbits %lld, points mod T %lld", PORDh, PIDh, first, node, totorb, totpts);
    if (!count) {
        static const char *nm[] = { "Udrop", "Ucert", "rk", "nc", "kPhi", "kO1", "O1Z", "Z", "verb", "verbO", "iiiO", "iiiZ", "iiiV", "Mov1", "GCnc", "GCc", "GC3", "GC3t", "X1i", "X1ia", "GCo", "X2c", "X2d", "X2n", "X1ib", "X2e", "X2m", "kO1F", "kQ", "X1F", "kQn", "A5", "GLT", "res" };
        fprintf(stderr, ", aut3 %lld, det 1 on Z (not aut3) %lld, A_Z known %lld (no reflection %lld); tested %lld (aut3 %lld): complete in tier 1 %lld, residual %lld (aut3 %lld), %.1f distinct candidates per U (%.1f repeats), %.1f us per U; reasons",
                naut3, ndetok, nreflk, nrefl0, ntest, ntest_aut3, ncomp, nres, nres_aut3, ntest ? (double)ncand / ntest : 0.0, ntest ? (double)ndup / ntest : 0.0, ntest ? 1e6 * (double)(clock() - c0) / CLOCKS_PER_SEC / ntest : 0.0);
        for (i = 0; i <= R_NONE; i++) if (whyc[i]) fprintf(stderr, " %s %ld", nm[i], whyc[i]);
    }
    fprintf(stderr, " (%.1f s)\n", (double)(clock() - c0) / CLOCKS_PER_SEC);
    if (first == 1 && node == nnodes) fprintf(stderr, "%s: all %lld nodes, %lld orbits, expected %lld\n", totorb == expect ? "COUNT OK" : "COUNT MISMATCH", nnodes, totorb, expect);
    return 0;
}
