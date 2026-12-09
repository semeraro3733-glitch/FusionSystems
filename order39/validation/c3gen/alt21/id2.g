A := SylowSubgroup( AlternatingGroup( 21 ), 3 );
S := Image( IsomorphismPcGroup( A ) );
P2 := PCentralSeries( S, 3 );
Q := Image( NaturalHomomorphismByNormalSubgroup( S, P2[3] ) );
inv := G -> [ RankPGroup( G ), Size( Centre( G ) ), Size( DerivedSubgroup( G ) ), Exponent( G ),
              Collected( List( ConjugacyClasses( G ), Size ) ) ];
iq := inv( Q );
Print( "Q invariants ", iq, "\n" );
for k in Concatenation( [ 9093, 9131 ], [ 9094,9095,9099,9106,9107,9108,9109,9110,9112,9113,9114,9115,9116,9117,9118,9121,9125,9126,9128,9134,9135,9138,9140 ] ) do
  G := SmallGroup( 2187, k );
  if inv( G ) = iq then
    Print( k, ": invariants match; isomorphic: ", IsomorphismGroups( G, Q ) <> fail, "\n" );
  fi;
od;
Print( "end\n" );
QUIT;
