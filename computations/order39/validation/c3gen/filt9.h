/* Tier 1 of the generic filter for the descendants S = Qs/U of order 3^9 with |P_2(S)| = 9 of a parent Q of order
   3^7 (cand9.g writes the data, this is the C port of its function Tier1 and of LowerOf), 8 December 2026.
   U is given by P (m x 2 over GF(3), U = left kernel of P); vectors over GF(3) of length <= 64 are bitsliced:
   value 1 = bit in l, value 2 = bit in h. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

typedef struct { uint64_t h, l; } v3;
static inline v3 v3add(v3 x, v3 y) { v3 r; uint64_t t = (x.l | y.h) ^ (x.h | y.l); r.l = (x.h | y.h) ^ t; r.h = (x.l | y.l) ^ t; return r; }
static inline v3 v3neg(v3 x) { v3 r; r.h = x.l; r.l = x.h; return r; }
static inline v3 v3sub(v3 x, v3 y) { return v3add(x, v3neg(y)); }
static inline int v3get(v3 x, int i) { return ((x.l >> i) & 1) ? 1 : (((x.h >> i) & 1) ? 2 : 0); }
static inline void v3set(v3 *x, int i, int a) { uint64_t b = 1ULL << i; x->l &= ~b; x->h &= ~b; if (a == 1) x->l |= b; else if (a == 2) x->h |= b; }
static inline int v3zero(v3 x) { return !(x.h | x.l); }
static inline int v3dot(v3 x, v3 y) { int a = __builtin_popcountll((x.l & y.l) | (x.h & y.h)), b = __builtin_popcountll((x.l & y.h) | (x.h & y.l)); return (a + 2 * b) % 3; }
static inline v3 v3scale(v3 x, int a) { v3 z = { 0, 0 }; return a == 0 ? z : (a == 1 ? x : v3neg(x)); }

/* reduced row echelon form in place (rows of length ncol); returns the rank; rows 0..rank-1 have leading 1 with
   increasing pivots and the other rows are zero (as TriangulizedMat) */
static int rref(v3 *A, int n, int ncol) {
    int r = 0, c, i, j;
    for (c = 0; c < ncol && r < n; c++) {
        for (i = r; i < n && !v3get(A[i], c); i++);
        if (i == n) continue;
        if (i != r) { v3 t = A[i]; A[i] = A[r]; A[r] = t; }
        if (v3get(A[r], c) == 2) A[r] = v3neg(A[r]);
        for (j = 0; j < n; j++) if (j != r) { int a = v3get(A[j], c); if (a == 1) A[j] = v3sub(A[j], A[r]); else if (a == 2) A[j] = v3add(A[j], A[r]); }
        r++;
    }
    return r;
}
static int rankof(const v3 *A, int n, int ncol) { v3 B[64]; if (n == 0) return 0; memcpy(B, A, n * sizeof(v3)); return rref(B, n, ncol); }
/* left nullspace of A (n rows of length ncol, ncol + n <= 64): basis rows (length n) in K, returns the dimension */
static int nullspace(const v3 *A, int n, int ncol, v3 *K) {
    v3 B[64]; int i, r, k = 0, c, j;
    for (i = 0; i < n; i++) { B[i] = A[i]; v3set(&B[i], ncol + i, 1); }
    /* eliminate on the first ncol columns only */
    r = 0;
    for (c = 0; c < ncol && r < n; c++) {
        for (i = r; i < n && !v3get(B[i], c); i++);
        if (i == n) continue;
        if (i != r) { v3 t = B[i]; B[i] = B[r]; B[r] = t; }
        if (v3get(B[r], c) == 2) B[r] = v3neg(B[r]);
        for (j = r + 1; j < n; j++) { int a = v3get(B[j], c); if (a == 1) B[j] = v3sub(B[j], B[r]); else if (a == 2) B[j] = v3add(B[j], B[r]); }
        r++;
    }
    for (i = r; i < n; i++) { v3 x; x.h = B[i].h >> ncol; x.l = B[i].l >> ncol; K[k++] = x; }
    return k;
}

/* ------------------------------------------------------------------------------------------------------------- */
enum { ST_DROP = 0, ST_CERT = 1, ST_DEP = 2 };
#define NVERB 8
static const char *VNAMES[NVERB] = { "F", "D", "E3", "D2", "FE", "F3", "P2", "P3" };
typedef struct { int name, inM, nWm, nWO; v3 *Wm, *WO; } verb_t;
/* X1 by line invariants (T = 3^2): per line, the U-independent invariants and the data for E/Phi(E), Omega_1(Z(E)), Z(E) */
typedef struct { int inv0[6], s, zd0, ndl, q; v3 *NF, *TI, *MT, *DL, *GY, *NY; } line_t;
typedef struct {
    int status, normal, idx, Tab, Tcyc, safe, r, gam, ec, zbar, zphi, om, kO, nF, nverb, nk2, nkp, nkz, nln, x1u, ny, lq, nkf, nqm, nnq, nnf, ngt;
    line_t LN[4];
    v3 *F, *GC, *EC, *GZ, *GO, *KO, *GQ, *K2, *MU, *KP;
    v3 *YT, *YM;   /* Lemma X2 (T = C3, ny = 1): tau - 1 on Omega_1(Z(Eb)) (om vectors of length om), M-parts of [w^, tau^] on its kernel */
    v3 *QM, *NQ, *NF;   /* quadratic Frobenius tests: QM (nqm M-vectors [e_i^, tau^, tau^]), NQ (nnq M-vectors [n_i^, t^, t^] for N_Q(Eb)), NF (basis of Phi(N^) cap M) */
    v3 *GA, *GMv;   /* GLT (ngt = 1; T = 3^2, 2 <= r <= 6): GA (2r rows of length r: t_1, t_2 on Eb/Phi(Eb)), GMv (2r M-vectors: the M-parts of e_i^(t_k) modulo Phi(Eh)) */
    v3 *FO, *FG, *FT, *FY;   /* two-step chain test kO1F: FO (om vectors of length r), nkf blocks of r (FG, length r), om (FT, length r), om (FY, M-vectors) */
    v3 *KG, *KT, *KM;   /* chain test kO1: nkz blocks of r (KG, length om), om (KT, length om), om (KM, M-vectors) */   /* KP: nkp blocks of r M-vectors (Burnside test) */   /* GC: gam*r M-vectors, block j of row i at i*r+j, likewise GZ, GO; GQ kO*d */
    verb_t verb[NVERB];
} cand_t;
typedef struct { int key, id; } tabent;
typedef struct { int k, big; v3 cube; v3 Ib[64]; int nt[3]; tabent *t[3]; } xrec;
static int F9m, F9n, F9d, F9ncu, F9ncl, F9nx, F9ndm, F9pord, F9pid, F9e9 = 1;   /* F9e9: Q may have a C9 quotient (header field 10; 1 if absent) */
static cand_t *F9C; static xrec *F9X; static v3 F9DM[64];

