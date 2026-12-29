# types_a.g   SL_2(9) and Alt(6) with their modules of dimension 4 and 6 over GF(3); records hS, hA for XB2_Get
G := SL( 2, 9 );; ov := Orbit( G, [ Z(9)^0, 0*Z(9) ], OnRight );; act := ActionHomomorphism( G, ov, OnRight );; H := Image( act, G );;
gm := GeneratorsOfGroup( G );; gp := List( gm, g -> Image( act, g ) );; H := Group( gp );;
nat := XB_Blow( gm );; s2 := XB_Blow( List( gm, XB_Sym2 ) );;
A6 := AlternatingGroup( 6 );; f := MTX.CollectedFactors( PermutationGModule( A6, F3 ) );; u4 := First( f, x -> x[1].dimension = 4 )[1].generators;;
hom := NaturalHomomorphismByNormalSubgroup( H, Center( H ) );; Q := Image( hom );; iso := IsomorphismGroups( Q, A6 );; rho := GroupHomomorphismByImages( A6, Group( u4 ), GeneratorsOfGroup( A6 ), u4 );;
u4s := List( gp, g -> Image( rho, Image( iso, Image( hom, g ) ) ) );; tau := GroupHomomorphismByImages( H, Group( s2 ), gp, s2 );;
s2a := List( GeneratorsOfGroup( A6 ), a -> Image( tau, PreImagesRepresentative( hom, PreImagesRepresentative( iso, a ) ) ) );;
hA := XB_Setup( "A6", A6, [ [ "U4", u4 ], [ "U6", s2a ] ] );; hS := XB_Setup( "SL29", H, [ [ "N", nat ], [ "U4", u4s ] ] );;
