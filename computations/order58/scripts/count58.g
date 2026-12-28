#############################################################################
##
##  count58.g   The number of saturated systems F with O_5(F) = 1 and O^5(F) = F on groups of order 5^8, counted without Stage 1 and Stage 2 (helper A, 27 December 2026).
##  usage:  gap -q -b -o 2g count58.g < /dev/null        (about 20 seconds; no other files are needed)
##
##  Method.  The systems F with O^{5'}(F) = F0 correspond, up to isomorphism, to the conjugacy classes of 5'-subgroups K of H = Out(S,F0) = Aut(S,F0)/Aut_F0(S) (Broto, Castellana, Grodal, Levi, Oliver,
##  Extensions of p-local finite groups).  O_5(F) = O_5(F0), and O^5(F) = F iff K has no non-trivial fixed quotient on S/foc(F0).  For S = S1 x S2 and F0 = F1 x F2 the group H is H1 x H2,
##  extended by C_2 if (S1,F1) and (S2,F2) are isomorphic.  For S with an abelian subgroup A of index 5 the systems F0 are given by O^{5'}(Aut_F(A)) and the classes of pearls (Craven, Oliver, Semeraro).
##
SizeScreen( [ 300, 100 ] );; Total := 0;; Row := function( name, n ) Total := Total+n; Print( "ROW ", name, ": ", n, "\n" ); end;;
C := n -> CyclicGroup( IsPermGroup, n );; T1 := Group( () );; Cl := G -> Number( ConjugacyClassesSubgroups( G ), x -> Size( Representative( x ) ) mod 5 <> 0 );; AGL := Group( (1,2,3,4,5), (2,3,5,4) );;
#############################################################################
##  (1) S_0 = Sylow 5-subgroup of PSp_4(25).  Out(S) modulo O_5 is D = (GF(25)^* x GF(25)^*) : Gal; ( l, m ) acts on S/V as l, on V/[V,S] as m, on Z(S) as m*l^2 (V = 25^3).
##  Essential subgroups: V (PSL_2(25), torus (n^-1,n) with n a square), Q = 25^(1+2) (SL_2(25), torus (l,l^-2)), P = 25^2 (SL_2(25), torus (l,l^-3)).  Sets: {V,Q}, {V,P}, {P}.
z := PermList( Concatenation( [ 2 .. 24 ], [ 1 ] ) );; w := PermList( Concatenation( [ 1 .. 24 ], [ 26 .. 48 ], [ 25 ] ) );; ph := PermList( Concatenation( List( [ 0 .. 23 ], i -> ( 5*i mod 24 )+1 ), List( [ 0 .. 23 ], i -> ( 5*i mod 24 )+25 ) ) );;
D := Group( z, w, ph );; tV := z^-2*w^2;; tQ := z*w^-2;; tP := z*w^-3;; f := function( l ) local U; U := Subgroup( D, l ); if not IsNormal( D, U ) then Error( "not normal" ); fi; return Cl( D/U ); end;;
n0 := [ f( [ tV, tQ ] ), f( [ tV, tP ] ), f( [ tP ] ) ];; Print( "S_0: |D| = ", Size( D ), ", sets {V,Q}, {V,P}, {P}: ", n0, "\n" ); Row( "S_0 (Sylow 5-subgroup of PSp_4(25))", Sum( n0 ) );
#############################################################################
##  (2) the products.  A type is [ H, chi, number ]: chi = true if H = C_4 acts faithfully on S/foc(F0), which has order 5; chi = false if foc(F0) = S.  The types were read off from the known systems.
t3 := [ [ C(2), false, 1 ], [ T1, false, 1 ] ];;                                                                               # 5^(1+2): PSL_3(5), Th
t4 := [ [ C(4), false, 4 ], [ C(2), false, 5 ], [ AGL, false, 2 ], [ T1, false, 2 ] ];;                                         # 5^4 #7: 13 types
t5 := [ [ T1, false, 38 ], [ C(2), false, 8 ], [ C(4), true, 2 ] ];;                                                           # 5^5 #30: 48 types
adm := function( a, b ) local G, p1, p2; G := DirectProduct( a[1], b[1] ); p1 := Projection( G, 1 ); p2 := Projection( G, 2 ); return Number( List( ConjugacyClassesSubgroups( G ), Representative ), K -> Size( K ) mod 5 <> 0
  and ( not a[2] or Size( Image( p1, K ) ) > 1 ) and ( not b[2] or Size( Image( p2, K ) ) > 1 ) ); end;;  o1 := [ T1, false, 1 ];;
