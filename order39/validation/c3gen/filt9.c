/* Driver for tier 1 of the generic filter (filt9.h), 8 December 2026.
     filt9 -v cand9_<o>_<p>.dat cand9_<o>_<p>.smp   compare with the GAP prototype on its samples
     filt9 -r cand9_<o>_<p>.dat N SEED [ORD3P]       N random U (ORD3P = the 3'-part of |Aut(S)|, default 1 = Aut(S)
                                                   a 3-group, 0 = unknown): tier-1 statistics and time;
                                                   the sample field after k is ORD3P, with a suffix "d" if
                                                   Stab_{G_M}(U) has determinant 1 on M/U (Lemma X2d)
   cc -O2 -march=native -o filt9 filt9.c */
#include <time.h>
#include "filt9.h"

static const char *VS[3] = { "drop", "cert", "res" };
static int cid[100000];
static uint64_t rng = 88172645463325252ULL;
static uint64_t xs64(void) { rng ^= rng << 13; rng ^= rng >> 7; rng ^= rng << 17; return rng; }

int main(int argc, char **argv) {
    if (argc >= 4 && !strcmp(argv[1], "-v")) {
        FILE *f; char *buf, *nexttok; long nl = 0, nmis = 0, ncand = 0, nok = 0;
        f9_load(argv[2]);
        fprintf(stderr, "parent %d#%d: m = %d, n = %d, %d upper, %d lower candidates, %d x\n", F9pord, F9pid, F9m, F9n, F9ncu, F9ncl, F9nx);
        /* the whole sample file as one token stream: GAP may break lines inside strings (backslash, newline) or between arguments */
        {   long sz, r, w; f = fopen(argv[3], "r"); if (!f) { perror(argv[3]); return 1; }
            fseek(f, 0, SEEK_END); sz = ftell(f); fseek(f, 0, SEEK_SET);
            buf = malloc(sz + 1); if (fread(buf, 1, sz, f) != (size_t)sz) { fprintf(stderr, "read\n"); return 1; } buf[sz] = 0; fclose(f);
            for (r = w = 0; r < sz; r++) { if (buf[r] == '\\' && r + 1 < sz && buf[r + 1] == '\n') { r++; continue; } buf[w++] = buf[r]; }
            buf[w] = 0; }
        nexttok = strtok(buf, " \n");
        while (nexttok) {
            char *pd, *ot, *rp; int k, aut3, detok, refl, nt, nc, i, allok = 1; uctx u;
            if (strcmp(nexttok, "S")) { nexttok = strtok(NULL, " \n"); continue; }
            nl++;
            k = atoi(strtok(NULL, " \n")); ot = strtok(NULL, " \n"); aut3 = atoi(ot); detok = strchr(ot, 'd') != NULL;   /* "<ord3p>[d][r<refl>]" */
            rp = strchr(ot, 'r'); refl = rp ? atoi(rp + 1) : 15;
            pd = strtok(NULL, " \n"); nt = atoi(strtok(NULL, " \n"));
            if ((int)strlen(pd) != 2 * F9m) { fprintf(stderr, "bad P\n"); return 1; }
            u.p[0].h = u.p[0].l = u.p[1].h = u.p[1].l = 0;
            for (i = 0; i < F9m; i++) { v3set(&u.p[0], i, pd[2 * i] - '0'); v3set(&u.p[1], i, pd[2 * i + 1] - '0'); }
            nc = f9_cands(&u, cid);
            if (nc != nt) { printf("sample %d: %d candidates vs %d\n", k, nc, nt); nmis++; for (i = 0; i < nt; i++) strtok(NULL, " \n"); nexttok = strtok(NULL, " \n"); continue; }
            for (i = 0; i < nc; i++) {
                char *t = strtok(NULL, " \n"), *a, *b, rs[32]; int gid; verdict v;
                gid = atoi(t); a = strchr(t, ':') + 1; b = strchr(a, ':'); *b = 0; b++;
                v = tier1(&F9C[cid[i]], &u, aut3, detok, refl);
                reasonstr(v, rs);
                ncand++;
                if (gid != cid[i] || strcmp(a, VS[v.v]) ||
                    (strcmp(rs, b) && !(v.why == R_UDROP && (!strcmp(b, "self") || !strcmp(b, "type") || !strcmp(b, "rank") || !strcmp(b, "nc") || !strcmp(b, "kst0")))
                                   && !(v.why == R_UCERT && b[0] == 'V'))) {
                    printf("sample %d cand %d: C %d %s %s, GAP %d %s %s\n", k, i, cid[i], VS[v.v], rs, gid, a, b); nmis++;
                }
                if (v.v == V_RES) allok = 0;
            }
            nok += allok;
            nexttok = strtok(NULL, " \n");
        }
        printf("%ld samples, %ld candidates, %ld mismatches, %ld complete in tier 1\n", nl, ncand, nmis, nok);
        return nmis != 0;
    }
    if (argc >= 5 && (!strcmp(argv[1], "-r") || !strcmp(argv[1], "-R"))) {
        long N = atol(argv[3]), t, nok = 0, ncand = 0, nres = 0; int aut3 = argc > 5 ? atoi(argv[5]) : 1, i, j, hist = !strcmp(argv[1], "-R");
        static long rescnt[100000];
        long whyc[R_NONE + 1] = { 0 }; clock_t c0;
        /* -R data N seed aut3 out.smp K: also write the first K residual U as sample lines (no tokens) */
        FILE *wf = (hist && argc > 7) ? fopen(argv[6], "w") : NULL; int wk = (hist && argc > 7) ? atoi(argv[7]) : 0, nw = 0;
        f9_load(argv[2]);
        rng ^= (uint64_t)atol(argv[4]) * 0x9E3779B97F4A7C15ULL; for (i = 0; i < 10; i++) xs64();
        c0 = clock();
        for (t = 0; t < N; t++) {
            uctx u; int nc, allok = 1;
            do {
                v3 A[2];
                u.p[0].h = u.p[0].l = u.p[1].h = u.p[1].l = 0;
                for (i = 0; i < F9m; i++) for (j = 0; j < 2; j++) v3set(&u.p[j], i, (int)(xs64() % 3));
                /* U + N = M: the nucleus rows (first n) of P have rank 2 */
                A[0].h = A[0].l = A[1].h = A[1].l = 0;
                for (i = 0; i < F9n; i++) { v3set(&A[0], i, v3get(u.p[0], i)); v3set(&A[1], i, v3get(u.p[1], i)); }
                if (rankof(A, 2, F9n) == 2) break;
            } while (1);
            nc = f9_cands(&u, cid);
            if (nc < 0) { fprintf(stderr, "big x\n"); return 1; }
            for (i = 0; i < nc; i++) {
                verdict v = tier1(&F9C[cid[i]], &u, aut3, 0, 15);
                whyc[v.why]++; ncand++;
                if (v.v == V_RES) { allok = 0; nres++; rescnt[cid[i]]++; }
            }
            nok += allok;
            if (!allok && wf && nw < wk) {
                fprintf(wf, "S %d %d ", ++nw, aut3);
                for (i = 0; i < F9m; i++) fprintf(wf, "%d%d", v3get(u.p[0], i), v3get(u.p[1], i));
                fprintf(wf, " 0\n");
            }
        }
        if (wf) fclose(wf);
        printf("%d#%d: %ld random U (aut3 = %d): %ld complete in tier 1 (%.4f), %.1f candidates per U, %ld residual candidates, %.2f us per U\n",
               F9pord, F9pid, N, aut3, nok, (double)nok / N, (double)ncand / N, nres, 1e6 * (double)(clock() - c0) / CLOCKS_PER_SEC / N);
        { static const char *nm[] = { "Udrop", "Ucert", "rk", "nc", "kPhi", "kO1", "O1Z", "Z", "verb", "verbO", "iiiO", "iiiZ", "iiiV", "Mov1", "GCnc", "GCc", "GC3", "GC3t", "X1i", "X1ia", "GCo", "X2c", "X2d", "X2n", "X1ib", "X2e", "X2m", "kO1F", "kQ", "X1F", "kQn", "A5", "GLT", "res" };
          for (i = 0; i <= R_NONE; i++) if (whyc[i]) printf("  %s %ld", nm[i], whyc[i]);
          printf("\n"); }
        if (hist) {   /* the residual candidates, most frequent first */
            int k;
            for (k = 0; k < 25; k++) {
                long best = 0; int bi = -1;
                for (i = 0; i < F9ncu + F9ncl; i++) if (rescnt[i] > best) { best = rescnt[i]; bi = i; }
                if (bi < 0) break;
                { const cand_t *c = &F9C[bi];
                  printf("  cand %d (%s): %ld residual (%.4f per U)  normal %d idx %d Tab %d Tcyc %d r %d om %d kO %d nkp %d nkz %d nk2 %d\n", bi, bi < F9ncu ? "upper" : "lower",
                         best, (double)best / N, c->normal, c->idx, c->Tab, c->Tcyc, c->r, c->om, c->kO, c->nkp, c->nkz, c->nk2); }
                rescnt[bi] = -rescnt[bi];
            }
        }
        return 0;
    }
    fprintf(stderr, "usage: filt9 -v data samples | filt9 -r data N seed [aut3]\n");
    return 1;
}
