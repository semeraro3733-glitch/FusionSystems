/* Necessary conditions for a saturated fusion system F with O_3(F) = 1 on a descendant S of Q = SmallGroup(729,425)
   of order 3^9 (notes.md, section "Z-movers"; version 2 of 8 December 2026 with case A.2* in II.2(ii); version 4 of 9 December 2026 with the two refinements of I.2-4); S is given by P[0..12] (vectors in GF(3)^3 coded as x0 + 3 x1 + 9 x2):
   tau_b, tau_c, s_bb, s_bc, s_cc, w, gam_a, gam_b, gam_c, kap_a, kap_b, kap_c, kap_y (param425.g).
   f425_flags returns a bit mask: 1 G1 fails (C_S(R) > R), 2 II.0, 4 II.2(i), 8 II.2(ii), 16 II.3, 32 I.2-3, 64 I.2-4.
   A group with mask 0 carries no such F (by the lemmas). */
#include <string.h>
#ifndef I24_PATTERN
#define I24_PATTERN 1
#endif
#ifndef I24_TRANSV
#define I24_TRANSV 1
#endif
static int ADD3[27][27], SM3[3][27];
static int NSP; static unsigned SPMASK[28]; static int SPDIM[28]; static int SPADD[28][27];
static int f425_inited = 0;
static int v3(int a, int b, int c) { return (a % 3 + 3) % 3 + 3 * ((b % 3 + 3) % 3) + 9 * ((c % 3 + 3) % 3); }
static int spidx(unsigned m) { int i; for (i = 0; i < NSP; i++) if (SPMASK[i] == m) return i; SPMASK[NSP] = m; return NSP++; }
static void f425_init(void) {
    int u, v, k, i;
    if (f425_inited) return;
    for (u = 0; u < 27; u++) for (v = 0; v < 27; v++) ADD3[u][v] = v3(u % 3 + v % 3, u / 3 % 3 + v / 3 % 3, u / 9 + v / 9);
    for (k = 0; k < 3; k++) for (v = 0; v < 27; v++) SM3[k][v] = v3(k * (v % 3), k * (v / 3 % 3), k * (v / 9));
    NSP = 0; spidx(1u);  /* {0} */
    for (i = 0; i < NSP; i++) {
        unsigned m = SPMASK[i]; int c = 0;
        for (v = 0; v < 27; v++) if (m >> v & 1) c++;
        SPDIM[i] = c == 1 ? 0 : c == 3 ? 1 : c == 9 ? 2 : 3;
        for (v = 0; v < 27; v++) {
            unsigned nm = m;
            if (!(m >> v & 1)) { int s; for (s = 0; s < 27; s++) if (m >> s & 1) { nm |= 1u << ADD3[s][v]; nm |= 1u << ADD3[s][SM3[2][v]]; } }
            SPADD[i][v] = spidx(nm);
        }
    }
    f425_inited = 1;
}
#define ADDV(a, b) ADD3[a][b]
#define SMV(k, a) SM3[((k) % 3 + 3) % 3][a]
static int lin2(int c1, int v1, int c2, int v2) { return ADDV(SMV(c1, v1), SMV(c2, v2)); }
static int lin3(int c1, int v1, int c2, int v2, int c3, int v3_) { return ADDV(ADDV(SMV(c1, v1), SMV(c2, v2)), SMV(c3, v3_)); }
static int span_of(const int *v, int n) { int s = 0, i; for (i = 0; i < n; i++) s = SPADD[s][v[i]]; return s; }
static int in_sp(int s, int v) { return SPMASK[s] >> v & 1; }

