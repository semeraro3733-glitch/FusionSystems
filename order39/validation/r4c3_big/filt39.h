/* Z-mover filters for the descendants of 729#469, #453 and #440 with |P_2(S)| = 27 (notes.md, 8 December 2026).
   f39_node(P): 0 if no completion of the level-1 data (rows 0..3 and 8..11 of P) can be flagged, so the node's orbits
   need no test; f39_flags(P): the mask of the tests that flag S (0 = no Z-mover possible). */
#ifndef FILT39_H
#define FILT39_H
#include "grp39.h"
static int F39_PID;
static int nil;                 /* isotropic planes of V (f(X, X) = 0) */
static int il[64][2][4];
static int rank3(int v[][3], int n) {   /* rank of n vectors of GF(3)^3 (destroys v) */
    int r = 0, c, i, k;
    for (c = 0; c < 3 && r < n; c++) {
        int p = -1;
        for (i = r; i < n; i++) if (v[i][c]) { p = i; break; }
        if (p < 0) continue;
        for (k = 0; k < 3; k++) { int t = v[r][k]; v[r][k] = v[p][k]; v[p][k] = t; }
        { int inv = v[r][c]; for (k = 0; k < 3; k++) v[r][k] = v[r][k] * inv % 3; }
        for (i = 0; i < n; i++) if (i != r && v[i][c]) { int f = v[i][c]; for (k = 0; k < 3; k++) v[i][k] = m3(v[i][k] - f * v[r][k]); }
        r++;
    }
    return r;
}
static int inspan3(const int *x, int v[][3], int n) {   /* is x in the span of v[0..n-1]? */
    int w[8][3], i, r1, r2;
    for (i = 0; i < n; i++) memcpy(w[i], v[i], sizeof w[i]);
    r1 = rank3(w, n);
    for (i = 0; i < n; i++) memcpy(w[i], v[i], sizeof w[i]);
    memcpy(w[n], x, sizeof w[n]);
    r2 = rank3(w, n + 1);
    return r1 == r2;
}
static void f39_init(int pid) {
    S39 S; int P[12] = { 0 }, a, b, u[4], v[4], w[2], k, n;
    F39_PID = pid;
    s39_init(&S, pid, P);
    nil = 0;
    /* planes in reduced echelon form: pairs (u, v) with pivots p(u) < p(v), u[p(v)] = 0 */
    for (a = 1; a < 81; a++) for (b = 1; b < 81; b++) {
        int pu = -1, pv = -1, ok = 1;
        for (n = a, k = 0; k < 4; k++) { u[k] = n % 3; n /= 3; }
        for (n = b, k = 0; k < 4; k++) { v[k] = n % 3; n /= 3; }
        for (k = 0; k < 4; k++) if (u[k]) { pu = k; break; }
        for (k = 0; k < 4; k++) if (v[k]) { pv = k; break; }
        if (u[pu] != 1 || v[pv] != 1 || pu >= pv || u[pv] != 0) ok = 0;
        if (!ok) continue;
        s39_f(&S, u, v, w);
        if (w[0] || w[1]) continue;
        memcpy(il[nil][0], u, sizeof u); memcpy(il[nil][1], v, sizeof v); nil++;
    }
}
/* 469: test B3 for the plane X = <u, v>: (i) dim beta(W, X) = 2, (ii) kappa(X) = 0; (iii) [x^u, x^v] in beta(W, X) */
static int f469_plane(const S39 *S, const int *u, const int *v, int level) {
    int bv[4][3], bw[4][3], k, j, ww[2];
    E39 g, h, c;
    for (k = 0; k < 2; k++) {
        ww[0] = k == 0; ww[1] = k == 1;
        for (j = 0; j < 3; j++) bv[k][j] = 0, bv[2 + k][j] = 0;
        s39_beta_add(S, ww, u, 1, bv[k]); s39_beta_add(S, ww, v, 1, bv[2 + k]);
        for (j = 0; j < 3; j++) { bv[k][j] = m3(bv[k][j]); bv[2 + k][j] = m3(bv[2 + k][j]); }
    }
    memcpy(bw, bv, sizeof bw);
    if (rank3(bw, 4) != 2) return 0;
    e39_x(&g, u); e39_x(&h, v);
    e39_cube(S, &g, &c); if (c.z[0] || c.z[1] || c.z[2]) return 0;
    e39_cube(S, &h, &c); if (c.z[0] || c.z[1] || c.z[2]) return 0;
    if (level < 2) return 1;
    e39_comm(S, &g, &h, &c);
    return inspan3(c.z, bv, 4);
}
/* element x^a w^w */
static void e39_make(E39 *g, const int *a, int w1, int w2) { memset(g, 0, sizeof *g); memcpy(g->a, a, 4 * sizeof(int)); g->w[0] = w1; g->w[1] = w2; }
static void s39_beta(const S39 *S, int k, const int *v, int *z) {   /* z = beta(w_k, x^v) */
    int ww[2] = { k == 0, k == 1 }, j;
    z[0] = z[1] = z[2] = 0; s39_beta_add(S, ww, v, 1, z); for (j = 0; j < 3; j++) z[j] = m3(z[j]);
}
static int iszero3(const int *z) { return !z[0] && !z[1] && !z[2]; }
/* 453 (V1 = <x1, x2>, V2 = <x3, x4>, beta(w1, V2) = 0 = beta(w2, V1)), G1' (beta1, beta2 injective): the configuration
   E = <g~, V_o~> K, g a pure point of V_i, K = <w_o~> Z (notes.md).  level 1: (a) beta_i(g) not in beta_o(V_o),
   (b) kappa(g) = 0, (c) kappa(V_o) in beta_o(V_o); level 2 also (d) a central lift: c, d_a, d_b in GF(3) with
   [g~ w_o^c, a~ w_i^d_a] = 1 = [g~ w_o^c, b~ w_i^d_b] for the basis a, b of V_o */
