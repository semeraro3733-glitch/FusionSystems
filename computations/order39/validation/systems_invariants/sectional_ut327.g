# The sectional rank of UT_3(27) (1 December 2026; the depth-first search of sectional39.g ran out of 3 GB).
# S = UT_3(27) has class 2 and exponent 3, Z = Z(S) = S' = Phi(S) of order 3^3 and S/Z = GF(27)^2 = GF(3)^6, with
# commutator map beta(x,y) = x1*y2 - x2*y1 in GF(27) = Z.  For H <= S with image V in S/Z, Phi(H) = H' = <beta(V,V)>
# (exponent 3), so d(H) = dim V + dim(H meet Z) - dim <beta(V,V)>, which is largest for H meet Z = Z.  Hence the
# sectional rank is 3 + max over the subspaces V of GF(3)^6 of dim V - dim <beta(V,V)>.
SetPrintFormattingStatus( "*stdout*", false );
F := GF( 27 ); B := Basis( F, [ Z(27)^0, Z(27), Z(27)^2 ] );
emb := v -> [ v{[1..3]} * BasisVectors( B ), v{[4..6]} * BasisVectors( B ) ];
beta := function( v, w ) local x, y; x := emb( v ); y := emb( w ); return Coefficients( B, x[1]*y[2] - x[2]*y[1] ); end;
best := 0; arg := fail; count := 0;
for k in [ 0 .. 6 ] do
    for U in Subspaces( GF(3)^6, k ) do
        count := count + 1;
        bv := BasisVectors( Basis( U ) );
        vals := Concatenation( List( [ 1 .. k ], i -> List( [ i + 1 .. k ], j -> beta( bv[i], bv[j] ) ) ) );
        r := 0;
        if Length( vals ) > 0 then r := RankMat( vals ); fi;
        if k - r > best then best := k - r; arg := [ k, r ]; fi;
    od;
od;
Print( count, " subspaces; max dim V - dim <beta(V,V)> = ", best, " (dim V = ", arg[1], ", dim <beta> = ", arg[2],
       "), so the sectional rank of UT_3(27) is ", 3 + best, "\n" );
QUIT;
