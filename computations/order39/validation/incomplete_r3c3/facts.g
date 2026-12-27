# Module facts for the lemma on P = C_9 x 3^r (r = 4, 5) with T = 3^2 (validation/incomplete_r3c3/README.md),
# 9 December 2026.  For each group G: the irreducible GF(3)-modules (composition factors of the regular module),
# and for those of dimension <= 6 whether the elements of order 3 act quadratically ((g - 1)^2 = 0).
quad := function( mats, d )
    local one;
    one := IdentityMat( d, GF(3) );
    return ForAll( mats, g -> IsZero( ( g - one )^2 ) );
end;
# reg: a module whose composition factors are wanted (default: the regular module, too slow for M11)
report := function( name, G, arg... )
    local reg, facs, f, d, gens, hom, img, el3, ok, rk;
    if Length( arg ) > 0 then reg := arg[1]; else reg := RegularModule( G, GF(3) )[2]; fi;
    facs := MTX.CollectedFactors( reg );
    Print( name, " (order ", Size( G ), "): composition factors of dimensions ",
           List( facs, f -> MTX.Dimension( f[1] ) ), "\n" );
    for f in facs do
        d := MTX.Dimension( f[1] );
        if d = 1 or d > 6 then continue; fi;
        gens := MTX.Generators( f[1] );
        hom := GroupHomomorphismByImagesNC( G, Group( gens ), GeneratorsOfGroup( G ), gens );
        el3 := List( Filtered( ConjugacyClasses( G ), c -> Order( Representative( c ) ) = 3 ), Representative );
        img := List( el3, g -> Image( hom, g ) );
        rk := List( img, g -> [ RankMat( g - g^0 ), RankMat( ( g - g^0 )^2 ) ] );
        Print( "  dim ", d, ": faithful ", Size( Kernel( hom ) ) = 1, ", classes of elements of order 3: ranks of (g-1), (g-1)^2 = ",
               rk, ", quadratic: ", quad( img, d ), "\n" );
    od;
end;
report( "A6 (regular module)", AlternatingGroup( 6 ) );
report( "SL(2,9) (regular module)", SL( 2, 9 ) );
# M11: the irreducible GF(3)-modules of dimension <= 6 are 1, 5, 5* (3-modular Brauer character degrees 1, 5, 5,
# 10, 10, 10, 24, 45); 5 and 5* are the composition factors of the permutation module on 11 points and its dual
M11 := MathieuGroup( 11 );
pm := PermutationGModule( M11, GF(3) );
report( "M11 (permutation module on 11 points)", M11, pm );
report( "M11 (dual of the permutation module)", M11, MTX.DualModule( pm ) );
# the group orders used in the lemma
Print( "|GL(5,3)| = ", Collected( Factors( Size( GL( 5, 3 ) ) ) ), "; |GL(4,3)| = ", Collected( Factors( Size( GL( 4, 3 ) ) ) ),
       "; |GL(3,3)| = ", Collected( Factors( Size( GL( 3, 3 ) ) ) ), "; |L3(4)| = ", Collected( Factors( Size( PSL( 3, 4 ) ) ) ), "\n" );
# Omega^-(4,3) is isomorphic to A6, natural module
O := Omega( -1, 4, 3 );
Print( "Omega-(4,3): order ", Size( O ), ", isomorphic to A6: ", IdGroup( O ) = IdGroup( AlternatingGroup( 6 ) ) or Size( O ) = 360 and IsSimple( O ),
       ", elements of order 3 quadratic on the natural module: ",
       quad( List( Filtered( ConjugacyClasses( O ), c -> Order( Representative( c ) ) = 3 ), Representative ), 4 ), "\n" );
QUIT;