static const int PURE453[8][4] = { { 1, 0, 0, 0 }, { 0, 1, 0, 0 }, { 1, 1, 0, 0 }, { 1, 2, 0, 0 },
                                   { 0, 0, 1, 0 }, { 0, 0, 0, 1 }, { 0, 0, 1, 1 }, { 0, 0, 1, 2 } };
static int f453_pure(const S39 *S, const int *g, int level) {
    int side = g[0] || g[1] ? 0 : 1, io = side, oo = 1 - side, a[4] = { 0 }, b[4] = { 0 }, bo[3][3], bg[3], t[3], c, da, db;
    E39 e, h, r;
    if (side == 0) { a[2] = 1; b[3] = 1; } else { a[0] = 1; b[1] = 1; }
    s39_beta(S, oo, a, bo[0]); s39_beta(S, oo, b, bo[1]);
    s39_beta(S, io, g, bg);
    if (inspan3(bg, bo, 2)) return 0;                                     /* (a) */
    e39_x(&e, g); e39_cube(S, &e, &r); if (!iszero3(r.z)) return 0;       /* (b) */
    e39_x(&e, a); e39_cube(S, &e, &r); memcpy(t, r.z, sizeof t); if (!inspan3(t, bo, 2)) return 0;   /* (c) */
    e39_x(&e, b); e39_cube(S, &e, &r); memcpy(t, r.z, sizeof t); if (!inspan3(t, bo, 2)) return 0;
    if (level < 2) return 1;
    for (c = 0; c < 3; c++) {                                             /* (d) */
        int okA = 0, okB = 0;
        e39_make(&e, g, oo == 0 ? c : 0, oo == 1 ? c : 0);
        for (da = 0; da < 3 && !okA; da++) { e39_make(&h, a, io == 0 ? da : 0, io == 1 ? da : 0); e39_comm(S, &e, &h, &r); if (!memcmp(r.a, (int[4]){0,0,0,0}, sizeof r.a) && !r.w[0] && !r.w[1] && iszero3(r.z)) okA = 1; }
        for (db = 0; db < 3 && !okB; db++) { e39_make(&h, b, io == 0 ? db : 0, io == 1 ? db : 0); e39_comm(S, &e, &h, &r); if (!memcmp(r.a, (int[4]){0,0,0,0}, sizeof r.a) && !r.w[0] && !r.w[1] && iszero3(r.z)) okB = 1; }
        if (okA && okB) return 1;
    }
    return 0;
}
static int s453_g1(const S39 *S) {   /* G1' for 453: beta_1, beta_2 injective */
    int v[4][3], e1[4] = { 1, 0, 0, 0 }, e2[4] = { 0, 1, 0, 0 }, e3[4] = { 0, 0, 1, 0 }, e4[4] = { 0, 0, 0, 1 };
    s39_beta(S, 0, e1, v[0]); s39_beta(S, 0, e2, v[1]); s39_beta(S, 1, e3, v[2]); s39_beta(S, 1, e4, v[3]);
    return rank3(v, 2) == 2 && rank3(v + 2, 2) == 2;
}
/* 440, nucleus orbit 2 (G1'), with the ladder's representative A = e1, C = e2, E1 = 0, E3 = e3 (rows 1..4 coded
   c1 + 3 c2 + 9 c3: 1, 3, 0, 9), so beta(w1, x_i) = (e1, 0, e2, 0), beta(w2, x_i) = (0, e2, e3, -e1).  The case list
   (notes.md, "729#440, orbit 2") leaves one possible Z-mover: E = <x2~, x4~, w1~> Z, normal in S with S/E = 3^{1+2}_+,
   which needs E elementary abelian for some lifts: [x4~ w2~^b, x2~ w2~^a] = [x4, x2] + a e1 + b e2 = 0 for some a, b,
   i.e. the e3-coordinate of row 8 is 0 (code < 9), and x2^3 = x4^3 = 1 (rows 10, 12 = 0). */
