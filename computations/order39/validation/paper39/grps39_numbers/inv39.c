/* inv39.c  Isomorphism invariants of groups S of order 3^9 with 3-class 3 and layers 5 | 2 | 2 (parent of order 3^7),
   given by GAP's CodePcGroup.  Input lines "pos type code"; first the targets (file 1), then the list (file 2).
   Invariants: the multiset, over the 3^7 cosets x P_3(S), of ( type of x^3, log_3 |C_S(x)| ), where the type of x^3 is
   0 (x^3 = 1), 1 (in P_3), 2 (in P_2 \ P_3), and the multiset of the same with the type of the coset (x in P_2 or not).
   Output: the lines of the list whose invariants equal those of a target of the same type letter. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
typedef signed char E[9];
static E pw[9], cm[9][9]; static char npw[9], ncm[9][9];
static void mulgen( E a, int g );                 /* a := a * g_g, collection from the right end */
static void mulword( E a, const E w ) { for ( int i = 0; i < 9; i++ ) for ( int k = 0; k < w[i]; k++ ) mulgen( a, i ); }
static void mulgen( E a, int g ) {
    /* a = g_0^{a0} ... g_8^{a8}; move g_g to the left past the g_j, j > g: g_j g_g = g_g g_j [g_j, g_g] */
    int top = -1; for ( int j = g + 1; j < 9; j++ ) if ( a[j] ) { top = j; break; }
    if ( top < 0 ) { if ( ++a[g] == 3 ) { a[g] = 0; if ( npw[g] ) mulword( a, pw[g] ); } return; }
    E t; memcpy( t, a, 9 );
    for ( int j = g + 1; j < 9; j++ ) a[j] = 0;
    a[g]++;
    if ( a[g] == 3 ) { a[g] = 0; if ( npw[g] ) mulword( a, pw[g] ); }
    for ( int j = g + 1; j < 9; j++ ) for ( int k = 0; k < t[j]; k++ ) { mulgen( a, j ); if ( ncm[j][g] ) mulword( a, cm[j][g] ); }
}
static void mul( E r, const E a, const E b ) { E t; memcpy( t, a, 9 ); mulword( t, b ); memcpy( r, t, 9 ); }
/* the commutator [a, b] = (b a)^-1 a b, solved from (b a) c = a b by left division */
static void comm( E c, const E a, const E b ) {
    E ab, x; mul( ab, a, b ); mul( x, b, a ); memset( c, 0, 9 );
    for ( int i = 0; i < 9; i++ ) { int d = ( ab[i] - x[i] + 3 ) % 3; c[i] = d; for ( int k = 0; k < d; k++ ) mulgen( x, i ); }
}
static int rank3( int m[][5], int r, int n ) {
    int rk = 0;
    for ( int c = 0; c < n && rk < r; c++ ) {
        int p = -1; for ( int i = rk; i < r; i++ ) if ( m[i][c] ) { p = i; break; }
        if ( p < 0 ) continue;
        for ( int k = 0; k < n; k++ ) { int t = m[p][k]; m[p][k] = m[rk][k]; m[rk][k] = t; }
        int iv = m[rk][c]; for ( int k = 0; k < n; k++ ) m[rk][k] = m[rk][k] * iv % 3;
        for ( int i = 0; i < r; i++ ) if ( i != rk && m[i][c] ) { int f = m[i][c]; for ( int k = 0; k < n; k++ ) m[i][k] = ( m[i][k] + ( 3 - f ) * m[rk][k] ) % 3; }
        rk++;
    }
    return rk;
}
static int decode( const char *s ) {
    uint32_t L[40]; int n = 0; memset( L, 0, sizeof L );
    for ( ; *s >= '0' && *s <= '9'; s++ ) { uint64_t c = *s - '0'; for ( int i = 0; i < n; i++ ) { uint64_t v = (uint64_t) L[i] * 10 + c; L[i] = (uint32_t) v; c = v >> 32; } if ( c ) L[n++] = (uint32_t) c; if ( n >= 39 ) return 0; }
    uint64_t bits = ( (uint64_t) L[1] << 32 | L[0] ) & ( ( 1ULL << 44 ) - 1 );
    /* shift right by 44 */
    for ( int i = 0; i < 38; i++ ) L[i] = ( L[i+1] >> 12 ) | ( L[i+2] << 20 );
    memset( npw, 0, sizeof npw ); memset( ncm, 0, sizeof ncm ); memset( pw, 0, sizeof pw ); memset( cm, 0, sizeof cm );
    for ( int b = 0; b < 44; b++ ) if ( bits >> b & 1 ) {
        uint64_t r = 0; for ( int i = 39; i >= 0; i-- ) { uint64_t v = r << 32 | L[i]; L[i] = (uint32_t) ( v / 19683 ); r = v % 19683; }
        E t; for ( int k = 8; k >= 0; k-- ) { t[k] = r % 3; r /= 3; }
        if ( b < 8 ) { memcpy( pw[b], t, 9 ); npw[b] = 1; }
        else { int z = 8; for ( int i = 0; i < 9; i++ ) for ( int j = i + 1; j < 9; j++ ) { if ( z == b ) { memcpy( cm[j][i], t, 9 ); ncm[j][i] = 1; } z++; } }
    }
    return 1;
}
static int cubetype( const E x ) { E y; mul( y, x, x ); mul( y, y, x ); for ( int i = 0; i < 7; i++ ) if ( y[i] ) return 2; return ( y[7] || y[8] ) ? 1 : 0; }
typedef struct { int c[3]; int h[2][3][10]; } Inv;
static void inv1( Inv *v ) { /* cube types over V */
    memset( v, 0, sizeof *v );
    for ( int n = 0; n < 243; n++ ) { E x; memset( x, 0, 9 ); int m = n; for ( int i = 0; i < 5; i++ ) { x[i] = m % 3; m /= 3; } v->c[cubetype( x )]++; }
}
static int logcent( const E x ) {
    E g[7], c; int M[7][5], B[7][5];
    /* images [x, g_i] mod P_3 for i = 0..4 in the coordinates 5, 6; kernel by brute force over the 5-dim space */
    int im[5][2]; for ( int i = 0; i < 5; i++ ) { E e; memset( e, 0, 9 ); e[i] = 1; comm( c, x, e ); im[i][0] = c[5]; im[i][1] = c[6]; }
    /* basis of the kernel of v -> sum v_i im_i */
    int A[5][5]; memset( A, 0, sizeof A ); int nb = 0; E ker[5];
    /* row reduce [im | id] */
    int a[5][7]; for ( int i = 0; i < 5; i++ ) { a[i][0] = im[i][0]; a[i][1] = im[i][1]; for ( int k = 0; k < 5; k++ ) a[i][2+k] = i == k; }
    int rk = 0;
    for ( int col = 0; col < 2; col++ ) {
        int p = -1; for ( int i = rk; i < 5; i++ ) if ( a[i][col] ) { p = i; break; }
        if ( p < 0 ) continue;
        for ( int k = 0; k < 7; k++ ) { int t = a[p][k]; a[p][k] = a[rk][k]; a[rk][k] = t; }
        int iv = a[rk][col]; for ( int k = 0; k < 7; k++ ) a[rk][k] = a[rk][k] * iv % 3;
        for ( int i = 0; i < 5; i++ ) if ( i != rk && a[i][col] ) { int f = a[i][col]; for ( int k = 0; k < 7; k++ ) a[i][k] = ( a[i][k] + ( 3 - f ) * a[rk][k] ) % 3; }
        rk++;
    }
    int r = 0;
    for ( int i = rk; i < 5; i++ ) { E e; memset( e, 0, 9 ); for ( int k = 0; k < 5; k++ ) e[k] = a[i][2+k]; comm( c, x, e ); if ( c[5] || c[6] ) { fprintf( stderr, "kernel?\n" ); exit( 2 ); } M[r][0] = c[7]; M[r][1] = c[8]; r++; }
    for ( int i = 5; i < 7; i++ ) { E e; memset( e, 0, 9 ); e[i] = 1; comm( c, x, e ); M[r][0] = c[7]; M[r][1] = c[8]; r++; }
    int r2 = rank3( M, r, 2 );
    (void) g; (void) B; (void) A; (void) nb; (void) ker;
    return 9 - rk - r2;
}
static void inv2( Inv *v ) {
    for ( int n = 0; n < 2187; n++ ) { E x; memset( x, 0, 9 ); int m = n; for ( int i = 0; i < 7; i++ ) { x[i] = m % 3; m /= 3; }
        int inP2 = 1; for ( int i = 0; i < 5; i++ ) if ( x[i] ) inP2 = 0;
        v->h[inP2][cubetype( x )][logcent( x )]++; }
}
#define MAXT 64
static Inv T[MAXT]; static char Tty[MAXT]; static char Tname[MAXT][32]; static int nT;
static char line[4096];
int main( int argc, char **argv ) {
    FILE *f = fopen( argv[1], "r" ); char ty; char name[32], code[2048];
    while ( fgets( line, sizeof line, f ) ) { if ( sscanf( line, "%31s %c %2047s", name, &ty, code ) != 3 ) continue; if ( !decode( code ) ) return 3; inv1( &T[nT] ); inv2( &T[nT] ); Tty[nT] = ty; strcpy( Tname[nT], name );
        printf( "TARGET %s %c cubes %d %d %d; cent:", name, ty, T[nT].c[0], T[nT].c[1], T[nT].c[2] );
        for ( int a = 0; a < 2; a++ ) for ( int b = 0; b < 3; b++ ) for ( int c = 0; c < 10; c++ ) if ( T[nT].h[a][b][c] ) printf( " %s%d,3^%d:%d", a ? "P2:" : "", b, c, T[nT].h[a][b][c] );
        printf( "\n" ); nT++; }
    fclose( f );
    int part = atoi( argv[3] ), of = atoi( argv[4] ); long n = 0, n1 = 0; f = fopen( argv[2], "r" );
    while ( fgets( line, sizeof line, f ) ) {
        n++; if ( n % of != part ) continue;
        if ( sscanf( line, "%31s %c %2047s", name, &ty, code ) != 3 ) continue;
        if ( !decode( code ) ) return 3;
        Inv v; inv1( &v ); int ok = 0; for ( int t = 0; t < nT; t++ ) if ( Tty[t] == ty && !memcmp( v.c, T[t].c, sizeof v.c ) ) ok = 1;
        if ( !ok ) continue; n1++; inv2( &v );
        for ( int t = 0; t < nT; t++ ) if ( Tty[t] == ty && !memcmp( &v, &T[t], sizeof v ) ) printf( "HIT %s %s %s\n", Tname[t], name, code );
    }
    printf( "PART %d: %ld lines read, %ld with the cube types of a target\n", part, n, n1 );
    return 0;
}
