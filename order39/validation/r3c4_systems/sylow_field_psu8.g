# Sylow 3-subgroups of <PSU_3(8)^2, sigma>, sigma = (phi^a delta^i, phi^b delta^j): phi the field automorphism x -> x^4
# of GF(64) (order 3), delta a unitary matrix with det of order 9 (diagonal automorphism of order 3 mod PSU_3(8)).
SizeScreen([200,24]);
LoadPackage("anupq", false);
OUT := "sylow_field_psu8.out"; PrintTo( OUT, "" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
r124374 := PcGroupCode( 26786984046675549817127557133730070943631723090530747057866296000047078268601253657, 3^9 );
r116444 := PcGroupCode( 26786983954486368319606936568217225296624744899284110052760252910017800918311780121, 3^9 );
U := GU( 3, 8 ); form := InvariantSesquilinearForm( U ).matrix; F2 := GF( 64 );
iso := Filtered( NormedRowVectors( F2^3 ), v -> IsZero( v * form * List( v, x -> x^8 ) ) );
iso := Set( List( iso, Immutable ) ); n := Length( iso );
Out( "isotropic points: ", n, "; form = ", form, "\n" );
permOf := function( fun, shift )
    return PermList( Concatenation( [ 1 .. shift ], List( iso, v -> shift + PositionSorted( iso, NormedRowVector( fun( v ) ) ) ),
                                    [ shift + n + 1 .. 2 * n ] ){[ 1 .. 2 * n ]} );
end;
mat := M -> ( v -> v * M );
frob := v -> List( v, x -> x^4 );
Out( "phi preserves the form: ", List( form, r -> List( r, x -> x^4 ) ) = form, "\n" );
beta := PrimitiveRoot( F2 )^7; dU := DiagonalMat( [ One( F2 ), beta, One( F2 ) ] );
Out( "delta unitary: ", dU * form * TransposedMat( List( dU, r -> List( r, x -> x^8 ) ) ) = form, "\n" );
Out( "delta = ", dU, ", det of order ", Order( DeterminantMat( dU ) ), "\n" );
fdmap := function( a, i ) return function( v ) local w, k; w := v; for k in [ 1 .. a ] do w := frob( w ); od; return w * dU^i; end; end;
L1 := List( GeneratorsOfGroup( SU( 3, 8 ) ), M -> permOf( mat( M ), 0 ) );
L2 := List( GeneratorsOfGroup( SU( 3, 8 ) ), M -> permOf( mat( M ), n ) );
B := Group( Concatenation( L1, L2 ) );
Out( "PSU_3(8)^2: order ", Size( B ), " = |PSU_3(8)|^2: ", Size( B ) = ( 8^3 * ( 8^3 + 1 ) * ( 8^2 - 1 ) / 3 )^2, "\n" );
for a in [ 0 .. 2 ] do for i in [ 0 .. 2 ] do for b in [ 0 .. 2 ] do for j in [ 0 .. 2 ] do
    if [ a, i ] = [ 0, 0 ] and [ b, j ] = [ 0, 0 ] then continue; fi;
    if [ b, j ] < [ a, i ] then continue; fi;
    sigma := permOf( fdmap( a, i ), 0 ) * permOf( fdmap( b, j ), n );
    G := ClosureGroup( B, sigma );
    S := SylowSubgroup( G, 3 );
    if Size( S ) <> 3^9 then Out( [ a, i, b, j ], ": |S| = 3^", LogInt( Size( S ), 3 ), ", |G:B| = ", Size( G ) / Size( B ), "\n" ); continue; fi;
    P := Image( IsomorphismPcGroup( S ) );
    Out( "sigma = (phi^", a, " delta^", i, ", phi^", b, " delta^", j, "): |G:B| = ", Size( G ) / Size( B ),
         ", indecomposable: ", Length( DirectFactorsOfGroup( P ) ) = 1,
         ", ~ r3c4.124374: ", IsIsomorphicPGroup( P, r124374 ), ", ~ r3c4.116444: ", IsIsomorphicPGroup( P, r116444 ), "\n" );
od; od; od; od;
Out( "DONE\n" );