static v3 parsevec(const char *s) { v3 x = { 0, 0 }; int i; for (i = 0; s[i]; i++) v3set(&x, i, s[i] - '0'); return x; }
/* read a line "TAG v v v ..." with exactly cnt vectors (each a digit string), into out (as blocks of length blk) */
static char *F9line = NULL; static size_t F9cap = 0;
static char *nextline(FILE *f) { if (getline(&F9line, &F9cap, f) < 0) { fprintf(stderr, "filt9: unexpected end of data\n"); exit(1); } return F9line; }
static void readvecs(FILE *f, const char *tag, int cnt, int blk, int blocklen, v3 *out) {
    char *s = nextline(f), *tok; int i = 0, j;
    tok = strtok(s, " \n");
    if (!tok || strcmp(tok, tag)) { fprintf(stderr, "filt9: expected %s, got %s\n", tag, tok ? tok : "(null)"); exit(1); }
    while ((tok = strtok(NULL, " \n"))) {
        if (i >= cnt) { fprintf(stderr, "filt9: too many vectors for %s\n", tag); exit(1); }
        if ((int)strlen(tok) != blk * blocklen) { fprintf(stderr, "filt9: bad vector length for %s: %d vs %d\n", tag, (int)strlen(tok), blk * blocklen); exit(1); }
        for (j = 0; j < blk; j++) { char b[80]; memcpy(b, tok + j * blocklen, blocklen); b[blocklen] = 0; out[i * blk + j] = parsevec(b); }
        i++;
    }
    if (i != cnt) { fprintf(stderr, "filt9: %s: %d vectors instead of %d\n", tag, i, cnt); exit(1); }
}
static v3 *alloc3(int n) { return calloc(n > 0 ? n : 1, sizeof(v3)); }
static void f9_load(const char *fn) {
    FILE *f = fopen(fn, "r"); char *s; int i, j, id, cod;
    if (!f) { perror(fn); exit(1); }
    s = nextline(f);
    if (sscanf(s, "H %d %d %d %d %d %d %d %d %d %d", &F9pord, &F9pid, &F9m, &F9n, &F9d, &F9ncu, &F9ncl, &F9nx, &F9ndm, &F9e9) < 9) { fprintf(stderr, "filt9: bad header\n"); exit(1); }
    readvecs(f, "DM", F9ndm, 1, F9m, F9DM);
    F9C = calloc(F9ncu + F9ncl, sizeof(cand_t));
    for (i = 0; i < F9ncu + F9ncl; i++) {
        cand_t *c = &F9C[i];
        s = nextline(f);
        if (sscanf(s, "C %d %d", &id, &c->status) != 2 || id != i) { fprintf(stderr, "filt9: bad candidate line %d\n", i); exit(1); }
        if (c->status != ST_DEP) continue;
        { int nf = sscanf(s, "C %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d", &id, &c->status, &c->normal, &c->idx, &c->Tab, &c->Tcyc, &c->safe,
                   &c->r, &c->gam, &c->ec, &c->zbar, &c->zphi, &c->om, &c->kO, &c->nF, &c->nverb, &c->nk2, &c->nkp, &c->nkz, &c->nln, &c->x1u, &c->ny, &c->lq, &c->nkf,
                   &c->nqm, &c->nnq, &c->nnf, &c->ngt);
          if (nf == 21) c->ny = c->lq = c->nkf = c->nqm = c->nnq = c->nnf = c->ngt = 0;   /* data files before the X2 fields */
          else if (nf == 23) c->nkf = c->nqm = c->nnq = c->nnf = c->ngt = 0;   /* data files before kO1F */
          else if (nf == 24) c->nqm = c->nnq = c->nnf = c->ngt = 0;   /* data files before the quadratic tests */
          else if (nf == 27) c->ngt = 0;   /* data files before GLT */
          else if (nf != 28) { fprintf(stderr, "filt9: bad dep line %d\n", i); exit(1); } }
        if (c->ngt && (c->r < 2 || c->r > 6)) { fprintf(stderr, "filt9: candidate %d: GLT data with r = %d\n", i, c->r); exit(1); }
        if (c->nln != 0 && c->nln != 4) { fprintf(stderr, "filt9: candidate %d: %d lines\n", i, c->nln); exit(1); }
        if (c->nF + c->r > 64) { fprintf(stderr, "filt9: candidate %d: nF + r too large\n", i); exit(1); }
        if (c->nF + c->nqm > 64 || c->nnf + c->nnq > 64) { fprintf(stderr, "filt9: candidate %d: quadratic test data too large\n", i); exit(1); }
        if (2 * c->r + 2 + c->om > 64 || c->gam + 2 * c->r > 64 || c->nverb > NVERB) { fprintf(stderr, "filt9: candidate %d too large\n", i); exit(1); }
        c->F = alloc3(c->nF); readvecs(f, "F", c->nF, 1, F9m, c->F);
        c->GC = alloc3(c->gam * c->r); readvecs(f, "GC", c->gam, c->r, F9m, c->GC);
        c->EC = alloc3(c->ec); readvecs(f, "EC", c->ec, 1, c->gam, c->EC);
        c->GZ = alloc3(c->zbar * c->r); readvecs(f, "GZ", c->zbar, c->r, F9m, c->GZ);
        c->GO = alloc3(c->om * c->r); readvecs(f, "GO", c->om, c->r, F9m, c->GO);
        c->KO = alloc3(c->om); readvecs(f, "KO", c->om, 1, F9m, c->KO);
        c->GQ = alloc3(c->kO * F9d); readvecs(f, "GQ", c->kO, F9d, F9m, c->GQ);
        for (j = 0; j < c->nverb; j++) {
            verb_t *w = &c->verb[j]; char nm[16], *tok; int a, cnt = 0;
            s = nextline(f);
            if (sscanf(s, "V %15s %d %d %d", nm, &w->inM, &w->nWm, &w->nWO) != 4) { fprintf(stderr, "filt9: bad V line\n"); exit(1); }
            for (w->name = 0; w->name < NVERB && strcmp(VNAMES[w->name], nm); w->name++);
            if (w->name == NVERB) { fprintf(stderr, "filt9: unknown verbal %s\n", nm); exit(1); }
            w->Wm = alloc3(w->nWm); w->WO = alloc3(w->nWO);
            tok = strtok(s, " \n"); for (a = 0; a < 4; a++) tok = strtok(NULL, " \n");
            while ((tok = strtok(NULL, " \n"))) {
                if (cnt < w->nWm) { if ((int)strlen(tok) != F9m) { fprintf(stderr, "filt9: V Wm length\n"); exit(1); } w->Wm[cnt] = parsevec(tok); }
                else if (cnt < w->nWm + w->nWO) { if ((int)strlen(tok) != c->om) { fprintf(stderr, "filt9: V WO length\n"); exit(1); } w->WO[cnt - w->nWm] = parsevec(tok); }
                cnt++;
            }
            if (cnt != w->nWm + w->nWO) { fprintf(stderr, "filt9: V count\n"); exit(1); }
        }
        if (c->nk2 >= 0) {
            c->K2 = alloc3(c->nk2); readvecs(f, "K2", c->nk2, 1, c->om, c->K2);
            c->MU = alloc3(c->nk2); readvecs(f, "MU", c->nk2, 1, F9m, c->MU);
        }
        c->KP = alloc3(c->nkp * c->r);
        for (j = 0; j < c->nkp; j++) readvecs(f, "KP", c->r, 1, F9m, c->KP + j * c->r);
        c->KG = alloc3(c->nkz * c->r); c->KT = alloc3(c->nkz * c->om); c->KM = alloc3(c->nkz * c->om);
        for (j = 0; j < c->nkz; j++) {
            readvecs(f, "KG", c->r, 1, c->om, c->KG + j * c->r);
            readvecs(f, "KT", c->om, 1, c->om, c->KT + j * c->om);
            readvecs(f, "KM", c->om, 1, F9m, c->KM + j * c->om);
        }
        for (j = 0; j < c->nln; j++) {
            line_t *ln = &c->LN[j];
            s = nextline(f);
            if (sscanf(s, "LI %d %d %d %d %d %d %d %d %d %d", &ln->inv0[0], &ln->inv0[1], &ln->inv0[2], &ln->inv0[3], &ln->inv0[4], &ln->inv0[5],
                       &ln->s, &ln->zd0, &ln->ndl, &ln->q) != 10) { fprintf(stderr, "filt9: bad LI line\n"); exit(1); }
            if (ln->q + 2 * c->r > 64 || ln->ndl + ln->q > 64 || c->nF + ln->s > 64) { fprintf(stderr, "filt9: line data too large\n"); exit(1); }
            ln->NF = alloc3(ln->s); readvecs(f, "LF", ln->s, 1, F9m, ln->NF);
            ln->TI = alloc3(c->om); readvecs(f, "LT", c->om, 1, c->om, ln->TI);
            ln->MT = alloc3(c->om); readvecs(f, "LM", c->om, 1, F9m, ln->MT);
            ln->DL = alloc3(ln->ndl); readvecs(f, "LD", ln->ndl, 1, F9m, ln->DL);
            ln->GY = alloc3(ln->q * c->r); readvecs(f, "LG", ln->q, c->r, F9m, ln->GY);
            ln->NY = alloc3(ln->q); readvecs(f, "LY", ln->q, 1, F9m, ln->NY);
        }
        if (c->ny) { c->YT = alloc3(c->om); readvecs(f, "YT", c->om, 1, c->om, c->YT); c->YM = alloc3(c->om); readvecs(f, "YM", c->om, 1, F9m, c->YM); }
        if (c->nkf) {
            c->FO = alloc3(c->om); readvecs(f, "FO", c->om, 1, c->r, c->FO);
            c->FG = alloc3(c->nkf * c->r); c->FT = alloc3(c->nkf * c->om); c->FY = alloc3(c->nkf * c->om);
            for (j = 0; j < c->nkf; j++) {
                readvecs(f, "FG", c->r, 1, c->r, c->FG + j * c->r);
                readvecs(f, "FT", c->om, 1, c->r, c->FT + j * c->om);
                readvecs(f, "FY", c->om, 1, F9m, c->FY + j * c->om);
            }
        }
        if (c->nqm) { c->QM = alloc3(c->nqm); readvecs(f, "QM", c->nqm, 1, F9m, c->QM); }
        if (c->nnq) { c->NQ = alloc3(c->nnq); readvecs(f, "NQ", c->nnq, 1, F9m, c->NQ); c->NF = alloc3(c->nnf); readvecs(f, "NF", c->nnf, 1, F9m, c->NF); }
        if (c->ngt) { c->GA = alloc3(2 * c->r); readvecs(f, "GA", 2 * c->r, 1, c->r, c->GA); c->GMv = alloc3(2 * c->r); readvecs(f, "GM", 2 * c->r, 1, F9m, c->GMv); }
    }
    F9X = calloc(F9nx, sizeof(xrec));
    for (i = 0; i < F9nx; i++) {
        xrec *x = &F9X[i]; char *tok; int a = 0;
        s = nextline(f);
        tok = strtok(s, " \n");
        if (!tok || strcmp(tok, "X")) { fprintf(stderr, "filt9: expected X\n"); exit(1); }
        tok = strtok(NULL, " \n"); if (atoi(tok) != i) { fprintf(stderr, "filt9: X index\n"); exit(1); }
        x->k = atoi(strtok(NULL, " \n")); x->big = atoi(strtok(NULL, " \n"));
        tok = strtok(NULL, " \n"); x->cube = parsevec(tok);
        while ((tok = strtok(NULL, " \n"))) { if (a >= 64) exit(1); x->Ib[a++] = parsevec(tok); }
        if (a != x->k) { fprintf(stderr, "filt9: X %d: %d vectors instead of %d\n", i, a, x->k); exit(1); }
        for (cod = 1; cod <= 2; cod++) {
            s = nextline(f);
            tok = strtok(s, " \n");
            if (!tok || strcmp(tok, "T")) { fprintf(stderr, "filt9: expected T\n"); exit(1); }
            x->nt[cod] = atoi(strtok(NULL, " \n"));
            x->t[cod] = calloc(x->nt[cod] + 1, sizeof(tabent));
            for (j = 0; j < x->nt[cod]; j++) { x->t[cod][j].key = atoi(strtok(NULL, " \n")); x->t[cod][j].id = atoi(strtok(NULL, " \n")); }
        }
    }
    s = nextline(f);
    if (s[0] != 'E') { fprintf(stderr, "filt9: missing end marker\n"); exit(1); }
    fclose(f);
}
static int lookup(const xrec *x, int cod, int key) {
    int j; for (j = 0; j < x->nt[cod]; j++) if (x->t[cod][j].key == key) return x->t[cod][j].id;
    fprintf(stderr, "filt9: key %d (cod %d) not found\n", key, cod); exit(1);
}

