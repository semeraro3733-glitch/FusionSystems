#############################################################################
##
##  second_count77_check.g   The facts on groups and modules that are used in second_count77.g (helper A, 28 December 2026).
##  usage:  gap -q -b -o 2g second_count77_check.g < /dev/null      (about 40 seconds; package ctbllib)
##  L = O^{7'}(Aut_F(A)) <= GL_6(7) has a Sylow 7-subgroup U of order 7 that is not normal, with one Jordan block of size 6 on A.
##  (a) A irreducible.  A normal 7'-subgroup N of L acts homogeneously (its homogeneous components would be fixed by U), A = W tensor V with U acting on both factors, so W or V has dimension 1 (J_2 tensor J_3 = J_4+J_2, and the
##      elements of GL_6(7) that commute with J_6 have their eigenvalues in GF(7)); 6 is not a prime power, so there is no group of extraspecial type, and L is quasi-simple and absolutely irreducible on A.  Part 1 lists these groups.
##  (b) A reducible.  A is uniserial for L, L acts faithfully on the sum of the composition factors, and the possible factors of dimension 2 .. 5 are those of part 2.  2.A_7 is excluded, because the central involution splits A.
##      So L = SL_2(7), PSL_2(7) (part 3: Green correspondence, exactly six modules with one Jordan block of size 6) or A_7 (part 4: the Brauer tree 1 - 6 - 15 - 10 and dim H^1( A_7, 5 ) = 1 give exactly the modules 1/5 and 5/1).
##
#############################################################################
##  Part 1: the quasi-simple groups G0 in GL_6(7) with |G0|_7 = 7 and an irreducible module of dimension 6 over GF(7), from the 7-modular character tables of the GAP character table library
SizeScreen( [ 300, 100 ] );; LoadPackage( "ctbllib", false );; t0 := Runtime();;
nam := AllCharacterTableNames( IsPerfect, true, IsDuplicateTable, false, Size, n -> n mod 7 = 0 and n mod 49 <> 0 );; Print( Length( nam ), " perfect groups with |G|_7 = 7 in the library, ", Runtime()-t0, " ms\n" );
nomod := [];; found := [];; nq := 0;;
for n in nam do t := CharacterTable( n ); z := ClassPositionsOfCentre( t ); f := t/z; if not IsSimple( f ) then continue; fi; nq := nq+1; m := t mod 7;
  if m = fail then # no 7-modular table: a module of dimension 6 is needed, the smallest non-trivial degree in characteristic 0 is printed
    Add( nomod, [ n, Minimum( Filtered( List( Irr( t ), x -> x[1] ), d -> d > 1 ) ) ] ); continue; fi;
  for x in Irr( m ) do if x[1] = 6 then Add( found, [ n, Length( ClassPositionsOfKernel( x ) ), SizeOfFieldOfDefinition( x, 7 ) ] ); fi; od; od;
Print( nq, " quasi-simple groups; irreducible 7-modular characters of degree 6 [ group, classes in the kernel, field ]:\n" ); for x in Collected( found ) do Print( "   ", x, "\n" ); od;
Print( "without a 7-modular table [ name, smallest degree > 1 in characteristic 0 ]: ", nomod, "\n" );
# the extensions that invert the elements of order 7 and keep the module
chk := function( big, small ) local B, S, fus, c, x, r, orb; B := CharacterTable( big ); S := CharacterTable( small ); if B = fail or S = fail then Print( big, ": no table\n" ); return; fi; fus := GetFusionMap( S, B );
  c := Filtered( [ 1 .. NrConjugacyClasses( S ) ], i -> OrdersClassRepresentatives( S )[i] = 7 ); orb := Filtered( [ 1 .. NrConjugacyClasses( B ) ], i -> OrdersClassRepresentatives( B )[i] = 7 );
  x := Filtered( Irr( B ), y -> y[1] = 6 and Length( ClassPositionsOfKernel( y ) ) = 1 ); r := List( x, y -> y{fus} in Irr( S ) );
  Print( small, " in ", big, ": classes of elements of order 7: ", Length( c ), " and ", Length( orb ), "; faithful characters of degree 6 of the larger group: ", Length( x ), ", irreducible on the smaller one: ", r, ", |centre|: ", Length( ClassPositionsOfCentre( S ) ), " and ", Length( ClassPositionsOfCentre( B ) ), "\n" ); end;;
