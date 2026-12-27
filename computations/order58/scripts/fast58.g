#############################################################################
##
##  fast58.g    Faster versions of five steps of Stage 1a and Stage 1b for the groups of order 5^8, with the same decisions.
##
##  The drivers read this file unless FAST58 := false is set.  Read it after tests58.g; in Stage 1b after ../../order57/scripts/stage1b.g (which reads reduce.g and tests5.g again) and before
##  FS76_Cheap := FS58_Cheap.
##
##  (1) Aut(E) for |Phi(E)| = 5 is written down (autpgrp needs an orbit of |GL_6(5)|/|CSp_6(5)| = 6052750000 subspaces for E = 5^(1+6));
##  (2) FS57_ClosureInfo works with the composition factors of E/Phi(E) under Aut(E);
##  (3) the look-up in the table of GL_r(5) needs only one unit for each coset of C_M(t);
##  (4) (R3) begins with the short list of characteristic subgroups of S, and Omega_1(S) comes from the conjugacy classes of S;
##  (5) the radical tests of Stage 1b use the composition factors, too, instead of PCore.
##
#############################################################################
##
##  (1) Aut(E) for a p-group E (p odd) with |Phi(E)| = p, written down without an orbit computation
##
##  Phi(E) = <z> is central, V = E/Phi(E) = F_p^r.  [x,y] = z^f(x,y) defines an alternating form f on V, and x^p = z^q(x) a linear form q on V
##  (p is odd and the class of E is at most 2).  If g in GL(V) satisfies f(xg,yg) = c f(x,y) and q(xg) = c q(x) for some c in F_p^*, then any lifts to E of the
##  images of a basis of V satisfy the defining relations of E with z^c in the place of z; so g is induced by an automorphism of E with z -> z^c.  Conversely the
##  image M of Aut(E) in GL(V) consists of such g.  The kernel of Aut(E) -> M is Hom( V, <z> ), of order p^r.  Hence |Aut(E)| = p^r |M|.
##  Let R be the radical of f, V = V0 + R, dim V0 = 2k, dim R = s, and U the unipotent radical written below.
##   (A) q = 0:            M = Hom( V0, R ) : ( CSp(V0) x GL(R) );
##   (B) q(R) <> 0:        V0 in ker q, r0 in R with q(r0) = 1, R1 = R meet ker q:  M = Hom( V0 + <r0>, R1 ) : ( CSp(V0) x GL(R1) ), a similitude with the multiplier c maps r0 to c r0;
##   (C) q <> 0, q(R) = 0: q(v) = f(v,w) for one w in V0; M = Hom( V0, R ) : ( Stab_CSp(V0)(w) x GL(R) ), Stab(w) = p^(1+(2k-2)) : CSp( 2k-2, p ).
##
##  FS58_AutRecPhi( E ): the record rec( glAutos, glOrder, agAutos, agOrder, one, group, size ) as from AutomorphismGroupPGroup( E, "Over" ), or fail if p = 2 or |Phi(E)| <> p.
##  agAutos is a polycyclic sequence of the normal p-subgroup U.Hom( V, <z> ), glAutos generates a complement (the Levi factor) modulo it.
##
FS58_AutRecPhi := function( E0 )
  local p, F, Phi, z, pcV, r, dlog, f, q, val, rad, r0, R1, V0, C, e, h, w, k, s, bas, Bi, gens, ag, mat, one, add, i, j, u, v, G, spg, sympl, wF, glo, pc, hom, nn, d, x;
  p := PrimePGroup( E0 ); Phi := FrattiniSubgroup( E0 ); if p = 2 or p = fail or Size( Phi ) <> p then return fail; fi;
  F := GF( p ); wF := Z( p ); z := First( GeneratorsOfGroup( Phi ), x -> not IsOne( x ) ); pcV := ModuloPcgs( E0, Phi ); r := Length( pcV );
  dlog := function( x ) local i, y; y := One( E0 ); for i in [ 0 .. p-1 ] do if y = x then return i*One( F ); fi; y := y*z; od; Error( "not in Phi(E)" ); end;
  f := List( pcV, x -> List( pcV, y -> dlog( Comm( x, y ) ) ) ); q := List( pcV, x -> dlog( x^p ) );
  val := function( u, v ) return ( u*f )*v; end;
  # a symplectic basis e_1, h_1, e_2, h_2, .. (f(e_i,h_i) = 1) of the span of L for the form fm; the first vector is first, if it is not fail
  sympl := function( L, fm, first ) local res, e, h, c, ev; ev := function( u, v ) return ( u*fm )*v; end; res := []; L := ShallowCopy( L );
    while Length( L ) > 0 do if first <> fail then e := first; first := fail; else e := L[1]; fi; h := First( L, u -> not IsZero( ev( e, u ) ) ); h := h/ev( e, h ); Append( res, [ e, h ] );
      L := List( L, u -> u-ev( u, h )*e+ev( u, e )*h ); L := Filtered( L, u -> not IsZero( u ) ); if Length( L ) > 0 then L := ShallowCopy( BaseMat( L ) ); fi; od; return res; end;
  one := IdentityMat( r, F ); if IsZero( f ) then rad := one; else rad := NullspaceMat( f ); fi; r0 := First( rad, v -> not IsZero( v*q ) );
  if Length( rad ) = r then V0 := []; elif Length( rad ) = 0 then V0 := one; else V0 := BaseSteinitzVectors( one, rad ).factorspace; fi;
  R1 := rad; w := fail;
  if r0 <> fail then r0 := r0/( r0*q ); V0 := List( V0, v -> v-( v*q )*r0 ); R1 := List( rad, v -> v-( v*q )*r0 ); R1 := Filtered( R1, v -> not IsZero( v ) ); if Length( R1 ) > 0 then R1 := BaseMat( R1 ); fi;
  elif not IsZero( q ) then w := SolutionMat( TransposedMat( List( V0, u -> List( V0, v -> val( u, v ) ) ) ), List( V0, v -> v*q ) )*V0; fi;
  k := Length( V0 )/2; s := Length( R1 ); if k > 0 then V0 := sympl( V0, f, w ); fi;
  bas := ShallowCopy( V0 ); if r0 <> fail then Add( bas, r0 ); fi; nn := Length( bas ); Append( bas, R1 ); if Length( bas ) <> r then Error( "basis" ); fi; Bi := bas^-1;
  # matrices are written with respect to bas; an entry [ m, c ] of gens or ag: the matrix and the multiplier
  gens := []; ag := []; add := function( L, ch, c ) local m, x; m := MutableCopyMat( one ); for x in ch do m[x[1]][x[2]] := x[3]; od; Add( L, [ m, c ] ); end;
  # generators of Sp( 2l, p ) for the form with e_i, h_i, on the basis vectors with the numbers off+1 .. off+2l
  spg := function( l, off ) local Sg, T, g, m, fm; if l = 0 then return; fi; Sg := Sp( 2*l, p ); fm := InvariantBilinearForm( Sg ).matrix; T := sympl( IdentityMat( 2*l, F ), fm, fail );
    for g in GeneratorsOfGroup( Sg ) do m := MutableCopyMat( one ); m{[ off+1 .. off+2*l ]}{[ off+1 .. off+2*l ]} := T*g*T^-1; Add( gens, [ m, One( F ) ] ); od; end;
  if w = fail then spg( k, 0 ); add( gens, Concatenation( List( [ 1 .. k ], i -> [ 2*i-1, 2*i-1, wF ] ), List( Filtered( [ 1 ], i -> r0 <> fail ), i -> [ nn, nn, wF ] ) ), wF ); glo := ( p-1 )*Size( Sp( Maximum( 2, 2*k ), p ) )^SignInt( k );
  else spg( k-1, 2 ); add( gens, Concatenation( [ [ 2, 2, wF ] ], List( [ 2 .. k ], i -> [ 2*i-1, 2*i-1, wF ] ) ), wF ); glo := ( p-1 )*Size( Sp( Maximum( 2, 2*k-2 ), p ) )^SignInt( k-1 ); fi;
  if s > 0 then glo := glo*Size( GL( s, p ) ); for x in GeneratorsOfGroup( GL( s, p ) ) do mat := MutableCopyMat( one ); mat{[ nn+1 .. r ]}{[ nn+1 .. r ]} := x; Add( gens, [ mat, One( F ) ] ); od; fi;
  if w <> fail then
    for i in [ 3 .. 2*k ] do u := bas[i]; add( ag, Concatenation( [ [ 2, i, One( F ) ] ], List( [ 3 .. 2*k ], j -> [ j, 1, -val( bas[j], u ) ] ) ), One( F ) ); od; add( ag, [ [ 2, 1, One( F ) ] ], One( F ) ); fi;
  for i in [ 1 .. nn ] do for j in [ nn+1 .. r ] do add( ag, [ [ i, j, One( F ) ] ], One( F ) ); od; od;
  pc := Pcgs( E0 );
  hom := function( im, c ) local ima; # the automorphism pcV[i] -> im[i], z -> z^c
    ima := function( g ) local a, t; a := ExponentsOfPcElement( pcV, g ); t := Product( [ 1 .. r ], i -> pcV[i]^a[i] )^-1*g; return Product( [ 1 .. r ], i -> im[i]^a[i] )*t^c; end;
    d := GroupHomomorphismByImagesNC( E0, E0, AsList( pc ), List( pc, ima ) ); SetIsBijective( d, true ); return d; end;
  mat := function( x ) local m; m := Bi*x[1]*bas; return hom( List( m, l -> Product( [ 1 .. r ], j -> pcV[j]^IntFFE( l[j] ) ) ), IntFFE( x[2] ) ); end;
  G := rec( glAutos := List( gens, mat ), glOrder := glo, agAutos := List( ag, mat ), one := IdentityMapping( E0 ), group := E0 );
  for i in [ 1 .. r ] do u := ShallowCopy( AsList( pcV ) ); u[i] := u[i]*z; Add( G.agAutos, hom( u, 1 ) ); od;
  G.agOrder := List( G.agAutos, x -> p ); G.size := glo*p^Length( G.agAutos ); G.mats := List( Concatenation( gens, ag ), x -> Bi*x[1]*bas ); return G;