/* ------------------------------------------------------------------------------------------------------------- */
/* U: the two columns p[0], p[1] of P as vectors of length m */
typedef struct { v3 p[2]; } uctx;
static inline int pi1(const uctx *u, v3 v, int j) { return v3dot(v, u->p[j]); }
/* the row (pi_U of the r blocks) of a vector in M^r: 2r trits (block j -> positions 2j, 2j+1) */
static v3 pirow(const uctx *u, const v3 *blocks, int r) {
    v3 x = { 0, 0 }; int j;
    for (j = 0; j < r; j++) { v3set(&x, 2 * j, pi1(u, blocks[j], 0)); v3set(&x, 2 * j + 1, pi1(u, blocks[j], 1)); }
    return x;
}
/* rank of pi_U on a list of M-vectors (0, 1 or 2) */
static int pirank(const uctx *u, const v3 *W, int n) {
    v3 A[64]; int i; if (n == 0) return 0;
    for (i = 0; i < n; i++) { A[i].h = A[i].l = 0; v3set(&A[i], 0, pi1(u, W[i], 0)); v3set(&A[i], 1, pi1(u, W[i], 1)); }
    return rankof(A, n, 2);
}
/* combination sum a_i X_i of rows (a of length n) */
static v3 combo(v3 a, const v3 *X, int n) { v3 s = { 0, 0 }; int i; for (i = 0; i < n; i++) { int c = v3get(a, i); if (c) s = v3add(s, v3scale(X[i], c)); } return s; }

