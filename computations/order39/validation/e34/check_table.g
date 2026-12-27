#############################################################################
##
##  check_table.g   Checks of the facts used by scripts/e34.g:
##   1. the ten rows of type 3^2 of ../order38/data/gl4_table.g are pairwise
##      not conjugate (by FS39_E34Conjugate, the test used in Stage 2), and
##      the sizes |GL_4(3)|/|N(T)| add up to the number of elementary abelian
##      subgroups of order 9 of GL_4(3), counted from the classes of elements
##      of order 3 and their centralisers (so the rows are all the classes);
##      the same for the row of type C9 and the elements of order 9;
##   2. the candidates of every row of order 9 by a second method, the
##      perfect subgroup method of the package (FS_PerfectCandidates;
##      complete for T = 3^2, as no p-soluble group has a strongly
##      3-embedded subgroup with a non-cyclic Sylow 3-subgroup of order 9),
##      for C9 together with FS_PSolubleCyclicCandidates;
##   3. FS39_E34Conjugate on random conjugates of the rows (each found in
##      its own row only).
##
##  usage (from order39): gap -q -b -o 4g -l ";<repo>/gap" validation/e34/check_table.g > validation/e34/check_table.txt
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/common.g" ) );
Read( FS39_Path( "scripts/e34.g" ) );
SizeScreen( [ 4096, 100 ] );
G := GL( 4, 3 ); F3 := GF( 3 );
Print( "# 1. classes\n" );
for i in [ 1 .. Length( FS39_E34Rows ) ] do
    Print( "row ", i, " (|N(T)| = ", FS39_E34Rows[i].NT, ", ", FS39_E34Rows[i].ncands, " candidates in the table): conjugate to rows ",
           FS39_E34RowsOf( Group( FS39_E34Rows[i].basis ) ), "\n" );
od;
total := Sum( FS39_E34Rows, r -> Size( G ) / r.NT );
# ordered pairs (x, y) of commuting elements of order 3 with y not in <x>, divided by |GL_2(3)| = 48
pairs := 0;
for c in ConjugacyClasses( G ) do
    x := Representative( c );
    if Order( x ) <> 3 then continue; fi;
    C := Centralizer( G, x );
    n3 := Sum( Filtered( ConjugacyClasses( C ), d -> Order( Representative( d ) ) = 3 ), Size );
    pairs := pairs + Size( c ) * ( n3 - 2 );
od;
Print( "subgroups 3^2: ", total, " in the ten rows, ", pairs / 48, " counted from the elements of order 3\n" );
n9 := Sum( Filtered( ConjugacyClasses( G ), c -> Order( Representative( c ) ) = 9 ), Size );
r9 := First( GLTABLE_4, r -> r.Ttype = "C9" );
Print( "subgroups C9: ", Size( G ) / r9.NT, " in the row of type C9, ", n9 / 6, " counted from the elements of order 9\n" );
Print( "# 2. candidates by the perfect subgroup method\n" );
iso := IsomorphismPermGroup( G ); Gp := Image( iso );
for i in [ 1 .. Length( FS39_E34Rows ) ] do
    T := Image( iso, Group( FS39_E34Rows[i].basis ) );
    t := Runtime();
    res := FS_PerfectCandidates( Gp, 3, T );
    Print( "row ", i, ": table ", FS39_E34Rows[i].ncands, ", perfect subgroup method ", Length( res ), " ", List( res, Size ), " (", Runtime() - t, " ms)\n" );
od;
T := Image( iso, Group( List( r9.Tmats, m -> ImmutableMatrix( F3, m * One( F3 ) ) ) ) );
res := FS_PerfectCandidates( Gp, 3, T );
psol := FS_PSolubleCyclicCandidates( Gp, 3, T );
Print( "C9: table ", Length( r9.cands ), ", perfect subgroup method ", Length( res ), ", p-soluble ", psol, "\n" );
Print( "# 3. random conjugates\n" );
Reset( GlobalMersenneTwister, 1 ); Reset( GlobalRandomSource, 1 );
bad := 0;
for i in [ 1 .. Length( FS39_E34Rows ) ] do
    for k in [ 1 .. 5 ] do
        g := PseudoRandom( G );
        Tm := Group( List( FS39_E34Rows[i].basis, m -> g^-1 * m * g ) );
        if FS39_E34RowsOf( Tm ) <> [ i ] then bad := bad + 1; Print( "row ", i, ": conjugate found in rows ", FS39_E34RowsOf( Tm ), "\n" ); fi;
    od;
od;
Print( "random conjugates not found in their own row only: ", bad, " of ", 5 * Length( FS39_E34Rows ), "\n" );
QUIT;