static int s440_orbit2(const int *P) { return P[0] == 1 && P[1] == 3 && P[2] == 0 && P[3] == 9; }
static int e39_isid(const E39 *r) { int k; for (k = 0; k < 4; k++) if (r->a[k]) return 0; return !r->w[0] && !r->w[1] && iszero3(r->z); }
/* 453, nucleus orbit 1 (rows 1..4 coded 0, 1, 3, 9: beta(w1, x_i) = (0, e1, 0, 0), beta(w2, x_i) = (0, 0, e2, e3),
   V0 = <x1>).  notes.md, "729#453, orbit 1": the possible Z-movers are
   (i) for the 7 pure points g other than x1 (g in V_i, V_o the other factor with basis a, b): E = <g~, a~, b~> <w_o~> Z
       with (b) kappa(g) = 0, (a') beta_i(g) not in <beta_o(a), beta_o(b), kappa(a), kappa(b)> (= Z(E) cap Phi(E)), and
       level 2 also (d) a central lift (as in f453_pure);
   (ii) M1 = <x1~, x3~, x4~> Phi with a central lift x1~ w2~^c of x1 and e1 not in Phi(M1), i.e. kappa(x1), kappa(x3),
       kappa(x4) in <e2, e3> (level 1), and level 2 also the central lift. */
static int s453_orbit1(const int *P) { return P[0] == 0 && P[1] == 1 && P[2] == 3 && P[3] == 9; }
static const int PURE453_1[7][4] = { { 0, 1, 0, 0 }, { 1, 1, 0, 0 }, { 1, 2, 0, 0 },
                                     { 0, 0, 1, 0 }, { 0, 0, 0, 1 }, { 0, 0, 1, 1 }, { 0, 0, 1, 2 } };
