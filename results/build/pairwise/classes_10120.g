#############################################################################
##
##  classes_10120.g   A second proof that the seven fusion systems in results/5_8/7.1287.10120.g are pairwise not isomorphic, without IsomorphismFusionSystems.
##  usage (in this directory):  gap -q -b -o 3g -l ";../../../gap" classes_10120.g < /dev/null
##
##  The seven systems have the same subgroup C = Out_F(S) of order 4 of Out(S).  An isomorphism between two of them is an automorphism of S whose image in Out(S) normalizes C.  The normalizer N of C in Out(S) acts on the
##  S-classes of subgroups of S.  The five classes of essential subgroups of system 1 are permuted by N, and the essential subgroups of the other systems belong to these five classes.  So systems whose sets of classes
##  are in different orbits of N are not isomorphic.  The program prints the orders of Out(S), C and N, the group induced by N on the five classes, its orbits on the non-empty sets of classes, and for each system the set
##  of its classes and the number of its orbit.  The result: N induces a cyclic group of order 5, with 1+2+2+1+1 = 7 orbits on the non-empty sets of classes, and each orbit contains exactly one of the seven systems.
##
Read( "../../load.g" ); SetPrintFormattingStatus( "*stdout*", false );
r := FusionResults( "5_8", "7.1287.10120" );; S := r.group;; sys := List( [ 1 .. r.number ], j -> FusionResult( "5_8", "7.1287.10120", j ) );;
A := AutomorphismGroup( S );; iso := IsomorphismPcGroup( A );; if iso = fail then iso := IsomorphismPermGroup( A ); fi;
nat := NaturalHomomorphismByNormalSubgroup( Image( iso ), Image( iso, InnerAutomorphismsAutomorphismGroup( A ) ) );; O := Image( nat );;
outF := List( sys, F -> Subgroup( O, List( F!.autSgens, a -> Image( nat, Image( iso, a ) ) ) ) );; C := outF[1];; N := Normalizer( O, C );;
Print( "|Out(S)| = ", Size( O ), "   |C| = ", Size( C ), "   |N| = ", Size( N ), "   the systems with Out_F(S) = C: ", Filtered( [ 1 .. Length( sys ) ], j -> outF[j] = C ), "\n" );
ess := sys[1]!.ess;; number := X -> Filtered( [ 1 .. Length( ess ) ], k -> RepresentativeAction( S, X, ess[k] ) <> fail );;      # the number of the S-class of X, in a list; the empty list if X is in none of the classes
images := List( GeneratorsOfGroup( N ), function( g ) local a; a := PreImagesRepresentative( iso, PreImagesRepresentative( nat, g ) ); return List( ess, X -> number( Image( a, X ) ) ); end );;
Print( "images of the classes 1 to ", Length( ess ), " under the generators of N: ", images, "\n" );
G := Group( List( images, l -> PermList( Concatenation( l ) ) ), () );; orbits := Filtered( List( Orbits( G, Combinations( [ 1 .. Length( ess ) ] ), OnSets ), Set ), o -> o <> [ [ ] ] );; SortBy( orbits, o -> [ Length( o[1] ), o ] );
Print( "N induces ", StructureDescription( G ), " on the classes, with ", Length( orbits ), " orbits on the non-empty sets of classes: ", List( orbits, o -> o[1] ), " and their images\n" );
for j in [ 1 .. Length( sys ) ] do set := List( sys[j]!.ess, number ); if [] in set then Error( "a new class" ); fi; set := Set( Concatenation( set ) ); Print( "system ", j, ": classes ", set, ", orbit ", PositionProperty( orbits, o -> set in o ), "\n" ); od;
QUIT_GAP();
