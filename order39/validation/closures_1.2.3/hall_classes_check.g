# compare SubgroupsSolvableGroup + ExactSizeConsiderFunction with ConjugacyClassesSubgroups, size by size
ok := true;
tests := [ SmallGroup( 64, 138 ), SmallGroup( 128, 928 ), SmallGroup( 256, 5000 ), DirectProduct( SymmetricGroup( 4 ), SymmetricGroup( 4 ) ),
           SylowSubgroup( SymmetricGroup( 12 ), 2 ), SmallGroup( 216, 87 ), SmallGroup( 192, 1000 ) ];
for G in tests do
    P := Image( IsomorphismPermGroup( G ) );
    ccs := List( ConjugacyClassesSubgroups( P ), Representative );
    for n in DivisorsInt( Size( P ) ) do
        a := Number( ccs, U -> Size( U ) = n );
        iso := IsomorphismPcGroup( P );
        L := Filtered( SubgroupsSolvableGroup( Image( iso ), rec( consider := ExactSizeConsiderFunction( n ) ) ), U -> Size( U ) = n );
        # pairwise non-conjugate in P and the right number
        L := List( L, U -> PreImage( iso, U ) );
        b := Length( L );
        if a <> b then ok := false; Print( "MISMATCH ", IdGroup( G ), " n = ", n, ": ", a, " vs ", b, "\n" ); fi;
        if b < 60 and ForAny( Combinations( [ 1 .. b ], 2 ), c -> IsConjugate( P, L[c[1]], L[c[2]] ) ) then ok := false; Print( "CONJUGATE PAIR ", n, "\n" ); fi;
    od;
od;
Print( "esc_test: ", ok, "\n" );
QUIT;
