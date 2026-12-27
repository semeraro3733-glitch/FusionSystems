/* Level 0 of the orbit ladder (ladder9.g) for parents with a large nucleus N (dim N = 6 .. 9, up to 8 069 620
   points), 8 December 2026.  The points are the 2-dimensional subspaces X of GF(3)^n (row vectors; X = the row space
   of (P'_N)^T, n = dim N), in reduced row echelon form.  Generator i maps X to X A_i^T, where A_i is the N-block of
   g'^-1 (ladder9.g: P'_N -> A_i P'_N; this is a right action of the group, as in ladder9.g).
   Input (file argv[1]):
     "L0 <n> <k>"   then k lines "A <n^2 digits of A_i, row-major>"
   Output (file argv[2]), one block per orbit, orbits in the order of their least point:
     "O <orbit number> <2n digits of the RREF of the representative, row-major> <orbit size>"
     then up to NS lines "S <l1> <a_1 .. a_l1> <i> <l2> <b_1 .. b_l2>": the Schreier generator
       g_{a_1} ... g_{a_l1} g_i (g_{b_1} ... g_{b_l2})^-1  (generators numbered from 1; it fixes the representative),
     where a and b are the paths in the breadth-first tree from the representative to x and to x g_i.
     All non-tree edges if there are at most 2 NS of them (a full set of Schreier generators); otherwise those at
     the first points of the breadth-first order (at least NS/5), then NW random-walk elements (a random word of
     length LW from the representative to some y, followed by the inverse tree path of y; nearly uniform in the
     stabiliser), then random edges, NS in all.  (Random edges alone can miss a coset of the stabiliser: on
     2187#5878, 60 of them generated a subgroup of index 2, 8 December 2026.)
   ladder9.g adds them until |H| * orbit size = |G| (the orbit-stabiliser check), so a short orbit or a missing
   stabiliser element is caught there; the final orbit count of enum9 against GRPS39 checks the whole ladder.
   Last line: "E <number of orbits> <number of points>".
   cc -O2 -march=native -o lev0 lev0.c */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define MAXN 10
#define MAXK 64
#define NS 100
#define NW 40
#define LW 120
static int n, k, A[MAXK][MAXN][MAXN];
static long long off[MAXN][MAXN], pw3[2 * MAXN + 1], NP;

/* rank of a 2 x n RREF (rows r[0], r[1], entries 0..2) */
static long long rankx(int r[2][MAXN]) {
    int p1 = -1, p2 = -1, j; long long x = 0;
    for (j = 0; j < n; j++) if (r[0][j]) { p1 = j; break; }
    for (j = 0; j < n; j++) if (r[1][j]) { p2 = j; break; }
    for (j = p1 + 1; j < n; j++) if (j != p2) x = 3 * x + r[0][j];
    for (j = p2 + 1; j < n; j++) x = 3 * x + r[1][j];
    return off[p1][p2] + x;
}
static void unrank(long long x, int r[2][MAXN]) {
    int p1, p2, j, nf; long long y;
    for (p1 = 0; p1 < n; p1++) for (p2 = p1 + 1; p2 < n; p2++) {
        nf = 2 * n - p1 - p2 - 3;
        if (x >= off[p1][p2] && x < off[p1][p2] + pw3[nf]) goto found;
    }
    fprintf(stderr, "lev0: unrank %lld\n", x); exit(1);
found:
    y = x - off[p1][p2];
    memset(r, 0, sizeof(int) * 2 * MAXN);
    for (j = n - 1; j > p2; j--) { r[1][j] = y % 3; y /= 3; }
    for (j = n - 1; j > p1; j--) if (j != p2) { r[0][j] = y % 3; y /= 3; }
    r[0][p1] = 1; r[1][p2] = 1; r[0][p2] = 0;
}
/* RREF of a rank-2 pair of rows in place; returns 0 if the rank is < 2 */
static int rref(int r[2][MAXN]) {
    int j, p1 = -1, p2 = -1, c, t[MAXN];
    for (j = 0; j < n && p1 < 0; j++) {
        if (r[0][j]) p1 = j;
        else if (r[1][j]) { memcpy(t, r[0], sizeof t); memcpy(r[0], r[1], sizeof t); memcpy(r[1], t, sizeof t); p1 = j; }
    }
    if (p1 < 0) return 0;
    if (r[0][p1] == 2) for (j = 0; j < n; j++) r[0][j] = (2 * r[0][j]) % 3;
    c = r[1][p1]; if (c) for (j = 0; j < n; j++) r[1][j] = (r[1][j] + 3 * 3 - c * r[0][j]) % 3;
    for (j = p1 + 1; j < n; j++) if (r[1][j]) { p2 = j; break; }
    if (p2 < 0) return 0;
    if (r[1][p2] == 2) for (j = 0; j < n; j++) r[1][j] = (2 * r[1][j]) % 3;
    c = r[0][p2]; if (c) for (j = 0; j < n; j++) r[0][j] = (r[0][j] + 3 * 3 - c * r[1][j]) % 3;
    return 1;
}
static long long image(long long x, int g) {
    int r[2][MAXN], s[2][MAXN], i, j, l, v;
    unrank(x, r);
    for (i = 0; i < 2; i++) for (j = 0; j < n; j++) { v = 0; for (l = 0; l < n; l++) v += r[i][l] * A[g][j][l]; s[i][j] = v % 3; }
    if (!rref(s)) { fprintf(stderr, "lev0: generator %d is singular\n", g + 1); exit(1); }
    return rankx(s);
}
static int32_t *par; static int8_t *pg; static int32_t *orb;
static int path(long long x, int *w) {   /* generators from the root to x, in order of application */
    int l = 0, i, t;
    while (par[x] >= 0) { w[l++] = pg[x]; x = par[x]; }
    for (i = 0; i < l / 2; i++) { t = w[i]; w[i] = w[l - 1 - i]; w[l - 1 - i] = t; }
    return l;
}
static unsigned long long rs = 88172645463325252ULL;
static unsigned long long rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