typedef struct { int P[13]; } G425;
#define TB g->P[0]
#define TC g->P[1]
#define SBB g->P[2]
#define SBC g->P[3]
#define SCC g->P[4]
#define WW g->P[5]
#define GA g->P[6]
#define GB g->P[7]
#define GC g->P[8]
#define KA g->P[9]
#define KB g->P[10]
#define KC g->P[11]
#define KY g->P[12]
static int f_tau(const G425 *g, int u1, int u2) { return lin2(u1, TB, u2, TC); }
static int f_sigma(const G425 *g, int u1, int u2, int v1, int v2) { return lin3(u1 * v1, SBB, u1 * v2 + u2 * v1, SBC, u2 * v2, SCC); }
static int f_gamma(const G425 *g, int al, int be, int ga) { return lin3(al, GA, be, GB, ga, GC); }
static int f_beta(const G425 *g, int u1, int u2, int al, int be, int ga) { return ADDV(SMV(al, f_tau(g, u1, u2)), f_sigma(g, u1, u2, be, ga)); }
static void f_N(const G425 *g, int al, int be, int ga, int *N) { N[0] = f_gamma(g, al, be, ga); N[1] = f_beta(g, 1, 0, al, be, ga); N[2] = f_beta(g, 0, 1, al, be, ga); }
static int Napp(const int *N, int ry, int rb, int rc) { return lin3(ry, N[0], rb, N[1], rc, N[2]); }
static int f_kappa(const G425 *g, int al, int be, int ga, int de) {
    int r = ADDV(lin3(al, KA, be, KB, ga, KC), SMV(de, KY));
    if (al % 3) { r = ADDV(r, f_tau(g, be, ga)); r = ADDV(r, SMV(-al, f_sigma(g, be, ga, be, ga))); }
    return r;
}
/* elements of A = Ahat/Z: x[0..4] = (beta, gamma, delta, u1, u2) */
static int f_omega(const G425 *g, const int *x, const int *y) {
    int r = SMV(-(x[0] * y[1] - x[1] * y[0]), WW);
    r = ADDV(r, SMV(x[2], lin2(y[0], GB, y[1], GC)));
    r = ADDV(r, SMV(-y[2], lin2(x[0], GB, x[1], GC)));
    r = ADDV(r, f_sigma(g, x[3], x[4], y[0], y[1]));
    r = ADDV(r, SMV(-1, f_sigma(g, y[3], y[4], x[0], x[1])));
    return r;
}
static int f_kappaA(const G425 *g, const int *x) { return lin3(x[0], KB, x[1], KC, x[2], KY); }
static int rank3(int a, int b, int c) { int v[3] = { a, b, c }; return SPDIM[span_of(v, 3)]; }

/* lines of GF(3)^3 (normalised: first non-zero coordinate 1), as triples */
static int LINES3[13][3]; static int NL3 = 0;
static const int LINESB[4][2] = { { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, 2 } };
static const int COMPB[4][2] = { { 0, 1 }, { 1, 0 }, { 0, 1 }, { 0, 1 } };
static void lines_init(void) {
    int a, b, c;
    if (NL3) return;
    for (a = 0; a < 3; a++) for (b = 0; b < 3; b++) for (c = 0; c < 3; c++) {
        int f = a ? a : b ? b : c;
        if (f == 1) { LINES3[NL3][0] = a; LINES3[NL3][1] = b; LINES3[NL3][2] = c; NL3++; }
    }
}
static int t_g1fail(const G425 *g) {
    int i, N[3];
    for (i = 0; i < 13; i++) { f_N(g, LINES3[i][0], LINES3[i][1], LINES3[i][2], N); if (!N[0] && !N[1] && !N[2]) return 1; }
    return 0;
}
static int t_II0(const G425 *g) {
    int i, N[3];
    if (KY) return 0;
    for (i = 0; i < 13; i++) { f_N(g, LINES3[i][0], LINES3[i][1], LINES3[i][2], N); if (rank3(N[0], N[1], N[2]) < 3) return 0; }
    return 1;
}
static int t_II2i(const G425 *g) {
    int ih, j, l1, l2, m1;
    for (ih = 0; ih < 4; ih++) {
        int h1 = LINESB[ih][0], h2 = LINESB[ih][1], p1 = COMPB[ih][0], p2 = COMPB[ih][1];
        int shhp, gh, kh;
        if (f_sigma(g, h1, h2, h1, h2)) continue;
        shhp = f_sigma(g, h1, h2, p1, p2);
        if (!shhp) continue;
        gh = f_gamma(g, 0, h1, h2); kh = f_kappa(g, 0, h1, h2, 0);
        for (j = 0; j < 3; j++) {
            int v01 = j * p1 % 3, v02 = j * p2 % 3;
            if (ADDV(f_tau(g, h1, h2), f_sigma(g, h1, h2, v01, v02))) continue;
            for (l1 = 0; l1 < 3; l1++) for (l2 = 0; l2 < 3; l2++) {
                int x1 = (v01 + l2 * h1) % 3, x2 = (v02 + l2 * h2) % 3, gx, bx;
                if (f_kappa(g, 1, x1, x2, l1)) continue;
                gx = f_gamma(g, 1, x1, x2); bx = f_beta(g, p1, p2, 1, x1, x2);
                for (m1 = 0; m1 < 3; m1++) {
                    int vv[4], s;
                    if (ADDV(gx, SMV(m1, bx))) continue;
                    vv[0] = bx; vv[1] = ADDV(gh, SMV(m1, f_sigma(g, p1, p2, h1, h2))); vv[2] = KY; vv[3] = kh;
                    s = span_of(vv, 4);
                    if (SPDIM[s] == 2 && !in_sp(s, shhp)) return 1;
                }
            }
        }
    }
    return 0;
}
/* A.2* (correction of 8 December 2026, notes.md section "Z-movers", case A.2): E = <R, a', h> with Z <= Phi(E)
   (Z_0(E) = Z), z_h in Z(E) and sigma(h, h') <> 0.  Then Phi(E) = <z_h> Z, L = O^{3'}(Aut_F(E)) = SL_2(3) acts on
   W = E/Phi(E) as N + T (natural + trivial) and on Phi(E) as N + T^2, and Z = C_Phi(E)(h') is not L-invariant.  The
   necessary conditions for such an L: there are p, v, x in GF(3) with (T_W = <y + p z_h', h + q z_h'>, N_W = <z_h',
   n_2 = a' + x y + v h>, T_Phi = C_Phi(E)(L) a plane of Z without sigma = sigma(h, h')):
   (K) the cube map kills N_W: kappa(a') + x kappa_y + v kappa_h = 0;
   (C1) [n_2, y z_h'^p] = 0: gamma(a') + p N_a'(z_h') + v gamma(h) + v p sigma = 0;
   (T) kappa_y, kappa_h, [z_h', n_2] = N_a'(z_h') + v sigma, [y z_h'^p, h] = gamma(h) + p sigma lie in a plane without sigma;
   (Zc) Z(E)/Phi(E) <= T_W cap R/Phi(E): ker N_a' cap ker N_h <= <z_h, y + p z_h'> in R/Z. */