static int f453_pure1(const S39 *S, const int *g, int level) {
    int side = g[0] || g[1] ? 0 : 1, io = side, oo = 1 - side, a[4] = { 0 }, b[4] = { 0 }, sp[4][3], bg[3], c, da, db;
    E39 e, h, r;
    if (side == 0) { a[2] = 1; b[3] = 1; } else { a[0] = 1; b[1] = 1; }
    e39_x(&e, g); e39_cube(S, &e, &r); if (!iszero3(r.z)) return 0;       /* (b) */
    s39_beta(S, oo, a, sp[0]); s39_beta(S, oo, b, sp[1]);
    e39_x(&e, a); e39_cube(S, &e, &r); memcpy(sp[2], r.z, sizeof sp[2]);
    e39_x(&e, b); e39_cube(S, &e, &r); memcpy(sp[3], r.z, sizeof sp[3]);
    s39_beta(S, io, g, bg);
    if (inspan3(bg, sp, 4)) return 0;                                     /* (a') */
    if (level < 2) return 1;
    for (c = 0; c < 3; c++) {                                             /* (d) */
        int okA = 0, okB = 0;
        e39_make(&e, g, oo == 0 ? c : 0, oo == 1 ? c : 0);
        for (da = 0; da < 3 && !okA; da++) { e39_make(&h, a, io == 0 ? da : 0, io == 1 ? da : 0); e39_comm(S, &e, &h, &r); if (e39_isid(&r)) okA = 1; }
        for (db = 0; db < 3 && !okB; db++) { e39_make(&h, b, io == 0 ? db : 0, io == 1 ? db : 0); e39_comm(S, &e, &h, &r); if (e39_isid(&r)) okB = 1; }
        if (okA && okB) return 1;
    }
    return 0;
}
static int f453_m1(const S39 *S, int level) {
    int x1[4] = { 1, 0, 0, 0 }, x3[4] = { 0, 0, 1, 0 }, x4[4] = { 0, 0, 0, 1 }, c;
    E39 e, h, r;
    e39_x(&e, x1); e39_cube(S, &e, &r); if (r.z[0]) return 0;
    e39_x(&e, x3); e39_cube(S, &e, &r); if (r.z[0]) return 0;
    e39_x(&e, x4); e39_cube(S, &e, &r); if (r.z[0]) return 0;
    if (level < 2) return 1;
    for (c = 0; c < 3; c++) {
        e39_make(&e, x1, 0, c);
        e39_x(&h, x3); e39_comm(S, &e, &h, &r); if (!e39_isid(&r)) continue;
        e39_x(&h, x4); e39_comm(S, &e, &h, &r); if (!e39_isid(&r)) continue;
        return 1;
    }
    return 0;
}
/* 440, nucleus orbit 1 (rows 1..4 coded 0, 1, 3, 9: beta(w1, x_i) = (0, 0, e1, 0), beta(w2, x_i) = (e2, e1, e3, 0),
   V0 = <x4>).  notes.md, "729#440, orbit 1": the only possible Z-mover is M4 = <x1~, x2~, x4~> Phi (class 2,
   Out_S(M4) = <x3~>, Phi(M4) cap Z = <e1, e2, [x4, x1], [x4, x2], kappa(x1), kappa(x2), kappa(x4)>).
   (beta) e3 not in Phi(M4): flagged (bit 4).
   (alpha) otherwise Phi(M4) = <w1~> Z, x3~ is a transvection on W = M4/Phi(M4) ([W, x3~] = <w2>), W = N_W + T_W with
   N_W = <w2, n>, n = x1 x2^al x4^be, natural for L = SL_2(3), and T_W = <x2 w2^a, x4 w2^b> = C_W(L); flagged (bit 8) if
   some al, be, a, b have (K) kappa(n) = 0, (C1) [n, x4~ w2~^b] = 1, (T) e1 not in <[w2~, n~], [x2~ w2~^a, x4~ w2~^b],
   kappa(x2), kappa(x4)> (in T_Phi = C_Phi(M4)(L), a plane of Z without e1 = [w2~, x2~]), and (Zc) b = c if x4~ w2~^c
   is central in M4 (Z(M4)/Phi(M4) is then a line of T_W).  Level 1 (rows 5..8 open): (beta) without the commutators;
   (alpha) with (K) and (T) without [x2 w2^a, x4 w2^b]. */