/* GLT (notes.md 2.6): the module signature of T = <t1, t2> = 3^2 on V = GF(3)^n, n <= 6 (X = t1 - 1, Y = t2 - 1 as rows,
   v -> v X), exactly as GLSig of glsig9.g: out[0] = the global code, out[1..4] = the codes of the four lines, sorted */
#include "glsig9.h"
static void mmul3(const v3 *A, const v3 *B, int n, v3 *C) { int i; for (i = 0; i < n; i++) C[i] = combo(A[i], B, n); }
static int dimcap(const v3 *A, int na, const v3 *B, int nb, int n) {
    v3 W[64]; int ra = rankof(A, na, n), rb = rankof(B, nb, n);
    memcpy(W, A, na * sizeof(v3)); memcpy(W + na, B, nb * sizeof(v3));
    return ra + rb - rankof(W, na + nb, n);
}
static unsigned long long code8(const int *a, int k) { unsigned long long c = 0; int i; for (i = k - 1; i >= 0; i--) c = 8 * c + (unsigned long long)a[i]; return c; }
static void glsig(const v3 *X, const v3 *Y, int n, unsigned long long out[5]) {
    v3 X2[8], XY[8], Y2[8], R1[16], R2[24], W[8], C[8], C2[8], G[4][8], G2[8], K[8], K2[8], I[8], T1[8], T2[8], T22[8], P[8];
    int i, l, dC, dC2, a[10];
    unsigned long long lc[4];
    mmul3(X, X, n, X2); mmul3(X, Y, n, XY); mmul3(Y, Y, n, Y2);
    for (i = 0; i < n; i++) { W[i].h = X[i].h | (Y[i].h << n); W[i].l = X[i].l | (Y[i].l << n); }
    dC = nullspace(W, n, 2 * n, C);
    for (i = 0; i < n; i++) { W[i].h = X2[i].h | (XY[i].h << n) | (Y2[i].h << (2 * n)); W[i].l = X2[i].l | (XY[i].l << n) | (Y2[i].l << (2 * n)); }
    dC2 = nullspace(W, n, 3 * n, C2);
    memcpy(R1, X, n * sizeof(v3)); memcpy(R1 + n, Y, n * sizeof(v3));
    memcpy(R2, X2, n * sizeof(v3)); memcpy(R2 + n, XY, n * sizeof(v3)); memcpy(R2 + 2 * n, Y2, n * sizeof(v3));
    a[0] = dC; a[1] = dC2; a[2] = rankof(R1, 2 * n, n); a[3] = rankof(R2, 3 * n, n);
    a[4] = dimcap(C, dC, R1, 2 * n, n); a[5] = dimcap(C, dC, R2, 3 * n, n); a[6] = dimcap(C2, dC2, R1, 2 * n, n); a[7] = dimcap(C2, dC2, R2, 3 * n, n);
    out[0] = code8(a, 8);
    for (i = 0; i < n; i++) { I[i].h = I[i].l = 0; v3set(&I[i], i, 1); T1[i] = v3add(I[i], X[i]); T2[i] = v3add(I[i], Y[i]); }
    mmul3(T2, T2, n, T22);
    for (l = 0; l < 4; l++) {   /* the lines <t1>, <t2>, <t1 t2>, <t1 t2^2> */
        if (l == 0) memcpy(P, T1, n * sizeof(v3));
        else if (l == 1) memcpy(P, T2, n * sizeof(v3));
        else if (l == 2) mmul3(T1, T2, n, P);
        else mmul3(T1, T22, n, P);
        for (i = 0; i < n; i++) G[l][i] = v3sub(P[i], I[i]);
    }
    for (l = 0; l < 4; l++) {
        int dK, dK2;
        mmul3(G[l], G[l], n, G2);
        dK = nullspace(G[l], n, n, K); dK2 = nullspace(G2, n, n, K2);
        a[0] = dK; a[1] = dK2; a[2] = dimcap(K, dK, R1, 2 * n, n); a[3] = dimcap(K, dK, R2, 3 * n, n);
        a[4] = dimcap(G[l], n, C, dC, n); a[5] = dimcap(G[l], n, C2, dC2, n); a[6] = dimcap(G2, n, C, dC, n);
        a[7] = dimcap(K, dK, G[l], n, n); a[8] = dimcap(K2, dK2, R1, 2 * n, n); a[9] = dimcap(K, dK, C2, dC2, n);
        lc[l] = code8(a, 10);
    }
    for (l = 1; l < 4; l++) { unsigned long long x = lc[l]; i = l - 1; while (i >= 0 && lc[i] > x) { lc[i + 1] = lc[i]; i--; } lc[i + 1] = x; }
    for (l = 0; l < 4; l++) out[1 + l] = lc[l];
}
static int glsig_listed(int n, const unsigned long long *sg) {
    const unsigned long long (*T)[5]; int cnt, i;
    if (n == 4) { T = GLSIG4; cnt = GLSIG_N4; } else if (n == 5) { T = GLSIG5; cnt = GLSIG_N5; } else if (n == 6) { T = GLSIG6; cnt = GLSIG_N6; } else return 1;
    for (i = 0; i < cnt; i++) if (!memcmp(T[i], sg, 5 * sizeof(unsigned long long))) return 1;
    return 0;
}

