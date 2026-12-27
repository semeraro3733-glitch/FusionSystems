SetPrintFormattingStatus( "*stdout*", false );
for G in [ AlternatingGroup( 6 ), Image( IsomorphismPermGroup( SL( 2, 9 ) ) ) ] do
    cls := Filtered( ConjugacyClasses( G ), c -> Order( Representative( c ) ) = 3 );
    for m in IrreducibleModules( G, GF( 3 ), 12 )[2] do
        mats := m.generators;
        hom := GroupHomomorphismByImagesNC( G, Group( mats ), GeneratorsOfGroup( G ), mats );
        rk := List( cls, c -> RankMat( ImageElm( hom, Representative( c ) ) - One( mats[1] ) ) );
        Print( "#M |G| = ", Size( G ), ", dim ", m.dimension, ", absolutely irreducible ", MTX.IsAbsolutelyIrreducible( m ), ", ranks of t-1 on the classes of order 3: ", rk, "\n" );
    od;
od;
