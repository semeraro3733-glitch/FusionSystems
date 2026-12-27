# Parent of S = Syl_3((PSU_3(8) x PSU_3(8))<sigma, t>): |P_2(S)| = 9 (id.out), so Q = S/P_2(S) has order 3^7, rank 5,
# 3-class 2.  IdGroup is not available for 3^7: compare invariants with the rank-5 groups of order 3^7 and 3-class 2
# listed in validation/c3gen/alt21/ids.txt (and 9093, 9131), then an isomorphism test.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "anupq", false );
Read( FS_Repo( "order39/validation/r5c3_psu8/psu8_S.g" ) );
S := PcGroupCode( PSU8_CODE, 3^9 );
P2 := PCentralSeries( S, 3 );
Q := Image( NaturalHomomorphismByNormalSubgroup( S, P2[3] ) );
inv := G -> [ RankPGroup( G ), Size( Centre( G ) ), Size( DerivedSubgroup( G ) ), Exponent( G ),
              Collected( List( ConjugacyClasses( G ), Size ) ) ];
iq := inv( Q );
Print( "Q invariants ", iq, "\n" );
for k in Concatenation( [ 9093, 9131 ], [ 9094,9095,9099,9106,9107,9108,9109,9110,9112,9113,9114,9115,9116,9117,9118,9121,9125,9126,9128,9134,9135,9138,9140 ] ) do
  G := SmallGroup( 2187, k );
  if inv( G ) = iq then
    Print( k, ": invariants match; isomorphic: ", IsIsomorphicPGroup( G, Q ), "\n" );
  fi;
od;
Print( "end\n" );
QUIT;
