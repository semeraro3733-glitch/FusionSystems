#############################################################################
##
##  quadratic_check.g   For the groups X with a strongly 3-embedded subgroup
##  and Sylow 3-subgroup 3^2 (socle A6, L3(4), M11) and their covers by
##  3'-groups (SL2(9) = 2.A6, the covers of L3(4) by 2-groups, M11 has trivial
##  multiplier): every irreducible GF(3)-module, and whether an element of
##  order 3 acts quadratically on it ((t-1)^2 = 0).  Used in Lemma 4 of
##  notes.md: only the natural module of SL2(9) is quadratic.
##
SizeScreen( [ 4096, 100 ] );
Check := function( name, G )
    local irr, gens, mods, M, t, ts, quad, cls, hom;
    cls := Filtered( ConjugacyClasses( G ), c -> Order( Representative( c ) ) = 3 );
    ts := List( cls, Representative );
    irr := IrreducibleModules( G, GF( 3 ), 0 );
    gens := irr[1]; mods := irr[2];
    for M in mods do
        if M.dimension = 1 then continue; fi;
        hom := GroupHomomorphismByImagesNC( G, Group( M.generators ), gens, M.generators );
        quad := List( ts, t -> IsZero( ( ImagesRepresentative( hom, t ) - One( M.generators[1] ) )^2 ) );
        Print( name, ": module of dimension ", M.dimension, ", quadratic for the classes of elements of order 3: ", quad, "\n" );
    od;
end;
Read2 := function( G ) return Image( IsomorphismPermGroup( G ) ); end;
Check( "A6", AlternatingGroup( 6 ) );
Check( "SL(2,9)", Read2( SL( 2, 9 ) ) );
Check( "M11", MathieuGroup( 11 ) );
Check( "L3(4)", Read2( PSL( 3, 4 ) ) );
# the covers of L3(4) by 2-groups from the library of perfect groups
for n in [ 40320, 80640, 161280, 322560 ] do
    for k in [ 1 .. NumberPerfectGroups( n ) ] do
        G := PerfectGroup( IsPermGroup, n, k );
        # (A8 has the same order as L3(4): the simple quotient is identified)
        Q := G / RadicalGroup( G );
        if Size( Q ) = 20160 and IsSimpleGroup( Q ) and IsomorphismTypeInfoFiniteSimpleGroup( Q ).shortname = "L3(4)" then
            Check( Concatenation( "PerfectGroup(", String( n ), ",", String( k ), ")" ), G );
        fi;
    od;
od;
Print( "# done\n" );
QUIT;
