#############################################################################
##
##  check_open58.g   The computational facts used in Propositions 16F-16I of ../THEORY.md for the last 11 groups of order 5^8 (all of them indecomposable, without an abelian subgroup of index 5).
##  usage (in this directory):  gap -q -b -o 3g -l ";../../../gap" -c 'PARTS := [ "F", "G", "H", "I" ];' check_open58.g < /dev/null
##
Read( "stage1a58.g" ); Read( "tests58.g" ); Read( "fast58.g" ); Read( "natural.g" ); LoadPackage( "autpgrp", false );; Read( "torus.g" );
OC_n := 0;; OC_bad := 0;; OC := function( name, ok ) OC_n := OC_n+1; if ok <> true then OC_bad := OC_bad+1; Print( "FAILURE ", name, "\n" ); else Print( "#   ok: ", name, "\n" ); fi; end;;
# the classes that are left by (N1) alone
OC_Left := function( n ) local left, changed, i; left := [ 1 .. Length( n.info ) ]; repeat changed := false; for i in ShallowCopy( left ) do
    if not n.info[i].hasC and ForAll( n.info[i].into, l -> not l in left or l = n.conf[i] ) then RemoveSet( left, i ); changed := true; fi; od; until not changed; return left; end;;
OC_Start := function( id ) local S, r, n; S := S58_GroupOfId( id ); r := FS58_Cheap( S ); n := FSN_Reduce( S, FSN_Cands( r.cands ) ); Print( "# ", id, ": sets of classes left by (N1)-(N10): ", n.sets7, "; all rules: ", n.reason, "\n" ); return rec( S := S, L := FSN_Cands( r.cands ), n := n, left := OC_Left( n ), a := AutomorphismGroupPGroup( S ) ); end;;
OC_Char := function( a, U ) return ForAll( Concatenation( a.glAutos, a.agAutos ), f -> ForAll( GeneratorsOfGroup( U ), x -> ImagesRepresentative( f, x ) in U ) ); end;;     # U is invariant under Aut(S)
OC_Factors := function( E ) local a, mp; a := AutomorphismGroupPGroup( E ); mp := ModuloPcgs( E, FrattiniSubgroup( E ) ); return SortedList( List( MTX.CompositionFactors( GModuleByMats( List( Concatenation( a.glAutos, a.agAutos ), f -> ImmutableMatrix( GF( 5 ), TT_Mat( mp, f ) ) ), GF( 5 ) ) ), m -> m.dimension ) ); end;;
OC_Series := function( U ) local L; L := UpperCentralSeriesOfGroup( U ); return First( L, X -> Size( X ) > Size( Center( U ) ) and IsSubset( X, Center( U ) ) and Size( X ) = Minimum( List( Filtered( L, Y -> Size( Y ) > Size( Center( U ) ) ), Size ) ) ); end;;

DirectProductOfMatrices := function( l ) local n, m, k, x; n := Sum( l, Length ); m := NullMat( n, n, GF( 5 ) ); k := 0; for x in l do m{[ k+1 .. k+Length( x ) ]}{[ k+1 .. k+Length( x ) ]} := x; k := k+Length( x ); od; return ImmutableMatrix( GF( 5 ), m ); end;

# Proposition 16F: class 3 (order 5^4, natural type) fails (N8), and without it Z(S) is characteristic in S and in the classes 1 and 2
if "F" in PARTS then for id in [ "7.22389.0100100000", "7.22389.0100100100", "7.22389.0100100200", "7.22389.0100100300", "7.22389.0100100400" ] do x := OC_Start( id ); S := x.S; ZS := Center( S );
  OC( "the sets are {3} and {1,3}", x.n.sets7 = [ [ 1, 3 ], [ 3 ] ] ); OC( "E_3 has natural type, order 5^4, N_S(E_3) lies in E_2 only, and E_2 is excluded by (N2)", x.n.info[3].natural and Size( x.L[3] ) = 5^4 and x.n.info[3].into = [ 2 ] and x.n.conf[3] = 2 );
  OC( "there is no torus for E_3 in Aut(S)", TT_Test( S, x.a, x.L[3] ).ok = false );
  OC( "Z(S) has order 5 and is the intersection of Z(E) and Phi(E) for E = E_1, E_2", Size( ZS ) = 5 and ForAll( [ 1, 2 ], i -> Intersection( Center( x.L[i] ), FrattiniSubgroup( x.L[i] ) ) = ZS ) ); od; fi;

