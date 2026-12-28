#############################################################################
##
##  extensions.g   The finite groups with the fusion systems on the four groups S for which [PS21] has no table: S is a Sylow p-subgroup of L = PSL_3(9), PSL_3(25), PSL_4(5) or PSU_4(5), and every
##  fusion system is that of an extension L.X with X <= Out(L).  The program compares the group Aut_F(S), as a permutation group on S, with Aut_{L.X}(S) for all X up to conjugacy, by the classes of a
##  p-complement and the numbers of their fixed points on S; these invariants are different for all X.
##
##  usage (in the directory results):  gap -q -b -o 4g -l ";../gap" -c 'TYPE := "9";' ../computations/small_orders/scripts/extensions.g < /dev/null
##  TYPE is "9" (3_6/469), "25" (5_6/276), "4" (5_6/609) or "U" (5_6/616).  output: a line #LABEL folder/group number [ group ] for each fusion system; see ../logs/extensions.txt and results/build/small.tsv.
##  phi: field automorphism, gamma: graph automorphism, delta: diagonal automorphism diag(z,1,...,1) with a generator z of the multiplicative group of the field.
##
Read( "load.g" );  SetPrintFormattingStatus( "*stdout*", false );
# invariants of a group A of permutations of the elements of S, with a normal Sylow p-subgroup: the classes of a p-complement with their fixed points
Inv := function( A, p ) local H, c; H := HallSubgroup( A, Filtered( PrimeDivisors( Size( A ) ), q -> q <> p ) );
  return [ Size( H ), Collected( List( ConjugacyClasses( H ), c -> [ Order( Representative( c ) ), Size( c ), NrMovedPoints( Representative( c ) ) ] ) ) ]; end;;
OfSystem := function( dir, grp, j ) local r, S, pc, L, el, d, g; r := FusionResults( dir, grp ); S := r.group; pc := Pcgs( S ); L := AsSSortedList( S ); el := v -> PcElementByExponentsNC( pc, v ); d := r.data[j];
  g := List( d.autS, a -> GroupHomomorphismByImages( S, S, AsList( pc ), List( a, el ) ) ); Append( g, List( pc, x -> InnerAutomorphism( S, x ) ) );
  return Group( List( g, a -> PermList( List( L, x -> PositionSorted( L, ImagesRepresentative( a, x ) ) ) ) ) ); end;;
Model := function( gens, maps )   # gens: matrices generating S; maps: functions on S;  the permutations
  local L, q, x, g, y, P; L := AsSSortedList( Group( gens ) ); P := f -> PermList( List( L, x -> PositionSorted( L, f( x ) ) ) );
  # test that the maps are automorphisms
  for g in maps do for q in [ 1 .. 50 ] do x := Random( L ); y := Random( L ); if g( x*y ) <> g( x )*g( y ) or not g( x ) in L then Error( "no automorphism" ); fi; od; od;
  return rec( inn := List( gens, s -> P( x -> x^s ) ), maps := List( maps, P ) ); end;;
Go := function( dir, grp, gens, torusL, outs )   # outs: list of [ name, list of maps ]
  local m, all, k, inv, j, p, A, r, i, n, fam; p := PrimePGroup( FusionResults( dir, grp ).group ); inv := [];
  all := []; for r in outs do Append( all, r[2] ); od;
  for r in outs do m := Model( gens, Concatenation( torusL, r[2] ) ); A := Group( Concatenation( m.inn, m.maps ) ); Add( inv, Inv( A, p ) ); od;
  if Length( Set( inv ) ) < Length( inv ) then Print( "the invariants do not separate: ", List( Collected( inv ), x -> [ x[2], List( Filtered( [ 1 .. Length( inv ) ], i -> inv[i] = x[1] ), i -> outs[i][1] ) ] ), "\n" ); fi;
  for j in [ 1 .. FusionResults( dir, grp ).number ] do i := Inv( OfSystem( dir, grp, j ), p ); Print( "#LABEL ", dir, "/", grp, " ", j, " ", List( Filtered( [ 1 .. Length( inv ) ], k -> inv[k] = i ), k -> outs[k][1] ), "\n" ); od; end;;
