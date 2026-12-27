#############################################################################
##
##  quadratic_check3.g   Index-3 essential subgroups (notes.md, plan step 1):
##  the quasisimple and almost simple groups K/O_{3'}(K) with a Sylow
##  3-subgroup of order 3 which have a faithful GF(3)-module of dimension at
##  most 8 (Landazuri-Seitz: L_2(q) needs dimension >= (q-1)/2 in cross
##  characteristic, so q <= 17; A5 = L_2(4) = L_2(5), L_2(7), L_2(11),
##  L_2(13), L_2(16) (Sylow 3 of order 3; L_2(17) has Sylow 9) and their
##  covers by 2-groups): all irreducible GF(3)-modules, with the dimension and
##  whether an element of order 3 acts quadratically ((t-1)^2 = 0).
##
SizeScreen( [ 4096, 100 ] );
Check := function( name, G )
    local irr, gens, mods, M, ts, quad, hom;
    ts := List( Filtered( ConjugacyClasses( G ), c -> Order( Representative( c ) ) = 3 ), Representative );
    irr := IrreducibleModules( G, GF( 3 ), 0 );
    gens := irr[1]; mods := irr[2];
    for M in mods do
        if M.dimension = 1 then continue; fi;
        hom := GroupHomomorphismByImagesNC( G, Group( M.generators ), gens, M.generators );
        quad := List( ts, t -> IsZero( ( ImagesRepresentative( hom, t ) - One( M.generators[1] ) )^2 ) );
        Print( name, ": module of dimension ", M.dimension, ", faithful ", Size( Kernel( hom ) ) = 1,
               ", quadratic for the classes of elements of order 3: ", quad, "\n" );
    od;
end;
P := G -> Image( IsomorphismPermGroup( G ) );
for q in [ 4, 5, 7, 11, 13, 16 ] do
    Check( Concatenation( "PSL(2,", String( q ), ")" ), P( PSL( 2, q ) ) );
    if q mod 2 = 1 then Check( Concatenation( "SL(2,", String( q ), ")" ), P( SL( 2, q ) ) ); fi;
od;
Print( "# done\n" );
QUIT;
