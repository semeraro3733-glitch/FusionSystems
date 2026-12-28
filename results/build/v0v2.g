#############################################################################
##
##  v0v2.g    S = 3_9/355816152 = 3^{1+2}_+ x SmallGroup( 3^6, 100 ), where SmallGroup( 3^6, 100 ) = B(3,6;0,1,1,0).  F(3^6,100,2) and F(3^6,100,3) are the fusion systems on the second factor with only one
##            class of essential subgroups, V_0 and V_2, respectively, where V_i = < s s_1^i, s_5 >.  All other data of these two are equal.  This program finds i for each fusion system on S with only one such class.
##            (V_1 is cyclic of order 9.  In Table 3^6#100 of Parker and Semeraro, Math. Comp. 90, the two subgroups are called V_1 and V_2.)
##  usage (in this directory):  gap -q -b -o 3g -l ";../../gap" v0v2.g < /dev/null
##  A line "#V 3_9/355816152 <number of F> <i>" for every such F; index.py contains the result.
##
Read( "../load.g" );
r := FusionResults( "3_9", "355816152" );; S := r.group;; pc := Pcgs( S );; el := v -> PcElementByExponentsNC( pc, v );;

# B(3,6;0,1,1,0) with the generators s, s_1, ..., s_5 as in the paper (section "The tables and the notation")
f := FreeGroup( "s", "s1", "s2", "s3", "s4", "s5" );; s := f.1;; x := Concatenation( List( [ 2 .. 6 ], i -> f.( i ) ), [ One( f ), One( f ) ] );;
rels := Concatenation( List( [ 2 .. 6 ], i -> Comm( x[i-1], s ) / x[i] ), [ Comm( x[1], x[2] ) / x[5], Comm( x[1], x[3] ), Comm( x[1], x[4] ), Comm( x[1], x[5] ), s^3, x[1]^3 * x[2]^3 * x[3] / x[5] ],
                       List( [ 2 .. 5 ], i -> x[i]^3 * x[i+1]^3 * x[i+2] ) );;
G := f / rels;; hom := EpimorphismPGroup( G, 3, 6 );; B := Image( hom );; if IdGroup( B ) <> [ 729, 100 ] then Error( "wrong group" ); fi;
sB := Image( hom, G.1 );; s1 := Image( hom, G.2 );; s5 := Image( hom, G.6 );;
M := List( [ 0, 1, 2 ], i -> NormalClosure( B, Subgroup( B, [ sB*s1^i, s5 ] ) ) );;    # the maximal subgroups of B that contain V_0, V_1 and V_2
if ForAny( GeneratorsOfGroup( AutomorphismGroup( B ) ), a -> Image( a, M[1] ) <> M[1] or Image( a, M[3] ) <> M[3] ) then Error( "V_0 and V_2 are not invariant" ); fi;

# [ E, O^3(O^{3'}(Aut_F(E))) ]
Comm1 := function( e )
  local E, gens, auts, A, K, k, y, l;
  gens := List( e.gens, el ); E := Subgroup( S, gens ); auts := List( e.auts, a -> GroupHomomorphismByImages( E, E, gens, List( a, el ) ) ); Append( auts, List( GeneratorsOfGroup( E ), g -> InnerAutomorphism( E, g ) ) );
  A := Group( auts ); K := NormalClosure( A, SylowSubgroup( A, 3 ) ); K := NormalClosure( K, SylowSubgroup( K, 2 ) );
  l := []; for k in GeneratorsOfGroup( K ) do for y in GeneratorsOfGroup( E ) do Add( l, y^-1 * Image( k, y ) ); od; od; return Subgroup( S, l ); end;;
for d in r.data do
  e5 := Filtered( d.ess, e -> Size( Subgroup( S, List( e.gens, el ) ) ) = 3^5 );;    # the groups S_1 x V_i
  e8 := Filtered( d.ess, e -> Size( Subgroup( S, List( e.gens, el ) ) ) = 3^8 );;    # the groups P x S_2 with P of order 9
  if Length( e5 ) = 1 then
    V := NormalClosure( S, Comm1( e5[1] ) );;                                        # the maximal subgroup of S_2 that contains V_i
    P := NormalClosure( S, Comm1( e8[1] ) );; C := Centralizer( S, P );;             # C = P x S_2
    if Size( P ) <> 9 or Size( C ) <> 3^8 or Size( V ) <> 3^5 or not IsSubset( C, V ) then Error( "this should not happen" ); fi;
    nat := NaturalHomomorphismByNormalSubgroup( C, P );; iso := IsomorphismGroups( Image( nat ), B );;
    if iso = fail then Error( "no isomorphism" ); fi;
    Print( "#V 3_9/355816152 ", d.number, " ", Position( M, Image( iso, Image( nat, V ) ) ) - 1, "\n" );
  fi;
od;
QUIT_GAP();
