#############################################################################
##
##  check_c9.g   No subgroup Y of GL_4(3) has a cyclic Sylow 3-subgroup T of
##               order 9 and O_3(Y) = 1 (the row of type C9 of
##               ../order38/data/gl4_table.g has no candidates; the
##               p-soluble search of the package gives up here).
##
##  If Y existed, T would not be normal in Y, and for y in Y outside N_Y(T)
##  the group <T, T^y> <= Y would have the Sylow 3-subgroup T, of order 9.
##  So it suffices that |<T, T^g>|_3 > 9 for every g in GL_4(3) outside
##  N(T); <T, T^g> depends only on the double coset N(T) g N(T) up to
##  conjugacy by N(T).  (All subgroups C9 of GL_4(3) are conjugate:
##  check_table.txt, section 1.)
##
##  usage (from order39): gap -q -b -o 2g validation/e34/check_c9.g > validation/e34/check_c9.txt
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/data/gl4_table.g" ) );
SizeScreen( [ 4096, 100 ] );
G := GL( 4, 3 ); F3 := GF( 3 );
iso := IsomorphismPermGroup( G ); Gp := Image( iso );
r9 := First( GLTABLE_4, r -> r.Ttype = "C9" );
T := Image( iso, Group( List( r9.Tmats, m -> ImmutableMatrix( F3, m * One( F3 ) ) ) ) );
Print( "T: order ", Size( T ), ", cyclic ", IsCyclic( T ), "\n" );
NT := Normalizer( Gp, T );
Print( "|N(T)| = ", Size( NT ), " (table ", r9.NT, ")\n" );
dc := DoubleCosetRepsAndSizes( Gp, NT, NT );
Print( Length( dc ), " double cosets, sizes add up to |GL_4(3)|: ", Sum( dc, x -> x[2] ) = Size( Gp ), "\n" );
pp := [];
for x in dc do
    g := x[1];
    if g in NT then continue; fi;
    s := Size( Group( Concatenation( GeneratorsOfGroup( T ), GeneratorsOfGroup( T^g ) ) ) );
    Add( pp, 3^Number( Factors( s ), q -> q = 3 ) );
od;
Print( "3-parts of <T, T^g> for the ", Length( pp ), " double cosets outside N(T): ", Collected( pp ), "\n" );
Print( "a double coset with 3-part 9: ", 9 in pp, "\n" );
QUIT;