end;;
# the use: the record is stored in E before FS76_FullTest asks for it
if not IsBound( FS58_FullTest ) or not IsIdenticalObj( FS76_FullTest, FS58_FullTest ) then FS58_FullTest0 := FS76_FullTest; fi;
FS58_FullTest := function( S, E0, pre )
  if not pre.elab and Size( pre.Phi ) = 5 and not HasFSAutRec( E0 ) then SetFSAutRec( E0, FS58_AutRecPhi( E0 ) ); fi;
  return FS58_FullTest0( S, E0, pre ); end;;
FS76_FullTest := FS58_FullTest;;
#############################################################################
##
##  (2) FS57_ClosureInfo (../../order57/scripts/tests5.g) with the action of M on the composition factors of V = E/Phi(E)
##
##  M = <mats> <= GL(V) acts on the direct sum of the composition factors of V with the kernel O_5(M) (a normal 5-subgroup acts trivially on every simple
##  module in characteristic 5, and the kernel is a 5-group), so its image there is Mbar = M/O_5(M).  A closure K = <T^K> of T = <tbar> in Mbar acts trivially on
##  every factor on which T acts trivially.  So K acts faithfully on the sum V1 of the factors with a non-trivial action of T, and K is a closure of T in the image
##  M1 of M in GL(V1); conversely the subgroup <T^Mbar> of Mbar is mapped isomorphically into M1, so every closure of T in M1 comes from one closure in Mbar.
##  The elements of K have on V the characteristic polynomial on V1 times (x-1)^( dim V - dim V1 ).  The classes under the normalizers of T correspond, too.
##  So the record of FS57_ClosureInfo is taken from M1 <= GL(V1): without PCore and the factor group, with fewer points (624 instead of 15,624 for the factors
##  4 + 2 with T trivial on the second) and with the table of GL(V1) if the table of GL(V) has no row for t.  For
##  large Mbar the old way through the table of GL(V) comes first, as before.
##
# the function m -> list of the matrices of m on the composition factors of the module of <mats>, for m in the group <mats>
FS58_FactorMap := function( mats )
  local F, bs, B, Bi, pos, x, b;
  F := FS76_F; bs := Concatenation( [ [] ], Filtered( MTX.BasesCompositionSeries( GModuleByMats( mats, F ) ), b -> Length( b ) > 0 ) ); B := [];
  for b in bs do for x in b do if RankMat( Concatenation( B, [ x ] ) ) > Length( B ) then Add( B, x ); fi; od; od;
  Bi := B^-1; pos := List( [ 2 .. Length( bs ) ], i -> [ Length( bs[i-1] )+1 .. Length( bs[i] ) ] );
  return function( m ) local c; c := B*m*Bi; return List( pos, p -> c{p}{p} ); end;