/* verdicts */
enum { V_DROP = 0, V_CERT = 1, V_RES = 2 };
enum { R_UDROP, R_UCERT, R_RK, R_NC, R_KPHI, R_KO1, R_O1Z, R_Z, R_VERB, R_VERBO, R_IIIO, R_IIIZ, R_IIIV, R_MOV1, R_GCNC, R_GCC, R_GC3, R_GC3T, R_X1I, R_X1IA, R_GCO,
       R_X2C, R_X2D, R_X2N, R_X1IB, R_X2E, R_X2M, R_KO1F, R_KQ, R_X1F, R_KQN, R_A5, R_GLT, R_NONE };
typedef struct { int v, why, arg; } verdict;
static int log3i(int x) { int k = 0; while (x > 1) { x /= 3; k++; } return k; }
/* GCo (E normal in S): by the classification of the groups with a strongly 3-embedded subgroup, N_{Out_F(E)}(T)
   contains an element acting on T with order 4 (T = 3^2: A_6, L_3(4), M_11), 13 (T = 3^3: SL_2(27)) or 8
   (T = 3^{1+2}_+: SU_3(3)); it extends to Aut_F(S), so that number divides |Aut(S)|_{3'} = ord3p.  Returns it. */
static int gco_req(const cand_t *c) {
    if (!c->normal || c->Tcyc) return 0;
    if (c->idx == 9) return 4;
    if (c->idx == 27) return c->Tab ? 13 : 8;
    return 0;
}
/* ord3p: the 3'-part of |Aut(S)| (= of |Stab_{Aut(Q)}(U)|), or 0 if unknown (then only "Aut(S) is not a 3-group" is
   known); Aut(S) is a 3-group iff ord3p = 1.  detok: every element of Stab_{G_M}(U) has determinant 1 on Z = M/U
   (0 if not or unknown).  refl: the lines i of Z (bit i; 0: (1,0), 1: (0,1), 2: (1,1), 3: (1,2) in the coordinates
   z = v P) that are the (-1)-eigenline of a reflection in the image A_Z of Stab_{G_M}(U) on Z (15 if unknown) */
