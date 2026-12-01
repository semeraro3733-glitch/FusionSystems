# Sylow 3-subgroups of <PSL_3(64)^2, sigma>, sigma = (phi^a delta^i, phi^b delta^j),
# phi the field automorphism x -> x^4 (order 3), delta = diag(lambda,1,1), lambda of order 9
# (a diagonal automorphism of order 3 mod PSL_3(64)); compared with r3c4.124374 and r3c4.116444.
SizeScreen([200,24]);
LoadPackage("anupq", false);
OUT := "sylow_field_psl64.out"; PrintTo( OUT, "" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
r124374 := PcGroupCode( 26786984046675549817127557133730070943631723090530747057866296000047078268601253657, 3^9 );
r116444 := PcGroupCode( 26786983954486368319606936568217225296624744899284110052760252910017800918311780121, 3^9 );
q := 64; Fq := GF( q ); els := AsList( Fq );
pts := Concatenation( Concatenation( List( els, x -> List( els, y -> [ One( Fq ), x, y ] ) ) ),
                      List( els, x -> [ Zero( Fq ), One( Fq ), x ] ), [ [ Zero( Fq ), Zero( Fq ), One( Fq ) ] ] );
pts := Set( List( pts, Immutable ) ); n := Length( pts );
Out( "points of PG(2,64): ", n, "\n" );
# a map on vectors -> permutation of the points, on the copy with offset 'shift'
permOf := function( fun, shift )
    return PermList( Concatenation( [ 1 .. shift ], List( pts, v -> shift + PositionSorted( pts, NormedRowVector( fun( v ) ) ) ),
                                    [ shift + n + 1 .. 2 * n ] ){[ 1 .. 2 * n ]} );
end;
mat := M -> ( v -> v * M );
frob := v -> List( v, x -> x^4 );
z := PrimitiveRoot( Fq ); mu := z^7;   # order 9
o := One( Fq ); zz := Zero( Fq );
Yhat := [ DiagonalMat( [ mu, mu^-1, o ] ), DiagonalMat( [ o, mu, mu^-1 ] ), [ [ zz, o, zz ], [ zz, zz, o ], [ o, zz, zz ] ] * o ];
delta := DiagonalMat( [ mu, o, o ] );
Out( "det(delta) is a cube in GF(64)*: ", ForAny( AsList( Fq ), x -> x <> zz and x^3 = DeterminantMat( delta ) ), "\n" );
# phi^a delta^i as a map on vectors (first phi^a, then delta^i)
fd := function( a, i ) return v -> ( frob^a )( v ) * delta^i; end;
FPow := function( fun, k ) local r; r := v -> v; if k = 0 then return r; fi; return v -> CallFuncList( fun, [ ( FPow( fun, k - 1 ) )( v ) ] ); end;
fdmap := function( a, i ) return function( v ) local w, k; w := v; for k in [ 1 .. a ] do w := frob( w ); od; return w * delta^i; end; end;
Y1 := List( Yhat, M -> permOf( mat( M ), 0 ) );
Y2 := List( Yhat, M -> permOf( mat( M ), n ) );
T := Group( Concatenation( Y1, Y2 ) );
Out( "|T| = 3^", LogInt( Size( T ), 3 ), "\n" );
res := [];
for a in [ 0 .. 2 ] do for i in [ 0 .. 2 ] do for b in [ 0 .. 2 ] do for j in [ 0 .. 2 ] do
    if [ a, i ] = [ 0, 0 ] and [ b, j ] = [ 0, 0 ] then continue; fi;
    # up to swapping the two factors
    if [ b, j ] < [ a, i ] then continue; fi;
    sigma := permOf( fdmap( a, i ), 0 ) * permOf( fdmap( b, j ), n );
    S := ClosureGroup( T, sigma );
    if Size( S ) <> 3^9 then Out( [ a, i, b, j ], ": |S| = ", Size( S ), "\n" ); continue; fi;
    P := Image( IsomorphismPcGroup( S ) );
    t1 := IsIsomorphicPGroup( P, r124374 ); t2 := IsIsomorphicPGroup( P, r116444 );
    Out( "sigma = (phi^", a, " delta^", i, ", phi^", b, " delta^", j, "): |Z| = ", Size( Centre( P ) ),
         ", indecomposable: ", Length( DirectFactorsOfGroup( P ) ) = 1,
         ", ~ r3c4.124374: ", t1, ", ~ r3c4.116444: ", t2, "\n" );
od; od; od; od;
Out( "DONE\n" );