end;;
# has the table of GL_r(5) a row with closures for the Jordan type of t (see FS57_TableClosuresInM)?
FS58_HasRow := function( t ) local jt, r; r := Length( t ); jt := SortedList( FS76_JordanBlocks( t ) ); return IsBound( FS76_GLTables[r] ) and ForAny( FS76_GLTables[r], x -> IsBound( x.closures ) and SortedList( x.jordan ) = jt ); end;;
FS57_ClosureInfo := function( mats, tm )
  local F, r, one, none, act, fa, J, sum, ms, t1, r1, one1, a, G, info, b, Tb, cls, hom, allowed, min2, K, Q, o, z, pol, x;
  F := FS76_F; r := Length( tm ); one := IdentityMat( r, F ); none := rec( nclosures := 0, min2 := 1, allowed := [] );
  mats := Filtered( mats, m -> m <> one ); if Length( mats ) = 0 then return none; fi;
  # permutations on the orbits of the standard basis vectors
  act := function( L, t ) local orb, perm; orb := Set( Concatenation( Orbits( Group( Concatenation( L, [ t ] ) ), List( t^0, v -> ImmutableVector( F, v ) ), OnRight ) ) );
    perm := m -> PermList( List( orb, v -> PositionSorted( orb, v*m ) ) ); return rec( orb := orb, gens := List( L, perm ), t := perm( t ) ); end;
  b := FS58_FactorMap( mats ); fa := [ List( mats, b ), b( tm ) ]; J := Filtered( [ 1 .. Length( fa[2] ) ], k -> not IsOne( fa[2][k] ) ); if Length( J ) = 0 then return none; fi;
  # the matrices on V1
  sum := function( bl ) local d, k, n, i; n := Sum( J, k -> Length( bl[k] ) ); d := NullMat( n, n, F ); i := 0; for k in J do d{[ i+1 .. i+Length( bl[k] ) ]}{[ i+1 .. i+Length( bl[k] ) ]} := bl[k]; i := i+Length( bl[k] ); od; return ImmutableMatrix( F, d ); end;
  t1 := sum( fa[2] ); r1 := Length( t1 ); one1 := t1^0; ms := Filtered( DuplicateFreeList( List( fa[1], sum ) ), m -> m <> one1 );
  x := X( F, 1 ); pol := ( x-1 )^( r-r1 );
  a := act( ms, t1 ); G := Group( a.gens, () ); if not a.t in G then Error( "the image of T is not in the image of Aut(E)" ); fi; Tb := Subgroup( G, [ a.t ] );
  if r1 < r and Size( G ) <= FS57_ClosureInfoBound and FS58_HasRow( tm ) and Size( Group( List( fa[1], l -> DirectSumMat( l ) ) ) ) > FS57_ClosureInfoBound then info := true; else info := Size( G ) > FS57_ClosureInfoBound; fi;
  if info then # Mbar is large: the closures from the table of GL(V), or of GL(V1) if there is none
    if FS58_HasRow( tm ) then b := act( mats, tm ); info := FS57_ClosureInfoByTable( Group( b.gens, () ), b.orb, tm, GModuleByMats( mats, F ) ); if info <> fail then return info; fi; fi;
    if r1 < r and FS58_HasRow( t1 ) then info := FS57_ClosureInfoByTable( Group( a.gens, () ), a.orb, t1, GModuleByMats( ms, F ) ); if info <> fail then info.allowed := Set( info.allowed, y -> [ y[1], y[2]*pol ] ); return info; fi; fi;
    if Size( G )/Size( Normalizer( G, Tb ) ) > FS57_ConjugatesBound then return fail; fi;
  fi;
  cls := Filtered( FS57_ClosuresInGroup( G, 5, Tb ), K -> Size( K ) > 5 ); hom := GroupHomomorphismByImagesNC( G, Group( ms ), a.gens, ms ); allowed := []; min2 := 0;
  for K in cls do Q := SylowSubgroup( Normalizer( K, Tb ), 2 ); if min2 = 0 or Size( Q ) < min2 then min2 := Size( Q ); fi; if Size( Q ) = 1 then continue; fi;
    o := Maximum( List( Elements( Q ), Order ) ); for z in Elements( Q ) do if Order( z ) = o then AddSet( allowed, [ o, CharacteristicPolynomial( F, F, ImagesRepresentative( hom, z ), 1 )*pol ] ); fi; od; od;
  if min2 = 0 then min2 := 1; fi; return rec( nclosures := Length( cls ), min2 := min2, allowed := allowed );