chk( "U3(3).2", "U3(3)" ); chk( "6.L3(4).2_1", "6.L3(4)" ); chk( "6_1.U4(3).2_2", "6_1.U4(3)" ); chk( "3.A7.2", "3.A7" ); chk( "6.A7.2", "6.A7" ); chk( "S7", "A7" ); 
for n in [ "3.A7.2", "6.A7.2" ] do t := CharacterTable( n ); if t <> fail then Print( n, ": classes in the centre: ", Length( ClassPositionsOfCentre( t ) ), "\n" ); fi; od; Print( Runtime()-t0, " ms\n" );
#############################################################################
##  Part 2: the composition factors that are possible if A is reducible: irreducible 7-modular characters of degree 2 .. 5 over GF(7) of quasi-simple groups with |G|_7 = 7
found := [];;
for n in AllCharacterTableNames( IsPerfect, true, IsDuplicateTable, false, Size, n -> n mod 7 = 0 and n mod 49 <> 0 ) do t := CharacterTable( n ); if not IsSimple( t/ClassPositionsOfCentre( t ) ) then continue; fi; m := t mod 7; if m = fail then continue; fi;
  for x in Irr( m ) do if x[1] in [ 2 .. 5 ] and Length( ClassPositionsOfKernel( x ) ) = 1 then Add( found, [ x[1], n, SizeOfFieldOfDefinition( x, 7 ) ] ); fi; od; od;
Print( "faithful irreducible 7-modular characters of degree 2 .. 5 [ degree, group, field ]: ", Collected( found ), "\n" );
#############################################################################
##  Part 3: the indecomposable modules of SL_2(7) over GF(7) with one Jordan block of size 6 for the elements of order 7 are the six Green correspondents of the six modules of dimension 6 of the Borel subgroup
p := 7;; o := Z(p)^0;; U := fail;; H := fail;; N := fail;; w := PrimitiveRootMod( p );;
G := SL( 2, p );; u := [ [ 1, 1 ], [ 0, 1 ] ]*o;; h := [ [ w, 0 ], [ 0, 1/w ] ]*o;; B := Group( u, h );; tr := RightTransversal( G, B );; gu := u;; gv := [ [ 1, 0 ], [ 1, 1 ] ]*o;;
# the module of dimension d of B with one Jordan block and the character e on the quotient M/[M,u]: u acts on the polynomials as x -> x+1, h as x -> c*x (times a character)
mat := function( g, d, e ) local l, b;  # right action on the polynomials f(y) of degree < d by f -> f( y*g^-1 ), y*[[l,b],[0,1/l]] = y/l^2+b/l, times the character l^e
  l := g[1][1]; b := g[1][2]; return List( [ 0 .. d-1 ], k -> List( [ 0 .. d-1 ], function( j ) if j > k then return 0*o; elif j = k then return l^( 2*j+e ); fi; return Binomial( k, j )*l^( 2*j+e )*( -b*l )^( k-j ); end ) ); end;;
