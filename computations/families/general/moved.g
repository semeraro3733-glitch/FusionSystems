#############################################################################
##
##  moved.g   Which of the groups S of the two families have automorphisms which move the essential subgroups?  (the remark after the lemma on
##            automorphisms in the section on the completeness of the two families, ../../../writing/addendum)
##
##  usage:  gap -q -b -o 3g -l ";../../../gap" moved.g < /dev/null > moved.out          (about ten seconds)
##
##  For the groups S_b(25) of order 5^8 and the groups S(a,b,c) of order 3^9 in the directory results: the group which Aut(S) induces on S/Phi(S)
##  (AutPGrp), and the lengths of its orbits on the images E Phi(S)/Phi(S) of the essential subgroups E of all fusion systems on S.
##  An orbit of length 1 means that E Phi(S) is characteristic in S.
##  S_1(25), S_w(25): the subgroup Q = V* Phi(S) is moved.  S(a,b,c) with b <> 0: E Phi(S) = V_0 Q_0, and it is moved only for S(w^2,1,-1).
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" ), "../../../results/load.g" ) );;
LoadPackage( "autpgrp", false );; SetPrintFormattingStatus( "*stdout*", false );;
# a modulo pcgs of S/Phi(S), and the group of matrices which Aut(S) induces on S/Phi(S)
MovedInduced := function( S )
  local a, mp, o;
  a := AutomorphismGroupPGroup( S ); mp := ModuloPcgs( S, FrattiniSubgroup( S ) ); o := One( GF( PrimePGroup( S ) ) );
  return [ mp, Group( List( Concatenation( a.glAutos, a.agAutos ), f -> List( mp, x -> ExponentsOfPcElement( mp, ImagesRepresentative( f, x ) )*o ) ) ) ]; end;;
# the image of U in S/Phi(S), as a matrix in echelon form
MovedImage := function( mp, U )
  local o, m;
  o := One( GF( RelativeOrders( mp )[1] ) ); m := TriangulizedMat( List( GeneratorsOfGroup( U ), x -> ExponentsOfPcElement( mp, x )*o ) );
  return Immutable( Filtered( m, v -> not IsZero( v ) ) ); end;;
MovedLength := function( G, V ) return Length( Orbit( G, V, function( W, g ) return Immutable( TriangulizedMat( W*g ) ); end ) ); end;;
for dir in [ "5_8", "3_9" ] do
  for g in Filtered( FusionResultsGroups( dir ), y -> StartsWith( y[1], "S_" ) ) do
    S := FusionResult( dir, g[1], 1 )!.S;; x := MovedInduced( S );;
    im := Set( Concatenation( List( [ 1 .. g[2] ], j -> List( FusionResult( dir, g[1], j )!.ess, eS -> MovedImage( x[1], eS ) ) ) ) );;
    Print( dir, "/", g[1], ": Aut(S) induces a group of order ", Size( x[2] ), " on S/Phi(S); images of the essential subgroups: ", Length( im ), ", their orbits have length ", List( im, V -> MovedLength( x[2], V ) ), "\n" );
  od;
od;
QUIT_GAP();