static verdict tier1(const cand_t *c, const uctx *u, long long ord3p, int detok, int refl) {
    verdict res = { V_RES, R_NONE, 0 };
    v3 A[64], Wk[64], L[64], EA[64];
    int i, j, rkF, rC, rE, dO, dZ, w, rw[NVERB], iw[NVERB], aut3 = (ord3p == 1);
    if (c->status == ST_DROP) { res.v = V_DROP; res.why = R_UDROP; return res; }
    if (c->status == ST_CERT) { res.v = V_CERT; res.why = R_UCERT; return res; }
    if (ord3p > 0) { int q = gco_req(c); if (q && ord3p % q) { res.v = V_DROP; res.why = R_GCO; return res; } }
    rkF = pirank(u, c->F, c->nF);
    if (c->r + 2 - rkF < 2 * log3i(c->idx)) { res.v = V_DROP; res.why = R_RK; return res; }
    for (i = 0; i < c->gam; i++) A[i] = pirow(u, c->GC + i * c->r, c->r);
    rC = rankof(A, c->gam, 2 * c->r);
    for (i = 0; i < c->ec; i++) EA[i] = combo(c->EC[i], A, c->gam);
    rE = rankof(EA, c->ec, 2 * c->r);
    if (c->gam - rC != c->ec - rE) { res.v = V_DROP; res.why = R_NC; return res; }
    /* Burnside: some tau centralises E/Phi(E) iff pi_U(mu_i) lies in pi_U(Phi(Eh) cap M) for its mu_1 .. mu_r */
    for (j = 0; j < c->nkp; j++) {
        v3 B[64];
        memcpy(B, c->F, c->nF * sizeof(v3)); memcpy(B + c->nF, c->KP + j * c->r, c->r * sizeof(v3));
        if (pirank(u, B, c->nF + c->r) == rkF) { res.v = V_DROP; res.why = R_KPHI; return res; }
    }
    for (i = 0; i < c->om; i++) {
        L[i] = pirow(u, c->GO + i * c->r, c->r);
        v3set(&L[i], 2 * c->r, pi1(u, c->KO[i], 0)); v3set(&L[i], 2 * c->r + 1, pi1(u, c->KO[i], 1));
    }
    dO = nullspace(L, c->om, 2 * c->r + 2, Wk);
    for (i = 0; i < c->zbar; i++) A[i] = pirow(u, c->GZ + i * c->r, c->r);
    dZ = c->zbar - rankof(A, c->zbar, 2 * c->r) + c->zphi;
    if (dO == 0) { res.v = V_CERT; res.why = R_O1Z; return res; }
    if (dZ == 0) { res.v = V_CERT; res.why = R_Z; return res; }
    /* chain test: tau with [E, tau] <= Omega_1(Z(E)) and [Omega_1(Z(E)), tau] = 1 (gam_i in W(U); a TI = 0 and
       pi_U(a MT) = 0 for a in W(U)) */
    for (j = 0; j < c->nkz; j++) {
        const v3 *G = c->KG + j * c->r, *TI = c->KT + j * c->om, *MT = c->KM + j * c->om;
        int ok = 1;
        for (i = 0; i < c->r && ok; i++) if (!v3zero(combo(G[i], L, c->om))) ok = 0;
        for (i = 0; i < dO && ok; i++) {
            v3 x = combo(Wk[i], MT, c->om);
            if (!v3zero(combo(Wk[i], TI, c->om)) || pi1(u, x, 0) || pi1(u, x, 1)) ok = 0;
        }
        if (ok) { res.v = V_DROP; res.why = R_KO1; return res; }
    }
    /* two-step chain test kO1F: tau with [E, tau] <= Y = Omega_1(Z(E)) Phi(E) and [Omega_1(Z(E)), tau] <= Phi(E); then c_tau
       lies in the stability group of Phi(E) < Y < E, a normal 3-subgroup of Aut(E).  Tests: every G_i in the span of
       W(U) FO (so [Eb, tau] <= W(U) Phi(Eb)), a FT = 0 and pi_U(a FY) in pi_U(Phi(Eh) cap M) for all a in W(U) */
    if (c->nkf && dO + c->r <= 64 && c->nF + dO <= 64) {
        v3 OW[64]; int rOW;
        for (i = 0; i < dO; i++) OW[i] = combo(Wk[i], c->FO, c->om);
        rOW = rankof(OW, dO, c->r);
        for (j = 0; j < c->nkf; j++) {
            const v3 *G = c->FG + j * c->r, *TF = c->FT + j * c->om, *YF = c->FY + j * c->om;
            v3 B[64]; int ok = 1;
            memcpy(B, OW, dO * sizeof(v3)); memcpy(B + dO, G, c->r * sizeof(v3));
            if (rankof(B, dO + c->r, c->r) != rOW) continue;
            for (i = 0; i < dO && ok; i++) if (!v3zero(combo(Wk[i], TF, c->om))) ok = 0;
            if (!ok) continue;
            memcpy(B, c->F, c->nF * sizeof(v3));
            for (i = 0; i < dO; i++) B[c->nF + i] = combo(Wk[i], YF, c->om);
            if (pirank(u, B, c->nF + dO) == rkF) { res.v = V_DROP; res.why = R_KO1F; return res; }
        }
    }
    /* quadratic Frobenius tests (notes.md 2.5; Aut(S) a 3-group).  qE: [E, tau, tau] <= Phi(E) (pi_U(QM) in
       pi_U(Phi(Eh) cap M), T = C3); qN: [N, t, t] <= Phi(N) for N = N_S(E), |S : N| = 3, E not normal (pi_U(NQ) in
       pi_U(NF)).  kQ: E normal, T = C3, qE.  X1F: E not normal, T = 3^2, qN.  kQn: E not normal, T = C3, qE and qN,
       case (b) excluded by rank(E) < 4 or no C9 quotient of Q (S/R = 3^2 is excluded by GCo since ord3p = 1). */
    if (aut3 && (c->nqm || c->nnq)) {
        int qE = 0, qN = 0;
        v3 B[64];
        if (c->nqm) { memcpy(B, c->F, c->nF * sizeof(v3)); memcpy(B + c->nF, c->QM, c->nqm * sizeof(v3)); qE = (pirank(u, B, c->nF + c->nqm) == rkF); }
        if (c->nnq) { int r0 = pirank(u, c->NF, c->nnf); memcpy(B, c->NF, c->nnf * sizeof(v3)); memcpy(B + c->nnf, c->NQ, c->nnq * sizeof(v3)); qN = (pirank(u, B, c->nnf + c->nnq) == r0); }
        if (c->normal && c->idx == 3 && qE) { res.v = V_DROP; res.why = R_KQ; return res; }
        if (!c->normal && c->idx == 9 && c->Tab && !c->Tcyc && qN) { res.v = V_DROP; res.why = R_X1F; return res; }
        if (!c->normal && c->idx == 3 && qE && qN && (c->r + 2 - rkF < 4 || !F9e9)) { res.v = V_DROP; res.why = R_KQN; return res; }
    }
    for (w = 0; w < c->nverb; w++) {
        const verb_t *vb = &c->verb[w];
        rw[w] = pirank(u, vb->Wm, vb->nWm);
        if (dO == 0 || vb->nWO == 0) iw[w] = 0;
        else { v3 B[64]; memcpy(B, Wk, dO * sizeof(v3)); memcpy(B + dO, vb->WO, vb->nWO * sizeof(v3)); iw[w] = dO + vb->nWO - rankof(B, dO + vb->nWO, c->om); }
        if (vb->inM && rw[w] == 2) { res.v = V_CERT; res.why = R_VERB; res.arg = vb->name; return res; }
        if (rw[w] == 2 && iw[w] == 0) { res.v = V_CERT; res.why = R_VERBO; res.arg = vb->name; return res; }
    }
    if (!c->Tcyc) {
        int s = c->safe;
        if (2 + dO <= s) { res.v = V_CERT; res.why = R_IIIO; return res; }
        if (2 + dZ <= s) { res.v = V_CERT; res.why = R_IIIZ; return res; }
        for (w = 0; w < c->nverb; w++) {
            int a = rw[w] + iw[w];
            if (a >= 1 && a <= s && 2 + dO - a <= s) { res.v = V_CERT; res.why = R_IIIV; res.arg = c->verb[w].name; return res; }
        }
    }
    if (c->normal) {
        int mov = 1;
        if (c->kO == 0) mov = (dO == 0);
        else {
            uint64_t hi = ~((1ULL << c->kO) - 1);
            v3 GP[64];
            for (i = 0; i < c->kO; i++) GP[i] = pirow(u, c->GQ + i * F9d, F9d);
            for (i = 0; i < dO && mov; i++) {
                if ((Wk[i].h | Wk[i].l) & hi) { mov = 0; break; }
                if (!v3zero(combo(Wk[i], GP, c->kO))) mov = 0;
            }
        }
        if (mov) { res.v = V_CERT; res.why = R_MOV1; return res; }
        if (aut3 && c->Tab) {
            if (!c->Tcyc) { res.v = V_CERT; res.why = R_GCNC; return res; }
            /* no certificate for cyclic T of order >= 9 (the bound dim Omega_1(Z(E)) < |T| is not proved; notes.md) */
            if (c->idx == 3) {
                if (2 + dO <= 3) { res.v = V_CERT; res.why = R_GC3; return res; }
                if (c->nk2 > 0) {
                    /* K2_0 = { sum a_i K2_i : pi_U(sum a_i MU_i) = 0 }, then W(U) <= K2_0 */
                    v3 PM[64], K0[64], B[128]; int k0, nb, rk0;
                    for (i = 0; i < c->nk2; i++) { PM[i].h = PM[i].l = 0; v3set(&PM[i], 0, pi1(u, c->MU[i], 0)); v3set(&PM[i], 1, pi1(u, c->MU[i], 1)); }
                    k0 = nullspace(PM, c->nk2, 2, K0);
                    for (i = 0; i < k0; i++) B[i] = combo(K0[i], c->K2, c->nk2);
                    rk0 = rankof(B, k0, c->om);
                    nb = k0; for (j = 0; j < dO; j++) B[nb++] = Wk[j];
                    if (nb <= 64 && rankof(B, nb, c->om) == rk0) { res.v = V_CERT; res.why = R_GC3T; return res; }
                }
            }
        }
    }
    /* Lemma X2 (T = C3, notes.md 2.4): tau acts on W = Omega_1(Z(E)) as a transvection (rank (tau - 1) on W =
       dO - nJ + rO = 1, J = W(U) cap ker YT, rO = rank pi_U(J YM)) with centre c.  X2c: c not in Z (dO - nJ = 1).
       X2d (E normal): c in Z, det = 1 on Z for Stab_{G_M}(U).  X2n (E not normal, |Q:Eb| = 9, aut3 or detok):
       every element of Aut_F(N_S(E)) has determinant 1 on Z.  E not normal: case (b) of Lemma NN excluded by
       rank(E) < 4, or for |Q:Eb| = 9 by 4 not dividing ord3p (S/R = 3^2: GCo) and no C9 quotient of Q (S/R = C9).
       X2e (E normal, c in Z): the exception of Lemma X2 needs zeta in Aut_F(S) acting on Z with determinant -1 and
       c -> -c, i.e. a reflection in A_Z with (-1)-eigenline <c>; c = the non-zero vector among pi_U(J YM). */
    if (c->idx == 3 && c->ny && dO > 0) {
        v3 B[64], lam[64], X[64]; int nJ, rO, k;
        for (k = 0; k < dO; k++) B[k] = combo(Wk[k], c->YT, c->om);
        nJ = nullspace(B, dO, c->om, lam);
        for (k = 0; k < nJ; k++) X[k] = combo(combo(lam[k], Wk, dO), c->YM, c->om);
        rO = pirank(u, X, nJ);
        if (dO - nJ + rO == 1 && (c->normal || c->r + 2 - rkF < 4 || (c->lq == 2 && !F9e9 && (aut3 || (ord3p > 0 && ord3p % 4))))) {
            if (dO - nJ == 1) { res.v = V_CERT; res.why = R_X2C; return res; }
            if (c->normal && detok) { res.v = V_CERT; res.why = R_X2D; return res; }
            if (c->normal && refl != 15) {
                int z0 = 0, z1 = 0, li;
                for (k = 0; k < nJ && !z0 && !z1; k++) { z0 = pi1(u, X[k], 0); z1 = pi1(u, X[k], 1); }
                if (!z0 && !z1) { fprintf(stderr, "filt9: X2e without a centre\n"); exit(1); }
                if (z0) li = (z1 == 0) ? 0 : ((z1 == z0) ? 2 : 3); else li = 1;   /* normalised: (1,0), (0,1), (1,1), (1,2) */
                if (!(refl >> li & 1)) { res.v = V_CERT; res.why = R_X2E; return res; }
            }
            if (!c->normal && c->lq == 2 && (aut3 || detok)) { res.v = V_CERT; res.why = R_X2N; return res; }
        }
        /* X2m (E normal, tau trivial on W/Z, W = Omega_1(Z(E))): then [W, tau] = pi_U(J YM) <= Z, and for a verbal
           w let V = w(E) cap W.  If [W, tau] <= V and V <= C_W(tau) (= Z(S) cap W, as E centralises W and
           S = E<tau>), then 1 < V < W is a Mov chain through Z (certificate (ii)).  [W, tau] <= V iff pi_U(J YM)
           lies in w(E) cap Z = pi_U(w(Eh) cap M); V maps onto I = w(Eb) cap W(U) <= J, and V <= C_W(tau) iff
           pi_U(I YM) = 0. */
        if (c->normal && dO == nJ && rO > 0) {
            for (w = 0; w < c->nverb; w++) {
                const verb_t *vb = &c->verb[w];
                v3 B[64], lam2[64]; int k2, ni, ok = 1;
                if (rw[w] == 0 || vb->nWm + nJ > 64 || dO + vb->nWO + c->om > 64) continue;
                memcpy(B, vb->Wm, vb->nWm * sizeof(v3)); memcpy(B + vb->nWm, X, nJ * sizeof(v3));
                if (pirank(u, B, vb->nWm + nJ) != rw[w]) continue;
                if (iw[w] > 0) {
                    memcpy(B, Wk, dO * sizeof(v3)); memcpy(B + dO, vb->WO, vb->nWO * sizeof(v3));
                    ni = nullspace(B, dO + vb->nWO, c->om, lam2);
                    for (k2 = 0; k2 < ni && ok; k2++) {
                        v3 x = combo(combo(lam2[k2], Wk, dO), c->YM, c->om);
                        if (pi1(u, x, 0) || pi1(u, x, 1)) ok = 0;
                    }
                }
                if (ok) { res.v = V_CERT; res.why = R_X2M; res.arg = vb->name; return res; }
            }
        }
    }
    /* X1 by line invariants (T = 3^2): not essential in case (a); case (b) excluded by the rank for E not normal */
    if (c->nln) {
        int x1 = c->x1u, l, l2, k;
        if (!x1) {
            int inv[4][12];
            for (l = 0; l < c->nln; l++) {
                const line_t *ln = &c->LN[l];
                v3 B[64], lam[64], X[64]; int nl, nJ, rF, rO, rZ;
                memcpy(B, c->F, c->nF * sizeof(v3)); memcpy(B + c->nF, ln->NF, ln->s * sizeof(v3));
                rF = pirank(u, B, c->nF + ln->s) - rkF;
                for (k = 0; k < dO; k++) B[k] = combo(Wk[k], ln->TI, c->om);
                nJ = nullspace(B, dO, c->om, lam);
                for (k = 0; k < nJ; k++) X[k] = combo(combo(lam[k], Wk, dO), ln->MT, c->om);
                rO = pirank(u, X, nJ);
                for (k = 0; k < ln->q; k++) B[k] = pirow(u, ln->GY + k * c->r, c->r);
                nl = nullspace(B, ln->q, 2 * c->r, lam);
                memcpy(X, ln->DL, ln->ndl * sizeof(v3));
                for (k = 0; k < nl; k++) X[ln->ndl + k] = combo(lam[k], ln->NY, ln->q);
                rZ = pirank(u, X, ln->ndl + nl);
                memcpy(inv[l], ln->inv0, 6 * sizeof(int));
                inv[l][6] = 2 - rkF + ln->s - rF; inv[l][7] = rF; inv[l][8] = 2 + nJ - rO; inv[l][9] = rO;
                inv[l][10] = 2 + ln->zd0 + nl - rZ; inv[l][11] = rZ;
            }
            for (l = 0; l < c->nln && !x1; l++) {
                int cnt = 0;
                for (l2 = 0; l2 < c->nln; l2++) if (!memcmp(inv[l], inv[l2], sizeof(inv[l]))) cnt++;
                if (cnt & 1) x1 = 1;
            }
        }
        if (x1) {
            if (c->normal) { res.v = V_DROP; res.why = R_X1I; return res; }
            if (c->r + 2 - rkF < 2 + 2 * log3i(c->idx)) { res.v = V_DROP; res.why = R_X1IA; return res; }
            /* X1ib (rank 6: E elementary abelian of order 3^6, |S : N_S(E)| = 3): case (b) needs R normal in S,
               elementary abelian with Out_S(R) of order 27, so O^{3'}(Out_F(R)) = SL_2(27) or SU_3(3), and then 13 or 8
               divides ord3p, as in GCo */
            if (c->idx == 9 && ord3p > 0 && ord3p % 13 && ord3p % 8) { res.v = V_DROP; res.why = R_X1IB; return res; }
        }
    }
    /* A5 and GLT (T = 3^2; notes.md 2.6): an essential E with T = 3^2 has 5 | |Aut(E)| (O^{3'}(Out_F(E)/O_{3'}) is L_2(9),
       L_3(4) or M_11).  A5: |E| = 3^5 and rank(E) = 4 (then Aut(E) has no element of order 5).  GLT: rank(E) = n = r + 2 - rkF
       in [4 .. 6] and T on E/Phi(E) has the signature of no admissible T0 of the GL_n(3) tables (Out_F(E) embeds in
       GL(E/Phi(E)) since E is radical).  Basis of E/Phi(E): the images of e_1 .. e_r, then Z/pi_U(Phi(Eh) cap M) with the
       coordinates z (rkF = 0), f_1 z_0 - f_0 z_1 for the first f != 0 in pi_U(F) (rkF = 1), none (rkF = 2); t_k is the
       identity on the image of Z. */
    if (c->idx == 9 && c->Tab && !c->Tcyc) {
        int nn = c->r + 2 - rkF;
        if (log3i(F9pord) - c->lq + 2 == 5 && nn == 4) { res.v = V_DROP; res.why = R_A5; return res; }
        if (c->ngt && nn >= 4 && nn <= 6) {
            v3 Mx[2][8]; unsigned long long sg[5]; int k2, f0 = 0, f1 = 0;
            if (rkF == 1) for (i = 0; i < c->nF; i++) { f0 = pi1(u, c->F[i], 0); f1 = pi1(u, c->F[i], 1); if (f0 || f1) break; }
            for (k2 = 0; k2 < 2; k2++) {
                for (i = 0; i < c->r; i++) {
                    v3 row = c->GA[k2 * c->r + i];
                    int z0 = pi1(u, c->GMv[k2 * c->r + i], 0), z1 = pi1(u, c->GMv[k2 * c->r + i], 1);
                    if (rkF == 0) { v3set(&row, c->r, z0); v3set(&row, c->r + 1, z1); }
                    else if (rkF == 1) v3set(&row, c->r, (f1 * z0 + 2 * f0 * z1) % 3);
                    v3set(&row, i, (v3get(row, i) + 2) % 3);   /* minus the identity */
                    Mx[k2][i] = row;
                }
                for (i = c->r; i < nn; i++) Mx[k2][i].h = Mx[k2][i].l = 0;   /* t_k is the identity on the image of Z */
            }
            glsig(Mx[0], Mx[1], nn, sg);
            if (!glsig_listed(nn, sg)) { res.v = V_DROP; res.why = R_GLT; return res; }
        }
    }
    return res;
}
static void reasonstr(verdict v, char *buf) {
    static const char *nm[] = { "U", "V", "rk", "nc", "kPhi", "kO1", "O1Z", "Z", "", "", "iiiO", "iiiZ", "iii", "Mov1", "GCnc", "GCc", "GC3", "GC3t", "X1i", "X1ia", "GCo", "X2c", "X2d", "X2n", "X1ib", "X2e", "X2m", "kO1F", "kQ", "X1F", "kQn", "A5", "GLT", "" };
    if (v.why == R_VERB) sprintf(buf, "%s", VNAMES[v.arg]);
    else if (v.why == R_VERBO) sprintf(buf, "%s^O1Z", VNAMES[v.arg]);
    else if (v.why == R_IIIV) sprintf(buf, "iii%s", VNAMES[v.arg]);
    else sprintf(buf, "%s", nm[v.why]);
}

