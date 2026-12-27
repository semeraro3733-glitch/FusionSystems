# Check for Lemma T469 (notes.md, section "Aut(S) a 3-group"; 8 December 2026).  For each B3 line X of 729#469
# (dim beta(W, X) = 2), E1 = X~ Phi = N_S(E): the commutator map c of E1/Z = X + W, the group A_c <= GL_4(3) of
# its automorphisms (the stabiliser of ker(c) in Lambda^2), the set Lines of c-isotropic planes, and the group R of the
# elements of A_c trivial on W and on (E1/Z)/W.  Checks: (a) |Lines| = 10, (b) |R| = 9, (c) Stab_{A_c}(W) <= N(R),
# (d) R fixes W and is transitive on the other 9 lines.  Expected output: 9 lines with all checks true.
#   run: gap -q heis469.g
F := GF(3); o := One( F );
FC := function( j, i )   # f(x_j, x_i), j > i, as [a, b] = w1^a w2^b (729#469)
    if [ j, i ] = [ 3, 1 ] then return [ 1, 0 ]; elif [ j, i ] = [ 4, 1 ] then return [ 0, 1 ];
    elif [ j, i ] = [ 3, 2 ] then return [ 0, 1 ]; elif [ j, i ] = [ 4, 2 ] then return [ 2, 0 ]; else return [ 0, 0 ]; fi; end;
fV := function( u, v ) local r, j, i, c; r := [ 0, 0 ] * o;
    for j in [ 2 .. 4 ] do for i in [ 1 .. j - 1 ] do c := u[j] * v[i] - u[i] * v[j]; r := r + c * FC( j, i ) * o; od; od; return r; end;
e := IdentityMat( 3, F );
B1 := [ 0 * e[1], e[1], e[2], e[3] ]; B2 := [ e[1], 0 * e[1], e[3], -e[2] ];
beta := function( w, x ) return Sum( [ 1 .. 4 ], i -> w[1] * x[i] * B1[i] + w[2] * x[i] * B2[i] ); end;
pairs := Combinations( [ 1 .. 4 ], 2 );
wedge2 := g -> List( pairs, p -> List( pairs, q -> g[p[1]][q[1]] * g[p[2]][q[2]] - g[p[1]][q[2]] * g[p[2]][q[1]] ) );
wedgevec := function( u, v ) return List( pairs, p -> u[p[1]] * v[p[2]] - u[p[2]] * v[p[1]] ); end;
act := function( K, g ) return Immutable( TriangulizedMat( K * wedge2( g ) ) ); end;
G := GL( 4, 3 );
V4 := F^4;
planes := List( Subspaces( V4, 2 ), U -> List( CanonicalBasis( U ), List ) );
iso := Filtered( planes, U -> fV( U[1], U[2] ) = [ 0, 0 ] * o );
Print( "isotropic planes of f: ", Length( iso ), "\n" );
nok := 0;
for XX in iso do
    x := XX;
    D := VectorSpace( F, Concatenation( List( x, xx -> [ beta( [ o, 0*o ], xx ), beta( [ 0*o, o ], xx ) ] ) ) );
    if Dimension( D ) <> 2 then continue; fi;
    # basis of E1/Z: b1 = x[1], b2 = x[2], b3 = w1, b4 = w2; c(b_a, b_b) for a < b
    cb := function( a, b )
        if a <= 2 and b <= 2 then return 0 * e[1]; fi;
        if a >= 3 and b >= 3 then return 0 * e[1]; fi;
        return beta( IdentityMat( 2, F )[ b - 2 ], x[a] );
    end;
    C := List( pairs, p -> cb( p[1], p[2] ) );            # 6 x 3: row of e_a ^ e_b
    K := Immutable( TriangulizedMat( NullspaceMat( C ) ) );
    if Length( K ) <> 4 then Error( "rank" ); fi;
    Ac := Stabilizer( G, K, act );
    # isotropic 2-spaces of c
    iso2 := Filtered( planes, U -> IsZero( wedgevec( U[1], U[2] ) * C ) );
    Wsp := [ [ 0, 0, 1, 0 ], [ 0, 0, 0, 1 ] ] * o;
    # R: g with b3 g = b3, b4 g = b4, b1 g - b1, b2 g - b2 in W
    R := Filtered( Elements( Ac ), g -> g[3] = Wsp[1] and g[4] = Wsp[2] and g[1]{[1,2]} = [ o, 0*o ] and g[2]{[1,2]} = [ 0*o, o ] );
    R := Group( R );
    StW := Stabilizer( Ac, Wsp, OnSubspacesByCanonicalBasis );
    NR := Normalizer( Ac, R );
    orbs := Orbits( R, iso2, OnSubspacesByCanonicalBasis );
    a := Length( iso2 ) = 10; b := Size( R ) = 9; c := IsSubgroup( NR, StW );
    d := SortedList( List( orbs, Length ) ) = [ 1, 9 ] and Wsp in iso2;
    Print( "X = ", List( x, v -> List( v, IntFFE ) ), ": |A_c| = ", Size( Ac ), " = ", Collected( Factors( Size( Ac ) ) ),
           ", |Lines| = ", Length( iso2 ), ", |R| = ", Size( R ), ", Stab(W) <= N(R): ", c,
           ", R-orbits on Lines: ", List( orbs, Length ), " -> ", a and b and c and d, "\n" );
    if a and b and c and d then nok := nok + 1; fi;
od;
Print( "lines with all checks true: ", nok, "\n" );
QUIT;
