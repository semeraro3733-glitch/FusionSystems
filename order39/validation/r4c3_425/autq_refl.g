# Reflections in the image of Aut(729#425) on Q/Phi(Q) (9 December 2026; README log of 02:25 UTC): does Aut(Q)
# induce a reflection whose fixed hyperplane is Ahat/Phi (the image of the abelian maximal subgroup)?  This is what
# the central involution of O^{3'}(Out_F(E)) would induce for a maximal E = <R, a', h> (test II.2(ii)) on which h'
# acts as a transvection.  Output: autq_refl.run.
LoadPackage( "autpgrp" );
Q := SmallGroup( 729, 425 );
A := AutomorphismGroup( Q );
PhiQ := FrattiniSubgroup( Q );
mp := ModuloPcgs( Q, PhiQ );
mat := f -> List( mp, x -> ExponentsOfPcElement( mp, Image( f, x ) ) ) * One( GF( 3 ) );
G := Group( List( GeneratorsOfGroup( A ), mat ) );
M := First( MaximalSubgroups( Q ), IsAbelian );
H := VectorSpace( GF( 3 ), List( Pcgs( M ), x -> ExponentsOfPcElement( mp, x ) * One( GF( 3 ) ) ) );
Print( "Ahat/Phi = ", Basis( H ), "\n" );
refl := Filtered( Elements( G ), g -> Order( g ) = 2 and RankMat( g - g^0 ) = 1 );
fix := List( refl, g -> VectorSpace( GF( 3 ), NullspaceMat( g - g^0 ) ) );
neg := List( refl, g -> NullspaceMat( g + g^0 ) );
Print( "reflections ", Length( refl ), "; with fixed hyperplane Ahat/Phi: ", Number( fix, F -> F = H ), "\n" );
Print( "fixed hyperplanes containing e1: ", Number( fix, F -> [1,0,0,0]*One(GF(3)) in F ), "; (-1)-vectors in Ahat/Phi: ",
       Number( neg, n -> n[1] in H ), "\n" );
Print( "distinct fixed hyperplanes: ", Length( Set( fix ) ), "\n" );
# all elements acting trivially on Ahat/Phi
triv := Filtered( Elements( G ), g -> ForAll( Basis( H ), v -> v * g = v ) );
Print( "elements trivial on Ahat/Phi: ", Length( triv ), " orders ", Collected( List( triv, Order ) ), "\n" );
QUIT;