static int s440_orbit1(const int *P) { return P[0] == 0 && P[1] == 1 && P[2] == 3 && P[3] == 9; }
static int f440_m4(const S39 *S, int level) {
    int x1[4] = { 1, 0, 0, 0 }, x2[4] = { 0, 1, 0, 0 }, x4[4] = { 0, 0, 0, 1 }, o4[4] = { 0, 0, 0, 0 }, e1v[3] = { 1, 0, 0 };
    int k1[3], k2[3], k4[3], sp[4][3], zc = -1, al, be, a, b, c;
    E39 e, h, r, n, w2, t1;
    e39_x(&e, x1); e39_cube(S, &e, &r); memcpy(k1, r.z, sizeof k1);
    e39_x(&e, x2); e39_cube(S, &e, &r); memcpy(k2, r.z, sizeof k2);
    e39_x(&e, x4); e39_cube(S, &e, &r); memcpy(k4, r.z, sizeof k4);
    if (!k1[2] && !k2[2] && !k4[2]) {                                     /* (beta) */
        int ok = 1;
        if (level >= 2) {
            e39_x(&e, x4); e39_x(&h, x1); e39_comm(S, &e, &h, &r); if (r.z[2]) ok = 0;
            e39_x(&h, x2); e39_comm(S, &e, &h, &r); if (r.z[2]) ok = 0;
        }
        if (ok) return 4;
    }
    if (level >= 2) for (c = 0; c < 3 && zc < 0; c++) {                   /* central lift of x4 */
        e39_make(&e, x4, 0, c);
        e39_x(&h, x1); e39_comm(S, &e, &h, &r); if (!e39_isid(&r)) continue;
        e39_x(&h, x2); e39_comm(S, &e, &h, &r); if (!e39_isid(&r)) continue;
        zc = c;
    }
    e39_make(&w2, o4, 0, 1);
    for (al = 0; al < 3; al++) for (be = 0; be < 3; be++) {               /* (alpha) */
        int nv[4] = { 1, al, 0, be };
        e39_x(&n, nv); e39_cube(S, &n, &r); if (!iszero3(r.z)) continue;   /* (K) */
        e39_comm(S, &w2, &n, &r); memcpy(sp[0], r.z, sizeof sp[0]);
        memcpy(sp[1], k2, sizeof sp[1]); memcpy(sp[2], k4, sizeof sp[2]);
        if (level < 2) { if (!inspan3(e1v, sp, 3)) return 8; continue; }
        for (b = 0; b < 3; b++) {
            if (zc >= 0 && b != zc) continue;                             /* (Zc) */
            e39_make(&h, x4, 0, b); e39_comm(S, &n, &h, &r); if (!e39_isid(&r)) continue;   /* (C1) */
            for (a = 0; a < 3; a++) {
                e39_make(&t1, x2, 0, a); e39_comm(S, &t1, &h, &r); memcpy(sp[3], r.z, sizeof sp[3]);
                if (!inspan3(e1v, sp, 4)) return 8;                       /* (T) */
            }
        }
    }
    return 0;
}
static int f39_node(const int *P) {
    S39 S; int i;
    if (F39_PID == 453) {
        s39_init(&S, F39_PID, P);
        if (s453_orbit1(P)) {                             /* orbit 1 (V0 = <x1>) */
            for (i = 0; i < 7; i++) if (f453_pure1(&S, PURE453_1[i], 1)) return 1;
            return f453_m1(&S, 1);
        }
        if (!s453_g1(&S)) return 1;                       /* G1' fails: not yet treated, all completions kept */
        for (i = 0; i < 8; i++) if (f453_pure(&S, PURE453[i], 1)) return 1;
        return 0;
    }
    if (F39_PID == 440) {
        if (s440_orbit1(P)) { s39_init(&S, F39_PID, P); return f440_m4(&S, 1) != 0; }   /* orbit 1 (V0 = <x4>) */
        if (!s440_orbit2(P)) return 1;                    /* not an orbit representative of the ladder: kept */
        return P[9] == 0 && P[11] == 0;                   /* kappa(x2) = kappa(x4) = 0 */
    }
    if (F39_PID != 469) return 1;
    s39_init(&S, F39_PID, P);
    for (i = 0; i < nil; i++) if (f469_plane(&S, il[i][0], il[i][1], 1)) return 1;
    return 0;
}
static int f39_flags(const int *P) {
    S39 S; int i, n = 0;
    if (F39_PID == 453) {
        s39_init(&S, F39_PID, P);
        if (s453_orbit1(P)) {                             /* orbit 1: bits 1 (flagged), 2 (more than one configuration),
                                                             4 (M1), 8 (a pure point of V1), 16 (a pure point of V2) */
            int m = 0;
            for (i = 0; i < 7; i++) if (f453_pure1(&S, PURE453_1[i], 2)) { n++; m |= i < 3 ? 8 : 16; }
            if (f453_m1(&S, 2)) { n++; m |= 4; }
            return n ? 1 | ( n > 1 ? 2 : 0 ) | m : 0;
        }
        if (!s453_g1(&S)) return 128;                     /* G1' fails: not yet treated */
        for (i = 0; i < 8; i++) if (f453_pure(&S, PURE453[i], 2)) n++;
        return n ? 1 + ( n > 1 ? 2 : 0 ) : 0;
    }
    if (F39_PID == 440) {
        if (s440_orbit1(P)) { int m; s39_init(&S, F39_PID, P); m = f440_m4(&S, 2); return m ? 1 | m : 0; }   /* bits 4 (beta), 8 (alpha) */
        if (!s440_orbit2(P)) return 128;                  /* not an orbit representative of the ladder */
        return P[7] < 9 && P[9] == 0 && P[11] == 0;       /* E = <x2~, x4~, w1~> Z elementary abelian */
    }
    if (F39_PID != 469) return 1;
    s39_init(&S, F39_PID, P);
    for (i = 0; i < nil; i++) if (f469_plane(&S, il[i][0], il[i][1], 2)) n++;
    return n ? 1 + ( n > 1 ? 2 : 0 ) : 0;
}
#endif