one := t -> Sum( t, a -> a[3]*adm( o1, a ) );; two := function( s, t ) return Sum( s, a -> Sum( t, b -> a[3]*b[3]*adm( a, b ) ) ); end;;
same := t -> Sum( [ 1 .. Length( t ) ], i -> t[i][3]*Cl( WreathProduct( t[i][1], SymmetricGroup( 2 ) ) )+Binomial( t[i][3], 2 )*adm( t[i], t[i] )+Sum( [ i+1 .. Length( t ) ], j -> t[i][3]*t[j][3]*adm( t[i], t[j] ) ) );;
Print( "known numbers, 5^3 #3: ", one( t3 ), " (3), 5^4 #7: ", one( t4 ), " (30), 5^5 #30: ", one( t5 ), " (58), 5^3 x 5^3: ", same( t3 ), " (12), 5^3 x 5^4 #7: ", two( t3, t4 ), " (107)\n" );
Row( "5^4 #7 x 5^4 #7", same( t4 ) ); Row( "7.32953.100000000000 = 5^3 #3 x 5^5 #30", two( t3, t5 ) );
#############################################################################
##  (3) S = C_5 wr C_5 x C_5^2 = V : <t>, V = GF(5)^7, t with Jordan blocks of sizes 5, 1, 1.  V is essential, G = Aut_F(V), G0 = O^{5'}(G); V is indecomposable for G0 and N_G0(<t>) acts irreducibly on
##  C_V(t)/Z_0, Z_0 = V(t-1)^4 (Green correspondence and O_5(F) = 1); so G0 is A_8, Sp_6(2), 2^6:A_7 or 4^6:A_7.  There is one class of pearls, <x>Z(S) (type B) or <x>Z_2(S) (type H), and F is determined by G and the type.
##  G must contain the torus of the pearl: g with t^g = t^2, trivial on C_V(t)/Z_0, and on Z_0 equal to 1 (type H) or 1/2 (type B).
C1 := function( name, G0, N ) local hom, P, T, t, NT, Zt, Z0, W, x, g, act, tau, U, f, L, r; hom := NiceMonomorphism( N ); P := Image( hom, N ); T := SylowSubgroup( P, 5 ); t := PreImagesRepresentative( hom, T.1 ); NT := Normalizer( P, T );
  Zt := NullspaceMat( t-t^0 ); Z0 := BaseMat( Filtered( (t-t^0)^4, v -> not IsZero( v ) ) ); if Size( T ) <> 5 or Length( Zt ) <> 3 or Length( Z0 ) <> 1 then Error( "blocks" ); fi; W := Concatenation( Z0, BaseSteinitzVectors( Zt, Z0 ).factorspace );
  tau := [ [], [] ]; for x in RightTransversal( NT, T ) do g := PreImagesRepresentative( hom, x ); if t^g <> t^2 then continue; fi; act := List( W, v -> SolutionMat( W, v*g ) ); if act{[2,3]}{[2,3]} <> IdentityMat( 2, GF(5) ) then continue; fi;
    if act[1][1] = Z(5)^0 then Add( tau[1], x ); elif act[1][1] = (2*Z(5)^0)^-1 then Add( tau[2], x ); fi; od;
  U := Image( hom, G0 ); if not IsNormal( P, U ) then Error( "not normal" ); fi; f := NaturalHomomorphismByNormalSubgroup( P, U ); L := List( ConjugacyClassesSubgroups( Image( f ) ), Representative );
  r := List( tau, l -> Number( L, K -> Size( K ) mod 5 <> 0 and ForAny( l, x -> Image( f, x ) in K ) ) ); Print( "  G0 = ", name, ", order ", Size( U ), ", N/G0 = ", StructureDescription( Image( f ) ), ": type H ", r[1], ", type B ", r[2], "\n" ); return Sum( r ); end;;