U3 := function( q ) local F, B; F := GF( q ); B := Basis( F ); return Concatenation( List( B, b -> [ [ 1, b, 0 ], [ 0, 1, 0 ], [ 0, 0, 1 ] ] * One( F ) ), List( B, b -> [ [ 1, 0, 0 ], [ 0, 1, b ], [ 0, 0, 1 ] ] * One( F ) ) ); end;;
Dia := function( l ) local d; d := DiagonalMat( l ); return x -> x^d; end;;
Fro := function( p ) return x -> List( x, r -> List( r, a -> a^p ) ); end;;
Gra := function( n, q ) local J; J := PermutationMat( Product( [ 1 .. Int( n/2 ) ], i -> ( i, n+1-i ) ), n, GF( q ) ); return x -> ( TransposedMat( x )^-1 )^J; end;;
Com := function( f, g ) return x -> g( f( x ) ); end;;
if TYPE = "9" then z := Z(9);; o := z^0;;
  Go( "3_6", "469", U3( 9 ), [ Dia( [ z, o, o ] ), Dia( [ o, o, z ] ) ], [ [ "PSL_3(9)", [ ] ], [ "PSL_3(9)<phi>", [ Fro( 3 ) ] ], [ "PSL_3(9)<gamma>", [ Gra( 3, 9 ) ] ], [ "PSL_3(9)<phi gamma>", [ Com( Fro( 3 ), Gra( 3, 9 ) ) ] ],
    [ "Aut(PSL_3(9))", [ Fro( 3 ), Gra( 3, 9 ) ] ] ] );
elif TYPE = "25" then z := Z(25);; o := z^0;;  d := Dia( [ z, o, o ] );; f := Fro( 5 );; g := Gra( 3, 25 );; fg := Com( f, g );;
  Go( "5_6", "276", U3( 25 ), [ Dia( [ z^3, o, o ] ), Dia( [ o, o, z^3 ] ), Dia( [ z, z^-1, o ] ), Dia( [ o, z, z^-1 ] ) ], [ [ "PSL_3(25)", [ ] ], [ "PSL_3(25)<phi gamma>", [ fg ] ], [ "PSL_3(25)<phi>", [ f ] ], [ "PSL_3(25)<gamma>", [ g ] ],
    [ "PGL_3(25)", [ d ] ], [ "PSL_3(25)<phi,gamma>", [ f, g ] ], [ "PGL_3(25)<phi gamma>", [ d, fg ] ], [ "PGL_3(25)<phi>", [ d, f ] ], [ "PGL_3(25)<gamma>", [ d, g ] ], [ "Aut(PSL_3(25))", [ d, f, g ] ] ] );
elif TYPE = "4" then z := Z(5);; o := z^0;;  d := Dia( [ z, o, o, o ] );; d2 := Dia( [ z^2, o, o, o ] );; g := Gra( 4, 5 );; gd := Com( g, d );;
  gens := List( [ 1 .. 3 ], function( i ) local m; m := IdentityMat( 4, GF(5) ); m := List( m, ShallowCopy ); m[i][i+1] := o; return m; end );;
  Go( "5_6", "609", gens, [ Dia( [ z, z^-1, o, o ] ), Dia( [ o, z, z^-1, o ] ), Dia( [ o, o, z, z^-1 ] ) ], [ [ "PSL_4(5)", [ ] ], [ "PSL_4(5)<delta^2>", [ d2 ] ], [ "PSL_4(5)<gamma>", [ g ] ], [ "PSL_4(5)<gamma delta>", [ gd ] ],
    [ "PGL_4(5)", [ d ] ], [ "PSL_4(5)<delta^2,gamma>", [ d2, g ] ], [ "PSL_4(5)<delta^2,gamma delta>", [ d2, gd ] ], [ "Aut(PSL_4(5))", [ d, g ] ] ] );
elif TYPE = "U" then z := Z(25);; o := z^0;;  n := 0*o;;
  # the unipotent radical of the Borel subgroup for the form with antidiagonal Gram matrix: generators of the root subgroups
  J := PermutationMat( (1,4)(2,3), 4, GF(25) );; her := x -> x * J * TransposedMat( Fro( 5 )( x ) );;
  all := [];; for a in Elements( GF(25) ) do m := List( IdentityMat( 4, GF(25) ), ShallowCopy );; m[1][2] := a;; for b in Elements( GF(25) ) do m2 := List( m, ShallowCopy );; m2[3][4] := b;; if her( m2 ) = J then Add( all, m2 ); fi; od; od;;
  for a in Elements( GF(25) ) do m := List( IdentityMat( 4, GF(25) ), ShallowCopy );; m[2][3] := a;; if her( m ) = J then Add( all, m ); fi; od;;
  Print( "order of S: ", Size( Group( all ) ), "\n" ); gens := SmallGeneratingSet( SylowSubgroup( Group( all ), 5 ) );;
  T := function( a, b ) return Dia( [ a, b, b^-5, a^-5 ] ); end;;  d := T( z, o );; f := Fro( 5 );;
  Go( "5_6", "616", gens, [ T( z^2, o ), T( z, z^-1 ), T( z, z ) ], [ [ "PSU_4(5)", [ ] ], [ "PGU_4(5)", [ d ] ], [ "PSU_4(5)<phi>", [ f ] ], [ "PSU_4(5)<phi delta>", [ Com( f, d ) ] ], [ "Aut(PSU_4(5))", [ d, f ] ] ] );
fi;
QUIT_GAP();
