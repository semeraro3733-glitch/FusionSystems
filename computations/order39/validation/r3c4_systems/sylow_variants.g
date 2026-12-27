# Which extension (Y x Y).3 is r3c4.124374?  (1 December 2026)  Sylow 3-subgroups of
#   (a) <PSL_3(19)^2, (d,d)>,   (b) <PSL_3(19)^2, (d,d^-1)>,   (c) <PSL_3(19) x PSU_3(17), (d,d')>
# (d, d' diagonal automorphisms of order 3 modulo inner ones), compared with r3c4.116444 and r3c4.124374.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
LoadPackage( "anupq", false );
OUT := FS_Repo( "order39/validation/r3c4_systems/sylow_variants.out" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
PrintTo( OUT, "" );
code := function( label )
    return Int( SplitString( SplitString( StringFile( Concatenation( FS_Repo( "order39/work/recompute/" ), label, "_codes.txt" ) ), "\n" )[1], ";" )[5] );
end;
targets := List( [ "r3c4.116444", "r3c4.124374" ], l -> [ l, PcGroupCode( code( l ), 3^9 ) ] );
# PGL_3(19) on the points of PG(2,19)
q := 19; Fq := GF( q ); els := AsList( Fq );
pts := Concatenation( Concatenation( List( els, a -> List( els, b -> [ One( Fq ), a, b ] ) ) ), List( els, a -> [ Zero( Fq ), One( Fq ), a ] ), [ [ Zero( Fq ), Zero( Fq ), One( Fq ) ] ] );
pts := Set( List( pts, Immutable ) ); n := Length( pts );
act := function( g, shift ) return PermList( Concatenation( [ 1 .. shift ], List( pts, v -> shift + PositionSorted( pts, NormedRowVector( v * g ) ) ) ) ); end;
z := PrimitiveRoot( Fq ); dm := DiagonalMat( [ z, One( Fq ), One( Fq ) ] );
L1 := List( GeneratorsOfGroup( SL( 3, q ) ), g -> act( g, 0 ) );
L2 := List( GeneratorsOfGroup( SL( 3, q ) ), g -> act( g, n ) );
# PGU_3(17) on its isotropic points
U := GU( 3, 17 );
form := InvariantSesquilinearForm( U ).matrix;
F2 := GF( 17^2 );
iso := Filtered( NormedRowVectors( F2^3 ), v -> IsZero( v * form * List( v, x -> x^17 ) ) );
iso := Set( List( iso, Immutable ) );
Out( "isotropic points of PG(2,17^2): ", Length( iso ), "\n" );
actU := function( g, shift ) return PermList( Concatenation( [ 1 .. shift ], List( iso, v -> shift + PositionSorted( iso, NormedRowVector( v * g ) ) ) ) ); end;
dU := First( GeneratorsOfGroup( U ), g -> Order( DeterminantMat( g ) ) mod 9 = 0 or Order( DeterminantMat( g ) ) mod 3 = 0 );
Out( "a generator of GU(3,17) with det of order ", Order( DeterminantMat( dU ) ), "\n" );
LU := List( GeneratorsOfGroup( SU( 3, 17 ) ), g -> actU( g, n ) );
cases := [
  [ "(a) <PSL_3(19)^2, (d,d)>", Concatenation( L1, L2, [ act( dm, 0 ) * act( dm, n ) ] ) ],
  [ "(b) <PSL_3(19)^2, (d,d^-1)>", Concatenation( L1, L2, [ act( dm, 0 ) * act( dm^-1, n ) ] ) ],
  [ "(c) <PSL_3(19) x PSU_3(17), (d,d')>", Concatenation( L1, LU, [ act( dm, 0 ) * actU( dU, n ) ] ) ],
  [ "(c') <PSL_3(19) x PSU_3(17), (d,d'^-1)>", Concatenation( L1, LU, [ act( dm, 0 ) * actU( dU^-1, n ) ] ) ] ];
for c in cases do
    G := Group( c[2] );
    S := SylowSubgroup( G, 3 );
    Out( c[1], ": |G| = ", Size( G ), ", |S| = ", Size( S ), "\n" );
    if Size( S ) <> 3^9 then continue; fi;
    P := Image( IsomorphismPcGroup( S ) );
    for t in targets do Out( "   isomorphic to ", t[1], ": ", IsIsomorphicPGroup( P, t[2] ), "\n" ); od;
od;
Out( "DONE\n" );
QUIT;
