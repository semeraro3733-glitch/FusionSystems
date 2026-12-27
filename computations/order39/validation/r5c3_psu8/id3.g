# Parent of S = Syl_3((PSU_3(8) x PSU_3(8))<sigma, t>) (13 December 2026), second try: id2.g spends a long time in
# IsIsomorphicPGroup.  Here finer invariants of Q = S/P_2(S) and of the 25 parents of r5c3 with |P_2(S)| = 9
# (2187#9093, #9131 and validation/c3gen/alt21/ids.txt); a unique match among the 25 identifies the parent, since Q is
# a parent of order 3^7 of an immediate descendant S of order 3^9, rank 5 and 3-class 3 with |P_2(S)| = 9.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SetPrintFormattingStatus( "*stdout*", false );
Read( FS_Repo( "order39/validation/r5c3_psu8/psu8_S.g" ) );
S := PcGroupCode( PSU8_CODE, 3^9 );
P2 := PCentralSeries( S, 3 );
Q := Image( NaturalHomomorphismByNormalSubgroup( S, P2[3] ) );
inv := function( G )
    local Z, D, cl, M;
    Z := Centre( G ); D := DerivedSubgroup( G );
    cl := ConjugacyClasses( G );
    M := MaximalSubgroups( G );
    return [ RankPGroup( G ), Size( Z ), Size( D ), Exponent( G ), Collected( List( cl, Size ) ),
             Size( Intersection( Z, D ) ),
             Collected( List( M, m -> [ Size( Centre( m ) ), Size( DerivedSubgroup( m ) ), IsAbelian( m ) ] ) ),
             Collected( List( Filtered( cl, c -> Representative( c ) in D ), Size ) ),
             Collected( List( cl, c -> [ Size( c ), Representative( c ) in Z, Representative( c ) in D ] ) ) ];
end;
iq := inv( Q );
Print( "Q: ", iq, "\n" );
match := [];
for k in Concatenation( [ 9093, 9131 ], [ 9094,9095,9099,9106,9107,9108,9109,9110,9112,9113,9114,9115,9116,9117,9118,9121,9125,9126,9128,9134,9135,9138,9140 ] ) do
  G := SmallGroup( 2187, k );
  ig := inv( G );
  if ig{[1..5]} = iq{[1..5]} then Print( k, ": coarse invariants match; all: ", ig = iq, "\n" ); fi;
  if ig = iq then Add( match, k ); fi;
od;
Print( "all invariants match for: ", match, "\n" );
Print( "end\n" );
QUIT;
