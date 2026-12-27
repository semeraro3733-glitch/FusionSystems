#############################################################################
##
##  pattern32_check.g   The facts used by pattern32.g.
##
##  1. For every group X between a simple group L in { A6, L3(4), M11 } and
##     Aut(L) with |X|_3 = 9: the lengths of the orbits of N_X(T), T a Sylow
##     3-subgroup, on the four subgroups of order 3 of T.
##  2. The classes of T = 3^2 in the look-up tables of ../order38/data for
##     GL_4(3), GL_5(3), GL_6(3): the Jordan types of the four subgroups of
##     order 3, the number of candidates, and whether pattern32.g admits T.
##
##  usage: gap -q -b -l ";<repo>/gap" scripts/pattern32_check.g > validation/pattern32_check.txt
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/common.g" ) );
Read( FS39_Path( "scripts/pattern32.g" ) );
SizeScreen( [ 4096, 100 ] );

Print( "# 1. orbits of N_X(T) on the subgroups of order 3 of T, socle(X) in { A6, L3(4), M11 }, |X|_3 = 9\n" );
for name in [ "A6", "L3(4)", "M11" ] do
    A := AutomorphismGroup( SimpleGroup( name ) );
    Ap := Image( IsomorphismPermGroup( A ) );
    soc := Socle( Ap );
    q := NaturalHomomorphismByNormalSubgroup( Ap, soc );
    for U in List( ConjugacyClassesSubgroups( Image( q ) ), Representative ) do
        XX := PreImage( q, U );
        if Size( XX ) mod 27 = 0 then continue; fi;
        T := SylowSubgroup( XX, 3 );
        subs := Filtered( AllSubgroups( T ), V -> Size( V ) = 3 );
        orbs := OrbitsDomain( Normalizer( XX, T ), subs, OnPoints );
        Print( name, ".", StructureDescription( U ), " (", StructureDescription( XX ), ", order ", Size( XX ), "): orbits ",
               SortedList( List( orbs, Length ) ), "\n" );
    od;
od;

Print( "# 2. the classes of T = 3^2 in the look-up tables of ../order38/data\n" );
for f in [ "gl4_table.g", "gl5_3x3_table.g", "gl6_3x3_table.g" ] do
    Read( Concatenation( FS39_REPO, "/order38/data/", f ) );
od;
bad := 0;
for pair in [ [ 4, GLTABLE_4 ], [ 5, GLTABLE_5 ], [ 6, GLTABLE_6 ] ] do
    for r in pair[2] do
        if r.Ttype <> "3^2" then continue; fi;
        T := Group( List( r.Tmats, m -> ImmutableMatrix( GF( 3 ), m * One( GF( 3 ) ) ) ) );
        ok := FS39_Pattern32Allowed( T );
        if Length( r.cands ) > 0 and not ok then bad := bad + 1; fi;
        Print( "GL_", pair[1], "(3): ", Length( r.cands ), " candidates, Jordan types (blocks of size 1, 2, 3) ",
               SortedList( FS39_Pattern32Types( T ) ), ", admitted: ", ok, "\n" );
    od;
od;
Print( "# classes with candidates which pattern32.g would exclude: ", bad, "\n" );
QUIT;