static int a2star(const G425 *g, int h1, int h2, int p1, int p2, int v01, int v02, const int *KEl, int nke) {
    int sig = f_sigma(g, h1, h2, p1, p2), ka = f_kappa(g, 1, v01, v02, 0), kh = f_kappa(g, 0, h1, h2, 0);
    int ga = f_gamma(g, 1, v01, v02), gh = f_gamma(g, 0, h1, h2), naz = f_beta(g, p1, p2, 1, v01, v02);
    int p, v, x, i;
    for (p = 0; p < 3; p++) {
        int TY = SPADD[SPADD[0][v3(0, h1, h2)]][v3(1, p * p1, p * p2)], okz = 1;
        for (i = 0; i < nke && okz; i++) if (!in_sp(TY, KEl[i])) okz = 0;
        if (!okz) continue;
        for (v = 0; v < 3; v++) {
            int vv[4], X;
            if (ADDV(ADDV(ga, SMV(p, naz)), ADDV(SMV(v, gh), SMV(v * p, sig)))) continue;
            vv[0] = KY; vv[1] = kh; vv[2] = ADDV(naz, SMV(v, sig)); vv[3] = ADDV(gh, SMV(p, sig));
            X = span_of(vv, 4);
            if (in_sp(X, sig)) continue;
            for (x = 0; x < 3; x++) if (!ADDV(ka, ADDV(SMV(x, KY), SMV(v, kh)))) return 1;
        }
    }
    return 0;
}
static int t_II2ii(const G425 *g) {
    int ih, j, r;
    for (ih = 0; ih < 4; ih++) {
        int h1 = LINESB[ih][0], h2 = LINESB[ih][1], p1 = COMPB[ih][0], p2 = COMPB[ih][1];
        int Nh[3], Nhp[3], kh = f_kappa(g, 0, h1, h2, 0);
        f_N(g, 0, h1, h2, Nh); f_N(g, 0, p1, p2, Nhp);
        for (j = 0; j < 3; j++) {
            int v01 = j * p1 % 3, v02 = j * p2 % 3, Na[3], vv[9], z0e, nke = 0, zhin = 0, ok = 0, KEl[26];
            f_N(g, 1, v01, v02, Na);
            vv[0] = Na[0]; vv[1] = Na[1]; vv[2] = Na[2]; vv[3] = Nh[0]; vv[4] = Nh[1]; vv[5] = Nh[2];
            vv[6] = f_kappa(g, 1, v01, v02, 0); vv[7] = kh; vv[8] = KY;
            z0e = span_of(vv, 9);
            for (r = 1; r < 27; r++) {
                int ry = r % 3, rb = r / 3 % 3, rc = r / 9;
                if (Napp(Na, ry, rb, rc) || Napp(Nh, ry, rb, rc)) continue;
                KEl[nke++] = r;
                if (ry == 0 && rb == h1 && rc == h2) zhin = 1;
                if ((!KY || ry == 0) && !in_sp(z0e, Napp(Nhp, ry, rb, rc))) ok = 1;
            }
            if (!nke) continue;
            if (SPDIM[z0e] == 3) {   /* Z <= Phi(E): Z = Phi(E) cap Z(E) unless z_h is in Z(E); then A.2* */
                if (zhin && f_sigma(g, h1, h2, p1, p2) && a2star(g, h1, h2, p1, p2, v01, v02, KEl, nke)) return 1;
                continue;
            }
            if (zhin && f_sigma(g, h1, h2, p1, p2)) ok = 1;
            if (ok) return 1;
        }
    }
    return 0;
}
static int t_II3(const G425 *g) {
    int vv[9], phiA, x[5], e[5], i, n, rad[243], nrad = 0, Na[3];
    vv[0] = WW; vv[1] = GB; vv[2] = GC; vv[3] = SBB; vv[4] = SBC; vv[5] = SCC; vv[6] = KB; vv[7] = KC; vv[8] = KY;
    phiA = span_of(vv, 9);
    if (SPDIM[phiA] == 3) return 0;
    /* the radical of omega on A (all 243 elements) */
    for (n = 0; n < 243; n++) {
        int ok = 1, k, m = n;
        for (k = 0; k < 5; k++) { x[k] = m % 3; m /= 3; }
        for (i = 0; i < 5 && ok; i++) { for (k = 0; k < 5; k++) e[k] = (k == i); if (f_omega(g, x, e)) ok = 0; }
        if (ok) rad[nrad++] = n;
    }
    if (nrad == 1) return 0;
    f_N(g, 1, 0, 0, Na);
    /* chain 0 <= Phi(Ahat) <= O = Omega_1(Z(Ahat)) <= Z(Ahat); fail iff [O, a] <= Phi(Ahat) and [Z(Ahat), a] <= O */
    {
        int isO[243], k;
        memset(isO, 0, sizeof isO);
        for (i = 0; i < nrad; i++) {
            int m = rad[i];
            for (k = 0; k < 5; k++) { x[k] = m % 3; m /= 3; }
            if (!f_kappaA(g, x)) {
                isO[rad[i]] = 1;
                if (x[0] || x[1]) return 1;
                if (!in_sp(phiA, Napp(Na, x[2], x[3], x[4]))) return 1;
            }
        }
        for (i = 0; i < nrad; i++) {
            int m = rad[i];
            for (k = 0; k < 5; k++) { x[k] = m % 3; m /= 3; }
            if (x[0] || x[1]) {
                int zv = 27 * x[0] + 81 * x[1];   /* (0,0,0,x0,x1) */
                if (!isO[zv]) return 1;
            }
        }
    }
    return 0;
}
static void RtoA(int ry, int rb, int rc, int *x) { x[0] = 0; x[1] = 0; x[2] = ry; x[3] = rb; x[4] = rc; }
static int t_I23(const G425 *g) {
    int Nb[3], Nc[3], it;
    f_N(g, 0, 1, 0, Nb); f_N(g, 0, 0, 1, Nc);
    for (it = 0; it < 13; it++) {
        int t0 = LINES3[it][0], t1 = LINES3[it][1], t2 = LINES3[it][2];
        int r1[3] = { 0, 0, 0 }, r2[3] = { 0, 0, 0 }, q[4][3], kt, l1, l2, m1, m2, i, k, tA[5];
        int tv = v3(t0, t1, t2), sp_t, found;
        if (Napp(Nb, t0, t1, t2) || Napp(Nc, t0, t1, t2)) continue;
        sp_t = SPADD[0][tv];
        /* complement r1, r2 */
        found = 0;
        for (i = 1; i < 27 && !found; i++) if (!in_sp(sp_t, i)) { r1[0] = i % 3; r1[1] = i / 3 % 3; r1[2] = i / 9; found = 1; }
        found = 0;
        for (i = 1; i < 27 && !found; i++) { int s2 = SPADD[sp_t][v3(r1[0], r1[1], r1[2])]; if (!in_sp(s2, i)) { r2[0] = i % 3; r2[1] = i / 3 % 3; r2[2] = i / 9; found = 1; } }
        for (k = 0; k < 3; k++) { q[0][k] = r1[k]; q[1][k] = r2[k]; q[2][k] = (r1[k] + r2[k]) % 3; q[3][k] = (r1[k] + 2 * r2[k]) % 3; }
        RtoA(t0, t1, t2, tA); kt = f_kappaA(g, tA);
        for (l1 = 0; l1 < 3; l1++) for (l2 = 0; l2 < 3; l2++) for (m1 = 0; m1 < 3; m1++) for (m2 = 0; m2 < 3; m2++) {
            int x1[5], x2[5], vv[3], Kk, X = -1, ok = 1, bg;
            x1[0] = 1; x1[1] = 0; x1[2] = (l1 * r1[0] + l2 * r2[0]) % 3; x1[3] = (l1 * r1[1] + l2 * r2[1]) % 3; x1[4] = (l1 * r1[2] + l2 * r2[2]) % 3;
            x2[0] = 0; x2[1] = 1; x2[2] = (m1 * r1[0] + m2 * r2[0]) % 3; x2[3] = (m1 * r1[1] + m2 * r2[1]) % 3; x2[4] = (m1 * r1[2] + m2 * r2[2]) % 3;
            if (f_omega(g, x1, x2)) continue;
            vv[0] = f_kappaA(g, x1); vv[1] = f_kappaA(g, x2); vv[2] = kt;
            Kk = span_of(vv, 3);
            if (SPDIM[Kk] > 1) continue;
            if (!kt && SPDIM[Kk] == 1) continue;
            for (i = 0; i < 4 && ok; i++) {
                int Xr = SPADD[SPADD[Kk][Napp(Nb, q[i][0], q[i][1], q[i][2])]][Napp(Nc, q[i][0], q[i][1], q[i][2])];
                if (SPDIM[Xr] != SPDIM[Kk] + 2) ok = 0;
                else if (X < 0) X = Xr; else if (Xr != X) ok = 0;
            }
            if (!ok) continue;
            for (bg = 0; bg < 4 && ok; bg++) {
                int b1 = LINESB[bg][0], b2 = LINESB[bg][1];
                int w1 = lin2(b1, Napp(Nb, r1[0], r1[1], r1[2]), b2, Napp(Nc, r1[0], r1[1], r1[2]));
                int w2 = lin2(b1, Napp(Nb, r2[0], r2[1], r2[2]), b2, Napp(Nc, r2[0], r2[1], r2[2]));
                if (in_sp(Kk, w1) && in_sp(Kk, w2)) ok = 0;
            }
            if (ok) return 1;
        }
    }
    return 0;
}
static int t_I24(const G425 *g) {
    int ih;
    for (ih = 0; ih < 4; ih++) {
        int h1 = LINESB[ih][0], h2 = LINESB[ih][1], p1 = COMPB[ih][0], p2 = COMPB[ih][1];
        int Nh[3], Nhp[3], T[27], nT = 0, r, t1 = -1, t2 = -1, r0 = -1, spT, lam, mu;
        f_N(g, 0, h1, h2, Nh);
        if (rank3(Nh[0], Nh[1], Nh[2]) != 1) continue;
        /* (9 December 2026) sigma(h, .) = 0: a normalizes E, |N_S(E) : E| = 9, and pattern32 excludes E (notes.md) */
        if (I24_PATTERN && !Nh[1] && !Nh[2]) continue;
        f_N(g, 0, p1, p2, Nhp);
        for (r = 1; r < 27; r++) if (!Napp(Nh, r % 3, r / 3 % 3, r / 9)) T[nT++] = r;
        t1 = T[0];
        for (r = 0; r < nT; r++) if (!in_sp(SPADD[0][t1], T[r])) { t2 = T[r]; break; }
        spT = SPADD[SPADD[0][t1]][t2];
        for (r = 1; r < 27; r++) if (!in_sp(spT, r)) { r0 = r; break; }
        for (lam = 0; lam < 3; lam++) for (mu = 0; mu < 3; mu++) {
            int xh[5], xhp[5], Eb[4][5], vv[6], phiE, c[4], k, i, t1A[5], t2A[5], r0A[5];
            RtoA(r0 % 3, r0 / 3 % 3, r0 / 9, r0A);
            for (k = 0; k < 5; k++) { xh[k] = (k == 0 ? h1 : k == 1 ? h2 : 0) + lam * r0A[k]; xh[k] %= 3; xhp[k] = (k == 0 ? p1 : k == 1 ? p2 : 0) + mu * r0A[k]; xhp[k] %= 3; }
            /* the central element of E with image h is xh + t (t in T); omega(xh + t, xhp) = omega(xh, xhp) + N_{h'}(t) */
            if (!in_sp(SPADD[SPADD[0][Napp(Nhp, t1 % 3, t1 / 3 % 3, t1 / 9)]][Napp(Nhp, t2 % 3, t2 / 3 % 3, t2 / 9)], f_omega(g, xh, xhp))) continue;
            RtoA(t1 % 3, t1 / 3 % 3, t1 / 9, t1A); RtoA(t2 % 3, t2 / 3 % 3, t2 / 9, t2A);
            vv[0] = Napp(Nhp, t1 % 3, t1 / 3 % 3, t1 / 9); vv[1] = Napp(Nhp, t2 % 3, t2 / 3 % 3, t2 / 9);
            vv[2] = f_kappaA(g, xh); vv[3] = f_kappaA(g, xhp); vv[4] = f_kappaA(g, t1A); vv[5] = f_kappaA(g, t2A);
            phiE = span_of(vv, 6);
            if (SPDIM[phiE] == 3) continue;
            /* (9 December 2026, second step) r0 acts on E/Phi(E) as a transvection or trivially, i.e. [E, r0]Phi(E)/Phi(E)
               = <N_h(r0), N_h'(r0)>Phi(E)/Phi(E) has order at most 3: E is not essential (notes.md, "Refinement of I.2-4,
               second step": Henke's theorem, phi = -1 on the natural module extends to a reflection of Ahat/Z with
               -1-vector outside R/Z, and neither Case A nor Case B is possible, refl.g) */
            if (I24_TRANSV && SPDIM[SPADD[SPADD[phiE][Napp(Nh, r0 % 3, r0 / 3 % 3, r0 / 9)]][Napp(Nhp, r0 % 3, r0 / 3 % 3, r0 / 9)]] <= SPDIM[phiE] + 1) continue;
            for (k = 0; k < 5; k++) { Eb[0][k] = t1A[k]; Eb[1][k] = t2A[k]; Eb[2][k] = xh[k]; Eb[3][k] = xhp[k]; }
            /* some e in Omega_1(Z(E)) with [e, r0] not in Phi(E) */
            for (c[0] = 0; c[0] < 3; c[0]++) for (c[1] = 0; c[1] < 3; c[1]++) for (c[2] = 0; c[2] < 3; c[2]++) for (c[3] = 0; c[3] < 3; c[3]++) {
                int e[5], central = 1;
                if (!c[0] && !c[1] && !c[2] && !c[3]) continue;
                for (k = 0; k < 5; k++) e[k] = (c[0] * Eb[0][k] + c[1] * Eb[1][k] + c[2] * Eb[2][k] + c[3] * Eb[3][k]) % 3;
                if (f_kappaA(g, e)) continue;
                for (i = 0; i < 4 && central; i++) if (f_omega(g, e, Eb[i])) central = 0;
                if (!central) continue;
                if (!in_sp(phiE, f_omega(g, e, r0A))) return 1;
            }
        }
    }
    return 0;
}
static int f425_flags(const G425 *g) {
    int f = 0;
    f425_init(); lines_init();
    if (t_g1fail(g)) f |= 1;
    if (t_II0(g)) f |= 2;
    if (t_II2i(g)) f |= 4;
    if (t_II2ii(g)) f |= 8;
    if (t_II3(g)) f |= 16;
    if (t_I23(g)) f |= 32;
    if (t_I24(g)) f |= 64;
    return f;
}
