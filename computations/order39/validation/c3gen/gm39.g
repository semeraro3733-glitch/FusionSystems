# The action G_M of Aut(Q) on the multiplicator M of the 3-covering group Qs of a parent Q of order 3^7 and p-class 2
# (the descendants S = Qs/U with |P_2(S)| = 9), 8 December 2026.  Reports |Aut(Q)|, |G_M|, the kernel, the action on
# the nucleus N and the composition factors of M/N as a G_M-module (for the orbit ladder of the generic filter).
#   run: gap scripts/unit1a.g -c 'PORD := 2187; PID := 9131;' validation/c3gen/gm39.g
SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "autpgrp", false );
if not IsBound( OUTDIR ) then OUTDIR := FS39_Path( "validation/c3gen" ); fi;
if not IsBound( TAG ) then TAG := ""; fi;
OUT := Concatenation( OUTDIR, "/gm39", TAG, "_", String( PORD ), "_", String( PID ), ".out" );
PrintTo( OUT, "" );
Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg, [ "\n" ] ) ); end;
t0 := Runtime();
Q := SmallGroup( PORD, PID );
n := Length( Factors( PORD ) ); d := RankPGroup( Q );
Qs := PqPCover( Q ); pc := Pcgs( Qs );
mg := pc{[ n + 1 .. Length( pc ) ]}; m := Length( mg );
Mg := SubgroupNC( Qs, mg );
N0 := PCentralSeries( Qs, 3 )[ PClassPGroup( Q ) + 1 ];
F3 := GF( 3 );
vec := g -> ExponentsOfPcElement( pc, g ){[ n + 1 .. Length( pc ) ]} * One( F3 );
Nb := Filtered( TriangulizedMat( List( GeneratorsOfGroup( N0 ), vec ) ), v -> not IsZero( v ) ); nN := Length( Nb );
natM := NaturalHomomorphismByNormalSubgroupNC( Qs, Mg ); Qb := Image( natM );
gens := pc{[ 1 .. d ]};
if Subgroup( Qs, gens ) <> Qs then Error( "the first d pc generators do not generate Qs" ); fi;
AQ := AutomorphismGroupPGroup( Qb );
gensA := Concatenation( AQ.glAutos, AQ.agAutos );
Say( "# parent ", PORD, "#", PID, ": d = ", d, ", m = ", m, ", n = ", nN, ", |Aut(Q)| = ", AQ.size, " = ", Collected( Factors( AQ.size ) ),
     ", ", Length( gensA ), " generators (", Runtime() - t0, " ms)" );
# the lift of alpha to Qs and its matrix on M (rows = images of the basis mg)
MatOf := function( alpha )
    local imgs, beta;
    imgs := List( gens, g -> PreImagesRepresentative( natM, ImagesRepresentative( alpha, ImagesRepresentative( natM, g ) ) ) );
    beta := GroupHomomorphismByImages( Qs, Qs, gens, imgs );
    if beta = fail then Error( "lift is not a homomorphism" ); fi;
    return ImmutableMatrix( F3, List( mg, x -> vec( ImagesRepresentative( beta, x ) ) ) );
end;
MATS := List( gensA, MatOf );
GM := Group( MATS );
Say( "# |G_M| = ", Size( GM ), " = ", Collected( Factors( Size( GM ) ) ), ", kernel of Aut(Q) -> GL(M) of order ", AQ.size / Size( GM ),
     " (", Runtime() - t0, " ms)" );
# a basis of M through N: N first, then a complement
Bc := BaseSteinitzVectors( IdentityMat( m, F3 ), Nb ).factorspace;
B := ImmutableMatrix( F3, Concatenation( Nb, Bc ) );
MB := List( MATS, A -> B * A * B^-1 );   # matrices in the new basis (row vectors)
if ForAny( MB, A -> not IsZero( A{[ 1 .. nN ]}{[ nN + 1 .. m ]} ) ) then Error( "N not invariant" ); fi;
GN := Group( List( MB, A -> A{[ 1 .. nN ]}{[ 1 .. nN ]} ) );
GMN := Group( List( MB, A -> A{[ nN + 1 .. m ]}{[ nN + 1 .. m ]} ) );
Say( "# action on N: order ", Size( GN ), "; on M/N: order ", Size( GMN ), " (", Runtime() - t0, " ms)" );
# M/N as a module for the action v -> v A on row vectors (the action on the rows of P is by A^-1, the same submodules)
gmod := GModuleByMats( List( MB, A -> A{[ nN + 1 .. m ]}{[ nN + 1 .. m ]} ), F3 );
cs := MTX.BasesCompositionSeries( gmod );
Say( "# composition series of M/N (dims of the submodules): ", List( cs, Length ) );
Say( "# G_M soluble: ", IsSolvableGroup( GM ), ", |O_3(G_M)| = ", Size( PCore( GM, 3 ) ), ", KER3: ",
     Size( GM ) / 3^Number( Factors( Size( GM ) ), x -> x = 3 ) = AQ.size / 3^Number( Factors( AQ.size ), x -> x = 3 ) );
# level 0 of the orbit ladder: G_M on the subspaces of codimension 2 of N (U cap N), with the stabiliser orders
if nN = 2 then lev0 := [ [ 1, Size( GM ) ] ];
elif ( 3^nN - 1 ) * ( 3^( nN - 1 ) - 1 ) / 16 > 20000 then lev0 := [ "skipped: ", ( 3^nN - 1 ) * ( 3^( nN - 1 ) - 1 ) / 16, " points" ];
else
    GNt := List( MB, A -> A{[ 1 .. nN ]}{[ 1 .. nN ]} );
    o0 := OrbitsDomain( GM, List( Subspaces( F3^nN, nN - 2 ), V -> ImmutableMatrix( F3, TriangulizedMat( List( Basis( V ), List ) ) ) ), MATS,
          GNt, function( V, A ) return ImmutableMatrix( F3, TriangulizedMat( V * A ) ); end );
    lev0 := List( o0, o -> [ Length( o ), Size( GM ) / Length( o ) ] );
fi;
Say( "# level 0 (codim-2 subspaces of N): ", Length( lev0 ), " orbits, [length, stabiliser order]: ", lev0 );
modN := GModuleByMats( List( MB, A -> TransposedMat( A{[ 1 .. nN ]}{[ 1 .. nN ]} ) ), F3 );
Say( "# composition factors of N (dims): ", SortedList( List( MTX.CompositionFactors( modN ), x -> x.dimension ) ) );
# the 2-part: Sylow 2-subgroup of G_M and its fixed points on M/N
P2 := SylowSubgroup( GM, 2 );
Say( "# |Sylow 2 of G_M| = ", Size( P2 ), " (", Runtime() - t0, " ms)" );
# the kernel of G_M on M/N and on N (unipotent part acting by translations on the fibre)
Kt := Filtered( MB, A -> A{[ nN + 1 .. m ]}{[ nN + 1 .. m ]} = IdentityMat( m - nN, F3 ) );
Say( "# generators acting trivially on M/N: ", Length( Kt ), "; with trivial action on N too: ",
     Number( Kt, A -> A{[ 1 .. nN ]}{[ 1 .. nN ]} = IdentityMat( nN, F3 ) ) );
Say( "# done (", Runtime() - t0, " ms)" );
QUIT;