# Proposition 16G: the assumptions of Lemma 16G
if "G" in PARTS then for y in [ [ "7.22389.1000000000", 3 ], [ "7.22394.100000000", 2 ], [ "7.22423.1000000000", 2 ] ] do x := OC_Start( y[1] ); S := x.S; Q := x.L[1]; E0 := x.L[y[2]]; I := x.n.info[y[2]];
  OC( "Q = E_1 has order 5^7 and is characteristic in S", Size( Q ) = 5^7 and OC_Char( x.a, Q ) ); OC( "E is elementary abelian of order 5^5 and natural type, N_S(E) has order 5^6 and lies in Q", IsElementaryAbelian( E0 ) and Size( E0 ) = 5^5 and I.natural and Size( I.N ) = 5^6 and IsSubset( Q, I.N ) );
  OC( "|Z(Q)| = 5^4, Z(Q) <= E, Q/Z(Q) is not abelian of order 5^3, |[Z_2(Q),Q]| = 5^2", Size( Center( Q ) ) = 5^4 and IsSubset( E0, Center( Q ) ) and not IsAbelian( Q/Center( Q ) ) and Size( CommutatorSubgroup( OC_Series( Q ), Q ) ) = 25 );
  OC( "the other candidates of order at least 5^6 (class 2 of the first group)", Filtered( x.left, i -> Size( x.L[i] ) >= 5^6 ) = [ 1 .. y[2]-1 ] );
  if y[2] = 3 then OC( "class 2: Aut(E) has composition factors of dimension 1, 1, 1, 2 on E/Phi(E), and T has the blocks 4 and 1", OC_Factors( x.L[2] ) = [ 1, 1, 1, 2 ] and x.n.info[2].VT = [ 4, 1 ] ); fi; od; fi;

# Proposition 16H: 6.. the group N = E_1 n E_2 n E_3 is normal in F
if "H" in PARTS then for id in [ "7.13414.010020000", "7.13414.200010000" ] do x := OC_Start( id ); S := x.S; L := x.L; I := x.n.info;
  OC( "classes 1-3: order 5^7; classes 4-8: extraspecial of order 5^5 with |T| = 25", x.left = [ 1 .. 8 ] and ForAll( [ 1 .. 3 ], i -> Size( L[i] ) = 5^7 ) and ForAll( [ 4 .. 8 ], i -> Size( L[i] ) = 5^5 and Size( Center( L[i] ) ) = 5 and DerivedSubgroup( L[i] ) = Center( L[i] ) and I[i].idx = 25 ) );
  OC( "classes 4-8: no candidate contains a conjugate of N_S(E)", ForAll( [ 4 .. 8 ], i -> I[i].into = [] ) );
  for i in [ 4 .. 8 ] do E0 := L[i]; mp := ModuloPcgs( E0, FrattiniSubgroup( E0 ) ); T := Filtered( RightTransversal( I[i].N, E0 ), t -> not t in E0 ); m := List( T, t -> List( mp, u -> ExponentsOfPcElement( mp, u^t )*Z(5)^0 )-IdentityMat( 4, GF(5) ) );
    OC( Concatenation( "class ", String( i ), ": all elements of T have two blocks of size 2 with the same fixed vectors, and there is no torus in Aut(S)" ), Length( m ) = 24 and ForAll( m, y -> RankMat( y ) = 2 ) and Length( Set( m, y -> TriangulizedNullspaceMat( y ) ) ) = 1 and TT_Test( S, x.a, E0 ).ok = false ); od;
  N := Intersection( L[1], L[2], L[3] ); OC( "N is elementary abelian of order 5^6, C_S(N) = N, N is characteristic in S", Size( N ) = 5^6 and IsElementaryAbelian( N ) and Centralizer( S, N ) = N and OC_Char( x.a, N ) );
  OC( "S has rank 3, E_i/Phi(E_i) has rank 3, Aut(E_i) has composition factors of dimension 1 and 2 on it, T has the blocks 2 and 1", RankPGroup( S ) = 3 and ForAll( [ 1 .. 3 ], i -> RankPGroup( L[i] ) = 3 and OC_Factors( L[i] ) = [ 1, 2 ] and I[i].VT = [ 2, 1 ] ) );
  # all involutions of Aut(S) that normalize E_i, centralize S/E_i, and act on V = E_i/Phi(E_i) with a (-1)-eigenspace of dimension 2 that contains [V,T]
  reps := TT_Reps( S, x.a, [ 2 ] ).reps; k := 0; ok := true; for r in reps do for i in [ 1 .. 3 ] do E0 := L[i]; PE := FrattiniSubgroup( E0 ); if ForAny( GeneratorsOfGroup( E0 ), u -> not ImagesRepresentative( r.al, u ) in E0 ) or ForAny( GeneratorsOfGroup( S ), u -> not u^-1*ImagesRepresentative( r.al, u ) in E0 ) then continue; fi;
      D := ClosureGroup( PE, List( GeneratorsOfGroup( E0 ), u -> u^-1*ImagesRepresentative( r.al, u ) ) ); if Index( D, PE ) <> 25 or not IsSubset( D, CommutatorSubgroup( S, E0 ) ) then continue; fi; k := k+1; if D <> N then ok := false; fi; od; od;
  OC( Concatenation( "for the ", String( k ), " pairs of an involution z (up to conjugacy) and a group E_i as in the proof: [E_i,z]Phi(E_i) = N" ), ok and k > 0 ); od; fi;