end;;
#############################################################################
##
##  (3) FS57_TableClosuresInM (../../order57/scripts/tests5.g) with fewer units: for all = false one for each coset of C_M(t)
FS57_TableClosuresInM := function( G, orb, tm, modM, all )
    local F, r, jt, row, g, eqs, i, j, X, basis, d, units, c, K0, gens, subs, inM, res, cinv, coeffs, z, basepos, Gb,
          norm, CM, good, cls, x, y, pos, reps, perm, grp, grps, fb, cen;
    F := FS76_F; r := Length( tm );
    jt := SortedList( FS76_JordanBlocks( tm ) );
    if not IsBound( FS76_GLTables[r] ) then return fail; fi;
    row := First( FS76_GLTables[r], x -> IsBound( x.closures ) and SortedList( x.jordan ) = jt );
    if row = fail then return fail; fi;
    g := FS76_CyclicConjugator( row.Tmats[1], tm );
    if g = fail then return fail; fi;
    # the matrices X with X t = t X
    eqs := [];
    for i in [ 1 .. r ] do for j in [ 1 .. r ] do
        X := NullMat( r, r, F ); X[i][j] := One( F );
        Add( eqs, Concatenation( X * tm - tm * X ) );
    od; od;
    basis := List( NullspaceMat( eqs ), v -> List( [ 1 .. r ], i -> v{[ ( i - 1 ) * r + 1 .. i * r ]} ) );
    d := Length( basis );
    if d > FS57_CommutantBound then return fail; fi;
    # the units modulo scalars (the first non-zero coefficient is 1); for all = false only the first one of each coset of C_M(t) in the order of the
    # coefficients: (K0^g)^(c x) = ((K0^g)^c)^x lies in M for x in C_M(t) if and only if (K0^g)^c does.  The right multiplication with x is linear on the
    # commutant of t, so the cosets are the orbits of matrices of degree d on the normed vectors of coefficients.
    basepos := List( IdentityMat( r, F ), v -> PositionSorted( orb, ImmutableVector( F, v ) ) );
    Gb := Group( GeneratorsOfGroup( G ), () );
    StabChain( Gb, rec( base := basepos, reduced := false ) );
    if all then
        units := [];
        for coeffs in Tuples( Elements( F ), d ) do
            z := First( coeffs, x -> not IsZero( x ) );
            if z = fail or not IsOne( z ) then continue; fi;
            c := Sum( [ 1 .. d ], i -> coeffs[i] * basis[i] );
            if RankMat( c ) = r then Add( units, ImmutableMatrix( F, c ) ); fi;
        od;
    else
        fb := List( basis, Concatenation );
        cen := Centralizer( Gb, PermList( List( orb, v -> PositionSorted( orb, v * tm ) ) ) );
        cen := List( GeneratorsOfGroup( cen ), x -> List( basepos, b -> orb[ b^x ] ) );
        cen := Filtered( Set( cen, x -> ImmutableMatrix( F, List( basis, b -> SolutionMat( fb, Concatenation( b * x ) ) ) ) ), m -> not IsOne( m ) );
        coeffs := NormedRowVectors( F^d );
        if Length( cen ) = 0 then coeffs := Set( coeffs ); else coeffs := Set( OrbitsDomain( Group( cen ), coeffs, OnLines ), Minimum ); fi;
        units := Filtered( List( coeffs, v -> ImmutableMatrix( F, Sum( [ 1 .. d ], i -> v[i] * basis[i] ) ) ), c -> RankMat( c ) = r );
    fi;
    # the submodules of V for M (their invariance is necessary for membership)
    subs := Filtered( MTX.BasesSubmodules( modM ), b -> Length( b ) > 0 and Length( b ) < r );
    # m lies in M iff some element of G maps the positions of the basis
    # vectors to the positions of their images under m
    inM := function( m )
        local b, l, i, p;
        for b in subs do
            if RankMat( Concatenation( b, b * m ) ) > Length( b ) then return false; fi;
        od;
        l := [];
        for i in [ 1 .. r ] do
            p := PositionSorted( orb, m[i] );
            if p > Length( orb ) or orb[p] <> m[i] then return false; fi;
            Add( l, p );
        od;
        return RepresentativeAction( Gb, basepos, l, OnTuples ) <> fail;
    end;
    res := [];
    if all then
        # a matrix modulo scalars: its multiple with the first non-zero entry 1
        norm := function( m ) local e; e := First( Concatenation( m ), x -> not IsZero( x ) ); return ImmutableMatrix( F, e^-1 * m ); end;
        units := List( units, norm );
        CM := Filtered( units, inM );
        perm := m -> PermList( List( orb, v -> PositionSorted( orb, v * m ) ) );
    fi;
    for K0 in row.closures do
        gens := List( Concatenation( [ row.Tmats[1] ], K0 ), m -> g^-1 * m * g );
        if not all then
            for c in units do
                cinv := c^-1;
                if ForAll( gens, m -> inM( cinv * m * c ) ) then
                    Add( res, rec( K0 := K0, t0 := row.Tmats[1], gens := List( gens, m -> cinv * m * c ) ) ); break;
                fi;
            od;
        else
            good := Filtered( units, c -> ForAll( gens, m -> inM( c^-1 * m * c ) ) );
            good := Set( good );
            grps := [];
            while Length( good ) > 0 do
                c := good[1];
                # the conjugates under C_M(t): c x, x in C_M(t)
                SubtractSet( good, Set( CM, x -> norm( c * x ) ) );
                RemoveSet( good, c );
                grp := Group( List( gens, m -> perm( c^-1 * m * c ) ), () );
                if ForAny( grps, y -> y = grp ) then continue; fi;
                Add( grps, grp );
                Add( res, rec( K0 := K0, t0 := row.Tmats[1], gens := List( gens, m -> c^-1 * m * c ) ) );
            od;
        fi;
    od;
    return res;
