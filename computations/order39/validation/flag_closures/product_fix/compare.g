# The product closures of r3c4.1611815 (case_1611815.g) before and after the correction of 30 November 2026 against
# the descent: pairwise C_Gm(x)-conjugacy, the match with the descent closures, the structure of the image.
#   gap -q -b -o 4g order39/validation/flag_closures/product_fix/compare.g 2>&1 | grep "^OUT " (the warnings of the
#   scripts read first are left out)
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
Read( FS_Repo( "order39/validation/flag_closures/product_fix/product_old.g" ) );
FS39_DBGS := [];
Read( FS_Repo( "order39/validation/flag_closures/product_fix/case_1611815.g" ) );
F := GF( 3 );
toM := l -> ImmutableMatrix( F, List( l, r -> List( r, i -> i * One( F ) ) ) );
classes := function( C, L, M )
    # for each group of L the positions of the C-conjugates in M
    return List( L, K -> Filtered( [ 1 .. Length( M ) ], j -> Size( M[j] ) = Size( K ) and IsConjugate( C, M[j], K ) ) );
end;
r := FS39_DBGS[1];
Gm := Group( List( r.gens, toM ) ); x := toM( r.x );
idx := k -> [ r.starts[k] .. r.starts[k] + r.dims[k] - 1 ];
G1 := Group( List( GeneratorsOfGroup( Gm ), m -> m{ idx( 1 ) }{ idx( 1 ) } ) );
G2 := Group( List( GeneratorsOfGroup( Gm ), m -> m{ idx( 2 ) }{ idx( 2 ) } ) );
Print( "OUT layers ", r.dims, ", |Gm| = ", Size( Gm ), " = |G1| |G2| = ", Size( G1 ), " * ", Size( G2 ), " (G1 = ", StructureDescription( G1 ), ", G2 = ", StructureDescription( G2 ), ")\n" );
Print( "OUT Jordan types of x on the layers: ", List( [ 1, 2 ], k -> CC_JordanType( x{ idx( k ) }{ idx( k ) } ) ), "\n" );
C := Centralizer( Gm, x );
Print( "OUT |C_Gm(x)| = ", Size( C ), "\n" );
desc := List( r.desc, gs -> Group( List( gs, toM ) ) );
Print( "OUT descent (stored): ", Length( desc ), " closures of orders ", List( desc, Size ), "\n" );
status := rec( ok := true );
d2 := FS_DedupConjugates( FS_ClosuresDescent( FS_SubnormalClosure( Gm, Group( x ) ), x, Gm, status ), C );
Print( "OUT descent (recomputed): ", Length( d2 ), " closures, status ", status.ok, ", the same classes as stored: ",
       ForAll( classes( C, d2, desc ), l -> Length( l ) = 1 ) and Length( d2 ) = Length( desc ), "\n" );
for pr in [ [ "old", FS39_FlagProductClosuresOld ], [ "corrected", FS39_FlagProductClosures ] ] do
    t0 := Runtime();
    L := pr[2]( Gm, x, r.dims, r.starts, r.n );
    Print( "OUT ", pr[1], " product route: ", Length( L ), " closures of orders ", List( L, Size ), " (", Runtime() - t0, " ms)\n" );
    Print( "OUT   all closures (x in K = <x^K>, |K|_3 = 3): ", ForAll( L, K -> x in K and Size( NormalClosure( K, Group( x ) ) ) = Size( K ) and FS_PPart( Size( K ), 3 ) = 3 ), "\n" );
    Print( "OUT   C_Gm(x)-conjugates within the list: ", Filtered( List( classes( C, L, L ), l -> l ), l -> Length( l ) > 1 ), "\n" );
    Print( "OUT   descent closure i is conjugate to the entries: ", classes( C, desc, L ), "\n" );
    Print( "OUT   every descent closure found: ", ForAll( classes( C, desc, L ), l -> Length( l ) >= 1 ), "; the same list up to conjugation: ",
           Length( L ) = Length( desc ) and ForAll( classes( C, desc, L ), l -> Length( l ) = 1 ), "\n" );
od;
QUIT;