static void emit(FILE *o, long long x, int g, long long y, int *w1, int *w2) {
    int l, l1 = path(x, w1), l2 = path(y, w2);
    fprintf(o, "S %d", l1); for (l = 0; l < l1; l++) fprintf(o, " %d", w1[l] + 1);
    fprintf(o, " %d %d", g + 1, l2); for (l = 0; l < l2; l++) fprintf(o, " %d", w2[l] + 1);
    fputc('\n', o);
}

int main(int argc, char **argv) {
    FILE *f, *o; char buf[4096]; int i, j, g, p1, p2, *w1, *w2, r[2][MAXN];
    long long x, y, nf, norb = 0, head, tail, *queue, root, osz, ns, cnt;
    if (argc < 3 || !(f = fopen(argv[1], "r"))) { fprintf(stderr, "usage: lev0 in out\n"); return 1; }
    if (fscanf(f, "L0 %d %d", &n, &k) != 2 || n < 2 || n > MAXN - 1 || k < 0 || k > MAXK) { fprintf(stderr, "lev0: header\n"); return 1; }
    for (g = 0; g < k; g++) {
        if (fscanf(f, " A %4095s", buf) != 1 || (int)strlen(buf) != n * n) { fprintf(stderr, "lev0: matrix %d\n", g + 1); return 1; }
        for (i = 0; i < n; i++) for (j = 0; j < n; j++) A[g][i][j] = buf[i * n + j] - '0';
    }
    fclose(f);
    pw3[0] = 1; for (i = 1; i <= 2 * MAXN; i++) pw3[i] = 3 * pw3[i - 1];
    NP = 0;
    for (p1 = 0; p1 < n; p1++) for (p2 = p1 + 1; p2 < n; p2++) { off[p1][p2] = NP; nf = 2 * n - p1 - p2 - 3; NP += pw3[nf]; }
    for (x = 0; x < NP; x += 1 + NP / 1000) { unrank(x, r); if (rankx(r) != x) { fprintf(stderr, "lev0: rank/unrank at %lld\n", x); return 1; } }
    par = malloc(NP * sizeof *par); pg = malloc(NP); orb = malloc(NP * sizeof *orb); queue = malloc(NP * sizeof *queue);
    w1 = malloc(4 * (size_t)NP + 64); w2 = malloc(4 * (size_t)NP + 64);
    if (!par || !pg || !orb || !queue || !w1 || !w2) { fprintf(stderr, "lev0: memory\n"); return 1; }
    for (x = 0; x < NP; x++) orb[x] = -1;
    if (!(o = fopen(argv[2], "w"))) { fprintf(stderr, "lev0: cannot write %s\n", argv[2]); return 1; }
    for (root = 0; root < NP; root++) {
        if (orb[root] >= 0) continue;
        orb[root] = norb; par[root] = -1; pg[root] = -1;
        head = tail = 0; queue[tail++] = root;
        while (head < tail) {
            x = queue[head++];
            for (g = 0; g < k; g++) {
                y = image(x, g);
                if (orb[y] < 0) { orb[y] = norb; par[y] = x; pg[y] = g; queue[tail++] = y; }
                else if (orb[y] != norb) { fprintf(stderr, "lev0: not an action (orbits %d, %lld)\n", orb[y], norb); return 1; }
            }
        }
        osz = tail;
        unrank(root, r);
        fprintf(o, "O %lld ", norb + 1);
        for (i = 0; i < 2; i++) for (j = 0; j < n; j++) fputc('0' + r[i][j], o);
        fprintf(o, " %lld\n", osz);
        /* Schreier generators: all non-tree edges if there are few (then they generate the stabiliser), else
           those at the first points of the BFS order up to NS/3, then random edges */
        ns = 0; cnt = 0;
        for (head = 0; head < osz && (osz * k <= 2 * NS || ns < NS / 5); head++) {
            x = queue[head];
            for (g = 0; g < k; g++) {
                y = image(x, g);
                if (par[y] == x && pg[y] == g) continue;   /* tree edge: trivial */
                emit(o, x, g, y, w1, w2); ns++;
            }
        }
        if (osz * k > 2 * NS) {
            int t, l2;
            for (t = 0; t < NW; t++, ns++) {   /* random walks from the root */
                x = root;
                for (j = 0; j < LW; j++) { g = (int)(rnd() % (unsigned long long)k); w1[j] = g; x = image(x, g); }
                l2 = path(x, w2);
                fprintf(o, "S %d", LW - 1); for (j = 0; j < LW - 1; j++) fprintf(o, " %d", w1[j] + 1);
                fprintf(o, " %d %d", w1[LW - 1] + 1, l2); for (j = 0; j < l2; j++) fprintf(o, " %d", w2[j] + 1);
                fputc('\n', o);
            }
        }
        if (osz * k > 2 * NS)
            for (cnt = 0; ns < NS && cnt < 50 * NS; cnt++) {
                x = queue[(long long)(rnd() % (unsigned long long)osz)]; g = (int)(rnd() % (unsigned long long)k);
                y = image(x, g);
                if (par[y] == x && pg[y] == g) continue;
                emit(o, x, g, y, w1, w2); ns++;
            }
        norb++;
    }
    fprintf(o, "E %lld %lld\n", norb, NP);
    fclose(o);
    fprintf(stderr, "lev0: n = %d, %d generators, %lld points, %lld orbits\n", n, k, NP, norb);
    return 0;
}