end;
#############################################################################
##
##  (4) FS58_Cheap (tests58.g) with two changes for (R3): the subgroups of FS76_CharList( S ), with which the longer list FS76_CharListPlus begins, are tried
##  first; and Omega_1(S), the slow part of the longer list (4 to 6 s), is taken from the conjugacy classes of S, which FS76_Candidates has stored: it is
##  generated by the classes of the elements of order 5.
##
FS58_StoreOmega := function( S ) local known, U, c, x;
  known := ComputedOmegas( S ); if IsBound( known[1] ) or not HasConjugacyClasses( S ) then return; fi; U := TrivialSubgroup( S );
  for c in ConjugacyClasses( S ) do x := Representative( c ); if IsOne( x^5 ) and not x in U then U := NormalClosure( S, ClosureGroup( U, x ) ); if Size( U ) = Size( S ) then break; fi; fi; od;
  known[1] := U; end;;
FS58_Cheap := function( S )
  local Z, t, cands, keys, pcgsS, E0, pre, key, g, l1, ch, charS, W, res, r, c;
  Z := Center( S ); if Index( S, Z ) <= 25 then return rec( status := "reject", reason := "|S:Z(S)| <= 5^2", pass := 0 ); fi;
  t := Runtime(); cands := FS76_Candidates( S ); FS58_Timers.cands := FS58_Timers.cands+Runtime()-t; keys := []; l1 := []; pcgsS := Pcgs( S );
  for E0 in cands do
    t := Runtime(); pre := FS76_PreTest( S, E0 ); FS58_Timers.pre := FS58_Timers.pre+Runtime()-t; if pre = fail then continue; fi;
    t := Runtime(); key := FS76_SubgroupKey( pcgsS, E0 ); if key in keys then FS58_Timers.pass1 := FS58_Timers.pass1+Runtime()-t; continue; fi;
    ch := FS58_Pass1( S, E0, pre );
    if ch <> fail then for g in RightTransversal( S, pre.N ) do AddSet( keys, FS76_SubgroupKey( pcgsS, ConjugateSubgroup( E0, g ) ) ); od; Add( l1, rec( E := E0, pre := pre, chars := ch ) ); fi;
    FS58_Timers.pass1 := FS58_Timers.pass1+Runtime()-t; od;
  if l1 = [] then return rec( status := "reject", reason := "no candidate essential subgroup", pass := 1 ); fi;
  t := Runtime(); charS := FS76_CharList( S ); W := First( charS, W -> ForAll( l1, r -> IsSubset( r.E, W ) and W in r.chars ) ); if W = fail then FS58_StoreOmega( S ); charS := FS76_CharListPlus( S, charS ); W := First( charS, W -> ForAll( l1, r -> IsSubset( r.E, W ) and W in r.chars ) ); fi; FS58_Timers.r3 := FS58_Timers.r3+Runtime()-t;
  if W <> fail then return rec( status := "reject", reason := Concatenation( "characteristic subgroup of order ", String( Size( W ) ), " in all candidates" ), pass := 1 ); fi;
  t := Runtime(); res := [];
  for r in l1 do c := FS76_FullTest( S, r.E, r.pre ); if c <> fail then c.chars := r.chars; Add( res, c ); fi; od; FS58_Timers.pass2 := FS58_Timers.pass2+Runtime()-t;
  if res = [] then return rec( status := "reject", reason := "no candidate essential subgroup", pass := 2, n1 := Length( l1 ) ); fi;
  t := Runtime(); W := First( charS, W -> ForAll( res, r -> IsSubset( r.E, W ) and ( W in r.chars or ( not r.elab and FS76_IsCharUnderAut( r.aut, W ) ) ) ) ); FS58_Timers.r32 := FS58_Timers.r32+Runtime()-t;
  if W <> fail then return rec( status := "reject", reason := Concatenation( "characteristic subgroup of order ", String( Size( W ) ), " in all candidates (automorphisms)" ), pass := 2, n1 := Length( l1 ) ); fi;
  return rec( status := "survive", cands := res, pass := 2, n1 := Length( l1 ), inv := [ Size( Z ), NilpotencyClassOfGroup( S ), RankPGroup( S ), Exponent( S ), Size( DerivedSubgroup( S ) ), Size( FrattiniSubgroup( S ) ) ] ); end;;
