/* Arithmetic in the descendants S of order 3^9 with |P_2(S)| = 27 of Q = SmallGroup(729, PID), PID in {440, 453, 469}
   (par39.g, 8 December 2026).  Pc generators x1..x4 (V = S/Phi), w1, w2 (W = Phi/Z), e1, e2, e3 (Z = P_2(S), central);
   Phi = <w1, w2, e1, e2, e3> is elementary abelian.  An element is x1^a1 x2^a2 x3^a3 x4^a4 * phi with phi = (w, z) in
   Phi.  The parameters are the 12 rows P[0..11] (vectors in GF(3)^3, coded r = c1 + 3 c2 + 9 c3): rows 0..3 the nucleus
   (beta(w_k, x_i) = sum_l BETA[k][i][l] P[l]), rows 4..7 the Z-parts of the commutators [x_j, x_i] listed in CORR,
   rows 8..11 the cubes x_i^3.
   Relations: [x_j, x_i] = w^FC(j, i) z^corr(j, i) (j > i), [w_k, x_i] = z^beta(w_k, x_i), x_i^3 = z^P[8 + i]. */
#ifndef GRP39_H
#define GRP39_H
#include <string.h>
typedef struct { int a[4], w[2], z[3]; } E39;
typedef struct {
    int pid;
    int fc[4][4][2];      /* fc[j][i] (j > i): W-part of [x_j, x_i] */
    int cz[4][4][3];      /* Z-part of [x_j, x_i] (j > i) */
    int bz[2][4][3];      /* beta(w_k, x_i) */
    int kz[4][3];         /* x_i^3 */
} S39;
static const int CORR469[4][2] = { { 2, 1 }, { 3, 1 }, { 1, 0 }, { 3, 2 } };   /* 0-based [j, i] */
static const int CORR453[4][2] = { { 2, 0 }, { 3, 0 }, { 2, 1 }, { 3, 1 } };
static const int CORR440[4][2] = { { 3, 2 }, { 2, 1 }, { 3, 0 }, { 3, 1 } };
static inline int m3(int x) { x %= 3; return x < 0 ? x + 3 : x; }
static void s39_rowvec(int r, int *v) { v[0] = r % 3; v[1] = r / 3 % 3; v[2] = r / 9; }
/* set up S from the 12 coded rows */
static void s39_init(S39 *S, int pid, const int *P) {
    int j, i, k, l, v[12][3];
    static const int B469[2][4][4] = { { { 1, 0, 0, 0 }, { 0, 1, 0, 0 }, { 0, 0, 1, 0 }, { 0, 0, 0, 1 } },
                                       { { 0, 1, 0, 0 }, { 2, 0, 0, 0 }, { 0, 0, 0, 1 }, { 0, 0, 2, 0 } } };
    static const int B453[2][4][4] = { { { 1, 0, 0, 0 }, { 0, 1, 0, 0 }, { 0, 0, 0, 0 }, { 0, 0, 0, 0 } },
                                       { { 0, 0, 0, 0 }, { 0, 0, 0, 0 }, { 0, 0, 1, 0 }, { 0, 0, 0, 1 } } };
    static const int B440[2][4][4] = { { { 1, 0, 0, 0 }, { 0, 0, 0, 0 }, { 0, 1, 0, 0 }, { 0, 0, 0, 0 } },
                                       { { 0, 0, 1, 0 }, { 0, 1, 0, 0 }, { 0, 0, 0, 1 }, { 2, 0, 0, 0 } } };
    const int (*B)[4][4] = pid == 469 ? B469 : pid == 453 ? B453 : B440;
    const int (*C)[2] = pid == 469 ? CORR469 : pid == 453 ? CORR453 : CORR440;
    memset(S, 0, sizeof *S);
    S->pid = pid;
    for (l = 0; l < 12; l++) s39_rowvec(P[l], v[l]);
    if (pid == 469) { S->fc[2][0][0] = 1; S->fc[3][0][1] = 1; S->fc[2][1][1] = 1; S->fc[3][1][0] = 2; }
    else if (pid == 453) { S->fc[1][0][0] = 1; S->fc[3][2][1] = 1; }
    else { S->fc[1][0][0] = 1; S->fc[3][2][0] = 1; S->fc[2][0][1] = 1; }
    for (l = 0; l < 4; l++) { j = C[l][0]; i = C[l][1]; for (k = 0; k < 3; k++) S->cz[j][i][k] = v[4 + l][k]; }
    for (k = 0; k < 2; k++) for (i = 0; i < 4; i++) for (j = 0; j < 3; j++) {
        int s = 0; for (l = 0; l < 4; l++) s += B[k][i][l] * v[l][j]; S->bz[k][i][j] = s % 3;
    }
    for (i = 0; i < 4; i++) for (k = 0; k < 3; k++) S->kz[i][k] = v[8 + i][k];
}
/* z += c * beta(w, x^b) */
static inline void s39_beta_add(const S39 *S, const int *w, const int *b, int c, int *z) {
    int k, i, j;
    for (k = 0; k < 2; k++) if (w[k]) for (i = 0; i < 4; i++) if (b[i]) {
        int f = c * w[k] * b[i];
        for (j = 0; j < 3; j++) z[j] += f * S->bz[k][i][j];
    }
}
static inline void e39_norm(E39 *g) { int k; for (k = 0; k < 4; k++) g->a[k] = m3(g->a[k]); for (k = 0; k < 2; k++) g->w[k] = m3(g->w[k]); for (k = 0; k < 3; k++) g->z[k] = m3(g->z[k]); }
/* g := g * x_k */
static void e39_mulgen(const S39 *S, E39 *g, int k) {
    int psiw[2] = { 0, 0 }, psiz[3] = { 0, 0, 0 }, b[4] = { 0, 0, 0, 0 }, j, t;
    /* phi x_k = x_k phi z^beta(phi, x_k) */
    { int e[4] = { 0, 0, 0, 0 }; e[k] = 1; s39_beta_add(S, g->w, e, 1, g->z); }
    for (j = 3; j > k; j--) {
        int m = g->a[j];
        if (m) {
            const int *rw = S->fc[j][k], *rz = S->cz[j][k];
            int ej[4] = { 0, 0, 0, 0 }, mw[2];
            ej[j] = 1;
            /* (x_j rho)^m = x_j^m rho^m z^{C(m,2) beta(rho, x_j)} */
            for (t = 0; t < 2; t++) { mw[t] = m * rw[t]; psiw[t] += mw[t]; }
            for (t = 0; t < 3; t++) psiz[t] += m * rz[t];
            if (m == 2) s39_beta_add(S, rw, ej, 1, psiz);
            /* move rho^m right past x_{j+1}^{a_{j+1}} .. x_4^{a_4} */
            s39_beta_add(S, mw, b, 1, psiz);
        }
        b[j] = g->a[j];
    }
    /* now x_k^{a_k + 1} psi */
    if (g->a[k] == 2) { g->a[k] = 0; for (t = 0; t < 3; t++) psiz[t] += S->kz[k][t]; }
    else g->a[k]++;
    /* psi must be moved past nothing (it sits after x4^a4 already, b covers j > k only, and x_k^.. is to its left) */
    for (t = 0; t < 2; t++) g->w[t] += psiw[t];
    for (t = 0; t < 3; t++) g->z[t] += psiz[t];
    e39_norm(g);
}
/* g := g * h */
static void e39_mul(const S39 *S, E39 *g, const E39 *h) {
    int k, n, t;
    for (k = 0; k < 4; k++) for (n = 0; n < h->a[k]; n++) e39_mulgen(S, g, k);
    for (t = 0; t < 2; t++) g->w[t] += h->w[t];
    for (t = 0; t < 3; t++) g->z[t] += h->z[t];
    e39_norm(g);
}
static void e39_x(E39 *g, const int *a) { memset(g, 0, sizeof *g); memcpy(g->a, a, 4 * sizeof(int)); }
/* g^3 (in Z) */
static void e39_cube(const S39 *S, const E39 *g, E39 *r) { *r = *g; e39_mul(S, r, g); e39_mul(S, r, g); }
static void e39_inv(const S39 *S, const E39 *g, E39 *r) {
    E39 c; int t;
    e39_cube(S, g, &c);
    *r = *g; e39_mul(S, r, g);
    for (t = 0; t < 3; t++) r->z[t] -= c.z[t];
    e39_norm(r);
}
/* [g, h] = g^-1 h^-1 g h */
static void e39_comm(const S39 *S, const E39 *g, const E39 *h, E39 *r) {
    E39 hi; e39_inv(S, g, r); e39_inv(S, h, &hi); e39_mul(S, r, &hi); e39_mul(S, r, g); e39_mul(S, r, h);
}
/* the commutator form f(u, v) = [x^u, x^v] mod Z on V */
static void s39_f(const S39 *S, const int *u, const int *v, int *w) {
    int j, i;
    w[0] = w[1] = 0;
    for (j = 0; j < 4; j++) for (i = 0; i < j; i++) {
        int c = u[j] * v[i] - u[i] * v[j];
        if (c) { w[0] += c * S->fc[j][i][0]; w[1] += c * S->fc[j][i][1]; }
    }
    w[0] = m3(w[0]); w[1] = m3(w[1]);
}
#endif