o := Z(5)^0;; PM := g -> PermutationMat( g, 7, GF(5) );; DG := l -> DiagonalMat( l*o );; sc := DG( [2,2,2,2,2,2,2] );; DL := function( g ) local M; M := PermutationMat( g, 8, GF(5) ); return List( [ 1 .. 7 ], i -> ( M[i]-M[8] ){[1..7]} ); end;;
Gn := GeneratorsOfGroup;; a7 := List( Gn( AlternatingGroup( 7 ) ), PM );; s7 := List( Gn( SymmetricGroup( 7 ) ), PM );; we := List( Gn( WeylGroup( RootSystem( SimpleLieAlgebra( "E", 7, Rationals ) ) ) ), m -> m*o );;
n3 := C1( "A_8", Group( List( Gn( AlternatingGroup( 8 ) ), DL ) ), Group( Concatenation( List( Gn( SymmetricGroup( 8 ) ), DL ), [ sc ] ) ) )+C1( "Sp_6(2)", DerivedSubgroup( Group( we ) ), Group( Concatenation( we, [ sc ] ) ) )
  +C1( "2^6:A_7", Group( Concatenation( a7, [ DG( [-1,-1,1,1,1,1,1] ) ] ) ), Group( Concatenation( s7, [ sc, DG( [-1,1,1,1,1,1,1] ) ] ) ) )+C1( "4^6:A_7", Group( Concatenation( a7, [ DG( [2,3,1,1,1,1,1] ) ] ) ), Group( Concatenation( s7, [ DG( [2,1,1,1,1,1,1] ) ] ) ) );;
Row( "7.33964.100000000000 = C_5 wr C_5 x C_5^2", n3 );
#############################################################################
##  (4) S = 7.1287.10020 of maximal class, A = gamma_1(S) = 25 x 25 x 25 x 5 abelian, all elements outside A of order 5 (Sylow 5-subgroup of PSL_5(q), 25 || q-1).  Out(S) modulo O_5 is Z_4 x Z_4: ( r, s ) acts on S/A as
##  2^r and on A/gamma_2(S) as 2^s.  The classes of pearls have coordinates i in GF(5) (< x a^i >); ( r, s ) maps i to i*2^(s-r), and Aut(S) induces AGL_1(5).  Tori: A (A_5) (2,2), <x>Z_2(S) (type H) (1,2), <x>Z(S) (type B) (1,1).
##  H-pearls: one coordinate, 0.  O_5(F) = 1 iff there is a B-pearl or an H-pearl together with A.  Counted are the triples ( Out_F(S), A essential or not, set of pearls ) up to AGL_1(5).
h := false;; D4 := AbelianGroup( IsPermGroup, [ 4, 4 ] );; el := function( r, s ) return D4.1^r*D4.2^s; end;; n4 := 0;; Yy := [];; mu := [];; NN := T1;;
for K in AllSubgroups( D4 ) do for ess in [ false, true ] do for h in [ false, true ] do if ( ess and not el( 2, 2 ) in K ) or ( h and not el( 1, 2 ) in K ) then continue; fi;
  mu := Set( Filtered( Cartesian( [0..3], [0..3] ), y -> el( y[1], y[2] ) in K ), y -> 2^( ( y[2]-y[1] ) mod 4 ) mod 5 ); Yy := Filtered( Combinations( [ 0 .. 4 ] ), y -> ForAll( mu, m -> Set( y, i -> m*i mod 5 ) = y ) and not ( h and 0 in y ) );
  Yy := Filtered( Yy, y -> ( y = [] or el( 1, 1 ) in K ) and ( y <> [] or ( ess and h ) ) ); NN := Normalizer( AGL, Group( Concatenation( [ () ], List( mu, m -> PermList( List( [ 0 .. 4 ], i -> ( m*i mod 5 )+1 ) ) ) ) ) );
  if h then NN := Stabilizer( NN, 1 ); fi; n4 := n4+Length( Orbits( NN, List( Yy, y -> Set( y+1 ) ), OnSets ) ); od; od; od;
Row( "7.1287.10020 (maximal class, abelian subgroup of index 5)", n4 );
#############################################################################
##  (5) S = 7.1287.10120 of maximal class, gamma_1(S) not abelian: B-pearls only, Out_F(S) = Z_4 is a Hall 5'-subgroup of Out(S) and acts trivially on the five coordinates, Aut(S) induces a cyclic group of order 5 on them (computed).
Row( "7.1287.10120 (maximal class, exotic)", Length( Orbits( C( 5 ), Filtered( Combinations( [ 1 .. 5 ] ), y -> y <> [] ), OnSets ) ) );
Print( "sum: ", Total, ";  with the systems of S_1 (9) and S_w (4), which are not counted here: ", Total+13, "\n" ); QUIT;