#############################################################################
##
##  (5) The radical test: with M the image of Aut(E) in GL(V), V = E/Phi(E), and T the image of N_S(E), T meets O_5(M) trivially and N_S(E)/E is faithful on V
##  if and only if N_S(E)/E acts faithfully on the direct sum of the composition factors of V under M, because O_5(M) is the kernel of M on this sum.  Used in
##  FS_RadicalTest of the package (called by ProtoEssentialSubgroups), and in FS76_RadicalTestGL, where Stage 1b has the version of reduce.g with PCore, because
##  ../../order57/scripts/stage1b.g reads reduce.g after stage1a58.g.  (In Stage 1a the sharper version of stage1a58.g stays.)
##
FS58_FaithfulOnFactors := function( mats, ts, n ) local f; f := FS58_FactorMap( mats ); return Size( Group( List( ts, t -> DirectSumMat( f( t ) ) ) ) ) = n; end;;
if not IsBound( FS58_RadicalTest ) then FS58_RadicalTest0 := FS_RadicalTest; fi;
FS58_RadicalTest := function( S, P )
  local d, N;
  if Size( P ) = 1 or PrimePGroup( P ) <> 5 then return FS58_RadicalTest0( S, P ); fi; d := FS_FrattiniActionData( P ); if ForAll( GeneratorsOfGroup( d.M ), IsOne ) then return FS58_RadicalTest0( S, P ); fi;
  N := Normalizer( S, P ); return FS58_FaithfulOnFactors( GeneratorsOfGroup( d.M ), List( GeneratorsOfGroup( N ), n -> d.matrixOf( g -> g^n ) ), Index( N, P ) ); end;;
if IsReadOnlyGlobal( "FS_RadicalTest" ) then MakeReadWriteGlobal( "FS_RadicalTest" ); fi; UnbindGlobal( "FS_RadicalTest" ); BindGlobal( "FS_RadicalTest", FS58_RadicalTest );
if IsBound( FS57_Stage1bOriginal ) then # Stage 1b
  FS76_RadicalTestGL := function( E0, N, Phi, a )
    local pcgsQ, one, mats, M;
    pcgsQ := ModuloPcgs( E0, Phi ); one := IdentityMat( Length( pcgsQ ), FS76_F );
    mats := Filtered( Set( Concatenation( a.glAutos, a.agAutos ), aut -> FS76_FrattiniMatrix( pcgsQ, g -> ImagesRepresentative( aut, g ) ) ), m -> m <> one ); M := Group( mats, one );
    if mats = [] then return [ false, M ]; fi;
    return [ FS58_FaithfulOnFactors( mats, List( GeneratorsOfGroup( N ), n -> FS76_FrattiniMatrix( pcgsQ, g -> g^n ) ), Index( N, E0 ) ), M ];
  end;
fi;