# Proposition 16I: 7.4145.031200000 is a Sylow subgroup of 5^4:CSp_4(5)
if "I" in PARTS then x := OC_Start( "7.4145.031200000" ); S := x.S; OC( "the only set is {1,2}, and E_1, E_2 have order 5^7", x.n.sets7 = [ [ 1, 2 ] ] and Size( x.L[1] ) = 5^7 and Size( x.L[2] ) = 5^7 );
  # Sp_4(5) for the form with the matrix antidiag( 1, 1, -1, -1 ), acting on row vectors; the upper triangular subgroup U; V.U as a group of 5 x 5 matrices
  F := GF( 5 ); o := One( F ); J := NullMat( 4, 4, F ); J[1][4] := o; J[2][3] := o; J[3][2] := -o; J[4][1] := -o; e := function( l ) local m, t; m := IdentityMat( 4, F ); for t in l do m[t[1]][t[2]] := t[3]*o; od; return m; end;
  g := [ e( [ [ 1, 2, 1 ], [ 3, 4, -1 ] ] ), e( [ [ 2, 3, 1 ] ] ), e( [ [ 1, 3, 1 ], [ 2, 4, 1 ] ] ), e( [ [ 1, 4, 1 ] ] ) ]; OC( "the generators of U are in Sp_4(5)", ForAll( g, m -> m*J*TransposedMat( m ) = J ) );
  aff := function( m, v ) local M; M := IdentityMat( 5, F ); M{[ 1 .. 4 ]}{[ 1 .. 4 ]} := m; M[5]{[ 1 .. 4 ]} := v; return ImmutableMatrix( F, M ); end; id := IdentityMat( 4, F ); G := Group( Concatenation( List( g, m -> aff( m, 0*id[1] ) ), List( id, v -> aff( id, v ) ) ) );
  OC( "|V.U| = 5^8", Size( G ) = 5^8 ); h := IsomorphismPcGroup( G ); P := Image( h ); img := l -> Subgroup( P, List( l, m -> Image( h, m ) ) ); V := List( id, v -> aff( id, v ) ); A := img( V );
  # the unipotent radicals of the stabilizers of the isotropic line <e_4> and of the isotropic plane <e_3,e_4>
  R1 := img( Concatenation( V, List( [ g[1], g[3], g[4] ], m -> aff( m, 0*id[1] ) ) ) ); R2 := img( Concatenation( V, List( [ g[2], g[3], g[4] ], m -> aff( m, 0*id[1] ) ) ) ); OC( "both groups V O_5(P_i) have order 5^7 and are normal", Size( R1 ) = 5^7 and Size( R2 ) = 5^7 and IsNormal( P, R1 ) and IsNormal( P, R2 ) );
  # an isomorphism from P = V.U to S.  Let H = C_4^3 be a Hall 5'-subgroup of Aut(S).  P is generated by eigenelements of the torus of CSp_4(5) for three different weights, so their images can be chosen as eigenelements of H:
  # only the 6*64 maps to powers of the three eigenelements of H outside Phi(S) have to be tried.
  hdl := FS_AutHandle( S ); H := SylowSubgroup( hdl.model, 2 ); OC( "Aut(S) has the order 2^6 5^11, and its Hall 5'-subgroups are isomorphic to C_4^3", Size( hdl.model ) = 2^6*5^11 and IsAbelian( H ) and AbelianInvariants( H ) = [ 4, 4, 4 ] );
  gH := List( MinimalGeneratingSet( H ), u -> hdl.from( u ) ); mp := ModuloPcgs( S, FrattiniSubgroup( S ) ); ms := List( gH, a -> List( mp, u -> ExponentsOfPcElement( mp, ImagesRepresentative( a, u ) )*o ) );
  ev := []; for v in NormedRowVectors( F^Length( mp ) ) do w := List( ms, m -> First( [ 1 .. 4 ], c -> v*m = c*v ) ); if not fail in w then Add( ev, [ v, w ] ); fi; od;
  OC( "H has three eigenvectors on S/Phi(S), with different weights", Length( ev ) = 3 and Length( Set( ev, u -> u[2] ) ) = 3 );
  # u -> ( product of ( u^(a^i) )^( w^-i ) )^(1/4) for the generators a of H and the weight w: every step improves an eigenelement by one layer of S
  eig := function( u, w ) local n, k, i, y, c; for n in [ 1 .. 12 ] do for k in [ 1 .. Length( gH ) ] do y := One( S ); c := u; for i in [ 0 .. 3 ] do y := y*c^( ( 1/w[k]^i ) mod 5 ); c := ImagesRepresentative( gH[k], c ); od; u := y^4; od; od; return u; end;
  el := List( ev, u -> eig( PcElementByExponents( mp, List( u[1], IntFFE ) ), u[2] ) ); OC( "the three eigenelements generate S", Size( Subgroup( S, el ) ) = 5^8 and ForAll( [ 1 .. 3 ], j -> ForAll( [ 1 .. Length( gH ) ], k -> ImagesRepresentative( gH[k], el[j] ) = el[j]^ev[j][2][k] ) ) );
  # V/[V,U] is generated by e_1 (row vectors; U is upper triangular)
  gP := List( [ aff( g[1], 0*id[1] ), aff( g[2], 0*id[1] ), V[1] ], m -> Image( h, m ) ); OC( "the three eigenelements of the torus generate V.U", Size( Subgroup( P, gP ) ) = 5^8 );
  f := []; for s in SymmetricGroup( 3 ) do for tup in Tuples( [ 1 .. 4 ], 3 ) do k := GroupHomomorphismByImages( P, S, gP, List( [ 1 .. 3 ], j -> el[j^s]^tup[j] ) ); if k <> fail then Add( f, k ); fi; od; od;
  Print( "#   maps of the generators that extend to homomorphisms: ", Length( f ), "\n" ); OC( "S is isomorphic to V.U", Length( f ) > 0 and IsBijective( f[1] ) ); f := f[1];
  OC( "E_1 = V O_5(P_1) for the stabilizer P_1 of an isotropic plane, E_2 = V O_5(P_2) for the stabilizer P_2 of a point", Image( f, R2 ) = x.L[1] and Image( f, R1 ) = x.L[2] );
  # the group induced by Aut(E) on the composition factors of E/Phi(E): |Aut(E)/O_5(Aut(E))|, and its subgroup generated by the elements of order 5
  for i in [ 1, 2 ] do E0 := x.L[i]; b := AutomorphismGroupPGroup( E0 ); mp := ModuloPcgs( E0, FrattiniSubgroup( E0 ) ); ms := List( Concatenation( b.glAutos, b.agAutos ), a -> ImmutableMatrix( F, List( mp, u -> ExponentsOfPcElement( mp, ImagesRepresentative( a, u ) )*o ) ) );
    M := GModuleByMats( ms, F ); cs := MTX.CompositionFactors( M ); M := Group( List( [ 1 .. Length( ms ) ], j -> DirectProductOfMatrices( List( cs, c -> c.generators[j] ) ) ) ); D := DerivedSubgroup( M ); D := DerivedSubgroup( D );
    Print( "#   E_", i, ": |Aut(E)| = ", Collected( Factors( b.size ) ), ", composition factors of E/Phi(E) ", List( cs, c -> c.dimension ), ", |Aut(E)/O_5(Aut(E))| = ", Size( M ), "\n" );
    OC( Concatenation( "O^{5'}( Aut(E_", String( i ), ")/O_5(Aut(E_", String( i ), ")) ) is SL_2(5)" ), Size( D ) = 120 and IsPerfectGroup( D ) and Size( Center( D ) ) = 2 and Size( M ) mod 25 <> 0 ); od; fi;
Print( "RESULT parts ", PARTS, ": checks ", OC_n, ", failures ", OC_bad, "; time ", Runtime(), " ms\n" ); QUIT;