/* the candidates of U: upper ones, then per x the lower ones (C_S(x), then the lines of D in the order
   (1,0), (0,1), (1,1), (1,2)); returns their number (ids in cid), or -1 if some x is too big */
static int keyof(v3 *R, int nr, int k) { int key = 0, t, i; for (t = nr - 1; t >= 0; t--) for (i = k - 1; i >= 0; i--) key = 3 * key + v3get(R[t], i); return key; }
static int f9_cands(const uctx *u, int *cid) {
    int nc = 0, i, ix, dm[64][2], Dp; v3 D[64];
    static const int LAM[4][2] = { { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, 2 } };
    for (i = 0; i < F9ncu; i++) cid[nc++] = i;
    for (i = 0; i < F9ndm; i++) { D[i].h = D[i].l = 0; dm[i][0] = pi1(u, F9DM[i], 0); dm[i][1] = pi1(u, F9DM[i], 1); v3set(&D[i], 0, dm[i][0]); v3set(&D[i], 1, dm[i][1]); }
    Dp = rankof(D, F9ndm, 2);
    for (ix = 0; ix < F9nx; ix++) {
        const xrec *x = &F9X[ix]; v3 c[2], R[2]; int cb0, cb1, l, rk;
        if (x->k == 0) continue;
        if (x->big) return -1;
        c[0].h = c[0].l = c[1].h = c[1].l = 0;
        for (i = 0; i < x->k; i++) { v3set(&c[0], i, pi1(u, x->Ib[i], 0)); v3set(&c[1], i, pi1(u, x->Ib[i], 1)); }
        cb0 = pi1(u, x->cube, 0); cb1 = pi1(u, x->cube, 1);
        if (!cb0 && !cb1) {
            R[0] = c[0]; R[1] = c[1];
            rk = rref(R, 2, x->k);
            if (rk > 0) cid[nc++] = lookup(x, rk, keyof(R, rk, x->k));
        }
        for (l = 0; l < 4; l++) {
            int l0 = LAM[l][0], l1 = LAM[l][1]; v3 vv;
            if (Dp < 2) {
                if (Dp == 0) continue;
                { v3 B[65]; memcpy(B, D, F9ndm * sizeof(v3)); B[F9ndm].h = B[F9ndm].l = 0; v3set(&B[F9ndm], 0, l0); v3set(&B[F9ndm], 1, l1); if (rankof(B, F9ndm + 1, 2) > Dp) continue; }
            }
            /* lperp = (l1, -l0): pi_U(cube) . lperp = 0 */
            if ((cb0 * l1 + cb1 * (3 - l0)) % 3) continue;
            vv = v3add(v3scale(c[0], l1), v3scale(c[1], (3 - l0) % 3));
            if (v3zero(vv)) continue;
            R[0] = vv; rref(R, 1, x->k);
            cid[nc++] = lookup(x, 1, keyof(R, 1, x->k));
        }
    }
    return nc;
}
