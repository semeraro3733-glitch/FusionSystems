# The closures of the tables CC_ClosuresGL (d = 2..5, every Jordan type of order 3), used by the table route of
# FS39_FlagClosures: each is a t-closure (t in K = <t^K>, |K|_3 = 3), and no two are conjugate under C_GL(d,3)(t),
# the assumption of FS39_FLAG_DEDUP_ORIGIN for the table route (30 November 2026).
#   gap -q -b -o 6g order39/validation/flag_closures/product_fix/tables_distinct.g 2>&1 | grep "^OUT "
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
F := GF( 3 );
jordan := function( parts )
    local d, m, s, p, i;
    d := Sum( parts ); m := MutableCopyMat( IdentityMat( d, F ) ); s := 0;
    for p in parts do for i in [ 1 .. p - 1 ] do m[ s + i ][ s + i + 1 ] := One( F ); od; s := s + p; od;
    return ImmutableMatrix( F, m );
end;
types := [ [ 2 ], [ 2, 1 ], [ 3 ], [ 2, 1, 1 ], [ 2, 2 ], [ 3, 1 ], [ 2, 1, 1, 1 ], [ 2, 2, 1 ], [ 3, 1, 1 ], [ 3, 2 ] ];
allok := true;
for parts in types do
    d := Sum( parts ); t := jordan( parts );
    Ks := List( CC_ClosuresGL( d, 3, t ), gs -> Group( Concatenation( [ t ], gs ), IdentityMat( d, F ) ) );
    C := Centralizer( GL( d, 3 ), t );
    cl := ForAll( Ks, K -> t in K and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) and FS_PPart( Size( K ), 3 ) = 3 );
    conj := Filtered( Combinations( [ 1 .. Length( Ks ) ], 2 ), p -> Size( Ks[ p[1] ] ) = Size( Ks[ p[2] ] ) and IsConjugate( C, Ks[ p[1] ], Ks[ p[2] ] ) );
    Print( "OUT d = ", d, ", Jordan type ", parts, ": ", Length( Ks ), " closures of orders ", List( Ks, Size ), "; all closures: ", cl, "; conjugate pairs under C_GL(d,3)(t): ", conj, "\n" );
    if not cl or Length( conj ) > 0 then allok := false; fi;
od;
Print( "OUT all closures, pairwise non-conjugate: ", allok, "\n" );
QUIT;