hom := function( d, e ) local els; els := [ u, h, u*h, h*u, u^3*h^2 ]; return ForAll( els, a -> ForAll( els, b -> mat( a*b, d, e ) = mat( a, d, e )*mat( b, d, e ) ) ); end;;
for e in [ 0 .. p-2 ] do if not hom( 6, e ) then Print( "convention: e = ", e, " is no homomorphism\n" ); fi; od;
ind := function( g, d, e ) local n, M, i, j, x; n := Length( tr ); M := NullMat( n*d, n*d, GF( p ) ); for i in [ 1 .. n ] do x := tr[i]*g; j := PositionCanonical( tr, x ); M{[ (i-1)*d+1 .. i*d ]}{[ (j-1)*d+1 .. j*d ]} := mat( x*tr[j]^-1, d, e ); od; return M; end;;
for e in [ 0 .. p-2 ] do M := GModuleByMats( [ ImmutableMatrix( GF(p), ind( u, 6, e ) ), ImmutableMatrix( GF(p), ind( gv, 6, e ) ), ImmutableMatrix( GF(p), ind( h, 6, e ) ) ], GF( p ) ); D := MTX.Indecomposition( M ); if D = false or D = fail then Print( "e = ", e, ": indecomposable\n" ); continue; fi;
  for x in D do N := x[2]; if N.dimension mod p <> 0 then U := N.generators[1]-N.generators[1]^0; H := N.generators[3]; jb := List( [ 0 .. 7 ], k -> RankMat( U^k ) ); # M/[M,u] is the cokernel of U: the action of h on it
      T := Filtered( [ 0 .. p-2 ], k -> RankMat( Concatenation( U, H-Z(p)^k*H^0 ) ) < N.dimension );
      soc := MTX.BasisSocle( N ); rad := MTX.BasisRadical( N ); cf := List( MTX.CompositionFactors( N ), y -> y.dimension ); Print( "e = ", e, ": non-projective summand of dimension ", N.dimension, ", one Jordan block: ", jb = [ 6, 5, 4, 3, 2, 1, 0, 0 ], ", composition factors ", cf, ", socle ", Length( soc ), ", head ", N.dimension-Length( rad ),
        ", h on M/[M,u]: Z(7)^", T, ", projective summands ", List( Filtered( D, y -> y[2].dimension mod p = 0 ), y -> y[2].dimension ), "\n" ); fi; od; od; Print( Runtime(), " ms\n" );
#############################################################################
##  Part 4:  the Brauer tree of the principal 7-block of A_7: decomposition matrix
t := CharacterTable( "A7" );; m := t mod 7;; b := PrimeBlocks( t, 7 );; Print( "7-blocks of A_7: defects ", b.defect, "\n" ); pb := Filtered( [ 1 .. Length( Irr( t ) ) ], i -> b.block[i] = b.block[1] );; 
Print( "principal block: ordinary degrees ", List( pb, i -> Irr( t )[i][1] ), ", decomposition matrix ", DecompositionMatrix( m, 1 ), ", Brauer degrees ", Set( List( BlocksInfo( m )[1].modchars, i -> Irr( m )[i][1] ) ), "\n" );
# H^1( A_7, M ) for M = the irreducible module of dimension 5 and its dual (self-dual), from a presentation of A_7 on 2 generators
G := AlternatingGroup( 7 );; iso := IsomorphismFpGroupByGenerators( G, [ (1,2,3), (3,4,5,6,7) ] );; F := Range( iso );; fr := FreeGeneratorsOfFpGroup( F );; rel := RelatorsOfFpGroup( F );; pg := [ (1,2,3), (3,4,5,6,7) ];; o := Z(7)^0;;
V := List( pg, g -> PermutationMat( g, 7, GF(7) ) );; PM := GModuleByMats( V, GF(7) );; five := First( MTX.CompositionFactors( PM ), x -> x.dimension = 5 );; mats := five.generators;;
# derivations d: d(gh) = d(g)*h + d(h); the value of d on a word is linear in ( d(g1), d(g2) )
der := function( w ) local L, cur, k, i, e, gi; L := [ NullMat( 5, 5, GF(7) ), NullMat( 5, 5, GF(7) ) ]; for k in LetterRepAssocWord( w ) do i := AbsInt( k ); gi := mats[i]; if k > 0 then L := List( L, x -> x*gi ); L[i] := L[i]+gi^0; else L[i] := L[i]-gi^0; L := List( L, x -> x*gi^-1 ); fi; od; return Concatenation( L[1], L[2] ); end;;
M := List( [ 1 .. 10 ], i -> Concatenation( List( rel, r -> der( r )[i] ) ) );; Print( "relators ", Length( rel ), ": dim Z^1 = ", 10-RankMat( M ), ", dim B^1 = 5, dim H^1( A_7, 5 ) = ", 5-RankMat( M ), "\n" ); Print( Runtime(), " ms\n" );
QUIT;
