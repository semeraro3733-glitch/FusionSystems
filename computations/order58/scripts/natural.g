#############################################################################
##
##  natural.g    Rules (N1)-(N10) for the centre of S, for S/Phi(S) and for candidates of natural type; the theory is Section 9 of ../THEORY.md.  Used for the orders 5^8 and 7^7 (p = FS76_P >= 5).
##
##  Notation: S a p-group, F a saturated system on S with O_p(F) = 1 and O^p(F) = F, E an F-essential subgroup, T = N_S(E)/E, V = E/Phi(E), W = Omega_1(Z(E)), k = rank of Z(S).
##  E has *natural type* if |T| = p, T acts on V as a transvection and trivially on the factors L_i(E)/L_{i+1}(E), i >= 2, of the lower exponent-p central series of E.
##  Condition (ext) for E: no other essential subgroup contains a conjugate of N_S(E) under Aut(S).
##
##  (N1) If E has natural type, (ext) holds and |S:E| <= p^(p-2), then there is a normal subgroup C of S with Phi(E) <= C <= E, |E:C| = p^2, N_S(E)/C not abelian, S/C of maximal class and |S : C C_S(C)| <= p
##       ( = 1 if |S:E| <= p^(p-3) ).
##  (N1P) If E has natural type, (ext) holds and |S:E| > p^(p-2), then there is a normal subgroup C of R = N_S(E) with Phi(E) <= C <= E, |E:C| = p^2, R/C not abelian, R = C C_R(C), such that M = N_S(C) satisfies
##       |M:E| = p^i with i >= p-2, and |M : C C_M(C)| <= p ( = 1 if i+1 is not divisible by p-1 ).
##  (N2) If E has natural type and R = N_S(E) acts on R/Phi(R) such that N_S(R)/R has order p with exactly one non-trivial Jordan block, of size 2 or 3, then E and R are not both essential.
##       The same holds (N2b) if the subgroup Y = { e in E : [e,R] <= Phi(E) } of index p^2 is characteristic in R; for example if C in (N1) is abelian.  So such an R does not count in (ext).
##  (N3) Let e(E) be the number of non-trivial Jordan blocks of T on W if |T| = p and all blocks are smaller than p (else e(E) = k), and in the first case let Y(E) = C_{[W,T]}(T), of rank e(E).  Let X be Omega_1(Z(S)) or another
##       subgroup of Omega_1(Z(S)) that is invariant under Aut(S).  Let a be the rank of the product of the groups X n Y(E) for the S-classes of essential subgroups E with (ext) and no block of size p, and b the sum of the
##       numbers min( rank X, e(E) ) for the other S-classes of essential subgroups.  Then a+b >= rank X.  The E for which O^{p'}(Aut_F(E)) centralizes X can be left out in a and b.
##  (N4) If all e(E) are 0 or 1, with T a transvection on W and (ext) for those with e(E) = 1, then (p-1)^k divides |Aut(S)|.
##  (N5) is (N3) for the subgroups X different from Omega_1(Z(S)).  O^{p'}(Aut_F(E)) centralizes X if e(E) = 0, or if X is contained in a characteristic subgroup of E that is centralized by N_S(E).
##  (N6) Let c be the number of trivial composition factors of Aut(S) on S/Phi(S).  Then c is at most the sum of the numbers m(E) for the S-classes of the essential subgroups E which do not satisfy the following condition:
##       |T| = p, T has no Jordan block of size p on V, and (ext).  Here m(E) is the rank of E Phi(S)/Phi(S), or the number of non-trivial Jordan blocks of T on V if this is smaller, |T| = p and no block has size p.
##  (N7) Let X be as in (N3) and c the number of trivial composition factors of Aut(S) on X.  Then c is at most the number b of (N3) for X (the E for which O^{p'}(Aut_F(E)) centralizes X are left out).
##  (N8) If E has natural type and (ext) holds, then Aut(S) contains an element al of order p-1 that normalizes E and acts as the torus of SL_2(p) on E and T; if |T| = p^2 and (ext) holds, there is a similar element of order p^2-1 or (p^2-1)/2 (torus.g).
##  (N9) The same for a characteristic subgroup Q of S in place of S, if N_S(E) <= Q, Q is a candidate, and all other candidates of order at least |N_S(E)| are excluded:  Aut(Q) contains the torus of E.
##  (N10) Let |T| = p, and let all composition factors of Aut(E) on V have dimension 1 or 2, m of them dimension 2.  Then O^{p'}(Out_F(E)) = SL_2(p), and all blocks of T on V have size 1 or 2, with at most m blocks of size 2;
##       for p = 5 there may also be blocks of size 4, and (number of blocks of size 2) + 2 (number of blocks of size 4) <= m.
##  In (N3), (N5), (N6) and (N7) the groups T of order p^2 are treated in the same way as those of order p; they are TI subgroups of O^{p'}(Out_F(E)) = SL_2(p^2) or PSL_2(p^2) for the orders 5^8 and 7^7.
##  The rules are applied to all sets of S-classes that can be the set of the essential subgroups of F; S is rejected if there is no such set.
##
Read( Concatenation( FS76_REPO, "/order58/scripts/torus.g" ) );
FSN_Jordan := function( X, Y, t )      # Jordan block sizes (decreasing) of t on the elementary abelian section X/Y
  local p, mp, n, m, r, a, i, ty; p := FS76_P; mp := ModuloPcgs( X, Y ); n := Length( mp ); if n = 0 then return []; fi;
  m := List( mp, x -> ExponentsOfPcElement( mp, x^t )*Z(p)^0 )-IdentityMat( n, GF( p ) ); r := [ n ]; a := m^0; for i in [ 1 .. n+1 ] do a := a*m; Add( r, RankMat( a ) ); od;
  ty := []; for i in [ 1 .. n ] do Append( ty, ListWithIdenticalEntries( ( r[i]-r[i+1] )-( r[i+1]-r[i+2] ), i ) ); od; return Reversed( ty ); end;
FSN_LowerP := function( E )            # the lower exponent-p central series of E
  local p, L, U, x, y; p := FS76_P; L := [ E ]; U := E; while Size( U ) > 1 do U := ClosureGroup( CommutatorSubgroup( U, E ), List( GeneratorsOfGroup( U ), x -> x^p ) ); Add( L, U ); od; return L; end;
# the case |T| = p^2:  m = dim V/[V,T] - dim C_V(T) + dim C_{[V,T]}(T),  y = C_{[W,T]}(T),  e = rank of y
FSN_InfoSq := function( S, E, r )
  local p, g, mp, id, ms, im, fx, W; p := FS76_P; g := Filtered( GeneratorsOfGroup( r.N ), x -> not x in E ); mp := ModuloPcgs( E, FrattiniSubgroup( E ) ); id := IdentityMat( Length( mp ), GF( p ) );
  if Length( mp ) < p^2 then ms := List( g, t -> List( mp, x -> ExponentsOfPcElement( mp, x^t )*Z(p)^0 )-id ); im := BaseMat( Concatenation( ms ) );
    fx := id; for g in ms do if fx <> [] then fx := SumIntersectionMat( fx, NullspaceMat( g ) )[2]; fi; od;
    if im <> [] then W := 0; if fx <> [] then W := Length( SumIntersectionMat( im, fx )[2] ); fi; r.nov := true; r.m := Minimum( r.m, Length( mp )-Length( im )-Length( fx )+W ); fi; fi;
  g := Filtered( GeneratorsOfGroup( r.N ), x -> not x in E ); W := Omega( Center( E ), p );
  if RankPGroup( W ) < p^2 then r.nop := true; r.y := Intersection( Center( r.N ), Subgroup( S, Concatenation( List( GeneratorsOfGroup( W ), w -> List( g, t -> Comm( w, t ) ) ) ) ) ); r.e := LogInt( Size( r.y ), p ); fi; end;
FSN_Info := function( S, E )
  local p, r, L, k, i, b; p := FS76_P; r := rec( E := E, N := Normalizer( S, E ), k := RankPGroup( Center( S ) ), natural := false, refl := false, nop := false, nov := false ); r.idx := Index( r.N, E ); r.e := r.k; r.VT := []; r.WT := []; r.m := LogInt( Size( ClosureGroup( FrattiniSubgroup( S ), E ) )/Size( FrattiniSubgroup( S ) ), p );
  # |T| = p^2: here T is elementary abelian and a TI subgroup of O^{p'}(Out_F(E)) = SL_2(p^2) or PSL_2(p^2) (for the orders 5^8 and 7^7, see Section 9 of ../THEORY.md); V and W have no free T-summand if their rank is less than p^2
  if r.idx = p^2 and ForAll( GeneratorsOfGroup( r.N ), x -> x^p in E ) then FSN_InfoSq( S, E, r ); return r; fi;
  if r.idx <> p then return r; fi; r.t := First( GeneratorsOfGroup( r.N ), x -> not x in E ); L := FSN_LowerP( E ); r.VT := FSN_Jordan( E, L[2], r.t ); if not ForAny( r.VT, x -> x >= p ) then r.nov := true; r.m := Minimum( r.m, Number( r.VT, x -> x >= 2 ) ); fi;
  b := FSN_Jordan( Omega( Center( E ), p ), TrivialSubgroup( S ), r.t ); r.WT := b;
  if not ForAny( b, x -> x >= p ) then r.nop := true; r.e := Number( b, x -> x >= 2 ); r.refl := r.e = 1 and b[1] = 2;       # r.y = Y(E) = C_{[W,T]}(T), of rank e(E)
    r.y := Intersection( Center( r.N ), Subgroup( S, List( GeneratorsOfGroup( Omega( Center( E ), p ) ), w -> Comm( w, r.t ) ) ) ); fi;
  r.natural := r.VT[1] = 2 and Number( r.VT, x -> x > 1 ) = 1 and ForAll( [ 2 .. Length( L )-1 ], i -> ForAll( FSN_Jordan( L[i], L[i+1], r.t ), x -> x = 1 ) ); return r; end;
# (N1P): the condition of Theorem 13 for |S:E| = p^j with j > p-2:  C is a normal subgroup of R = N_S(E) with Phi(E) <= C <= E, |E:C| = p^2, R/C not abelian and R = C C_R(C) (Proposition 12);  with M = N_S(C) and
# |M:E| = p^i we have i >= p-2, |M : C C_M(C)| <= p, and M = C C_M(C) if i+1 is not divisible by p-1
FSN_HasCBig := function( S, r )
  local p, E, R, PE, hom, Eb, X, y, bas, C, C0, m, tup, M, i, ind; p := FS76_P; E := r.E; R := r.N; PE := FrattiniSubgroup( E ); hom := NaturalHomomorphismByNormalSubgroup( R, PE ); Eb := Image( hom, E ); X := Intersection( Eb, Center( Image( hom ) ) );
  if Index( Eb, X ) <> p then return false; fi; y := Comm( First( GeneratorsOfGroup( Eb ), x -> not x in X ), Image( hom, r.t ) ); if IsOne( y ) or not y in X then return false; fi;
  bas := []; C0 := Subgroup( Eb, [ y ] ); for m in GeneratorsOfGroup( X ) do if not m in C0 then Add( bas, m ); C0 := ClosureGroup( C0, m ); fi; od;
  for tup in IteratorOfTuples( [ 0 .. p-1 ], Length( bas ) ) do C := PreImage( hom, Subgroup( Eb, List( [ 1 .. Length( bas ) ], i -> bas[i]*y^tup[i] ) ) );
    if Size( C )*Size( Centralizer( R, C ) )/Size( Center( C ) ) < Size( R ) then continue; fi; M := Normalizer( S, C ); i := LogInt( Index( M, E ), p ); if i < p-2 then continue; fi;
    ind := Size( M )*Size( Center( C ) )/( Size( C )*Size( Centralizer( M, C ) ) ); if ind = 1 or ( ind = p and ( i+1 ) mod ( p-1 ) = 0 ) then return true; fi; od; return false; end;
# (N1): is there a subgroup C as required?
FSN_HasC := function( S, r )
  local p, E, j, Y, hom, Q, Eb, X, tb, y, m, bas, tup, C, C0, lim; p := FS76_P; E := r.E; j := LogInt( Index( S, E ), p ); if j > p-2 then return FSN_HasCBig( S, r ); fi;
  Y := NormalClosure( S, FrattiniSubgroup( E ) ); if not IsSubset( E, Y ) or Index( E, Y ) < p^2 then return false; fi;
  hom := NaturalHomomorphismByNormalSubgroup( S, Y ); Q := Image( hom ); Eb := Image( hom, E ); tb := Image( hom, r.t );
  if j <= p-3 then X := Intersection( Eb, Center( Q ) ); lim := 1; else X := Intersection( Eb, Centralizer( Q, tb ) ); lim := p; fi;
  if Index( Eb, X ) > p^2 or Index( Eb, X ) = 1 then return false; fi; if Index( Eb, X ) = p^2 then X := [ X ]; else
    y := Comm( First( GeneratorsOfGroup( Eb ), x -> not x in X ), tb ); if IsOne( y ) or not y in X then return false; fi;
    bas := []; C := Subgroup( Q, [ y ] ); for m in GeneratorsOfGroup( X ) do if not m in C then Add( bas, m ); C := ClosureGroup( C, m ); fi; od;
    X := Iterator( Tuples( [ 0 .. p-1 ], Length( bas ) ) ); X := List( X, tup -> Subgroup( Q, List( [ 1 .. Length( bas ) ], i -> bas[i]*y^tup[i] ) ) ); fi;
  for C in X do if not IsNormal( Q, C ) or ForAll( GeneratorsOfGroup( Eb ), x -> Comm( x, tb ) in C ) then continue; fi;      # N_S(E)/C is not abelian (Proposition 12)
    if j >= 1 and NilpotencyClassOfGroup( Q/C ) <> j+1 then continue; fi;
    C0 := PreImage( hom, C ); if Size( C0 )*Size( Centralizer( S, C0 ) )/Size( Center( C0 ) )*lim < Size( S ) then continue; fi; return true; od; return false; end;
# (N2b): is Y = { e in E : [e,t] in Phi(E) } characteristic in R = N_S(E)?  R1 = the representative of the S-class of R among the candidates; its automorphism group is used if it is known.
FSN_N2b := function( S, r, R1 )
  local p, R, PR, PE, Y, mp, m, v, g; p := FS76_P; R := r.N; PR := FrattiniSubgroup( R ); PE := FrattiniSubgroup( r.E ); mp := ModuloPcgs( r.E, PE );
  m := List( mp, x -> ExponentsOfPcElement( mp, x^r.t )*Z(p)^0 )-IdentityMat( Length( mp ), GF( p ) ); Y := PE; for v in NullspaceMat( m ) do Y := ClosureGroup( Y, PcElementByExponents( mp, List( v, IntFFE ) ) ); od;
  if Index( R, Y ) <> p^2 or not IsSubset( Y, PR ) then return false; fi;
  if ForAny( FS76_CharListPlus( R, FS76_CharList( R ) ), Y0 -> IsSubset( Y, Y0 ) and Index( Y, Y0 ) <= Size( PR ) and ClosureGroup( Y0, PR ) = Y ) then return true; fi;
  if HasFSAutRec( R1 ) then g := RepresentativeAction( S, R, R1 ); if g <> fail then return FS76_IsCharUnderAut( FSAutRec( R1 ), Y^g ); fi; fi; return false; end;
# (N10): are the blocks of T on V = E/Phi(E) possible for the composition factors of Aut(E) on V ?  (true, if Aut(E) is not known or if there is a factor of dimension at least 3)
FSN_Blocks := function( r )
  local E, a, mp, F, d, m, n; E := r.E; if r.idx <> FS76_P or not HasFSAutRec( E ) then return true; fi; a := FSAutRec( E ); F := GF( FS76_P ); mp := ModuloPcgs( E, FrattiniSubgroup( E ) ); if Length( mp ) < 3 then return true; fi;
  d := List( MTX.CompositionFactors( GModuleByMats( Concatenation( [ ImmutableMatrix( F, IdentityMat( Length( mp ), F ) ) ], List( Concatenation( a.glAutos, a.agAutos ), f -> ImmutableMatrix( F, List( mp, x -> ExponentsOfPcElement( mp, ImagesRepresentative( f, x ) )*One( F ) ) ) ) ), F ) ), x -> x.dimension );
  if Maximum( d ) > 2 then return true; fi; m := Number( d, x -> x = 2 ); n := List( [ 1 .. Maximum( r.VT ) ], k -> Number( r.VT, x -> x = k ) ); if ForAny( [ 3 .. Length( n ) ], k -> n[k] > 0 and not ( FS76_P = 5 and k = 4 ) ) then return false; fi;
  while Length( n ) < 4 do Add( n, 0 ); od; return n[2]+2*n[4] <= m; end;
# does the S-class of A contain a member that lies in B ?
FSN_Into := function( S, A, B ) return Size( A ) <= Size( B ) and ForAny( RightTransversal( S, Normalizer( S, B ) ), g -> IsSubset( B^g, A ) ); end;
# the subgroups of Z = Omega_1(Z(S)) that are invariant under Aut(S) (a = the record of autpgrp)
FSN_InvSub := function( S, Z, a ) local mp, ms, G, F; mp := Pcgs( Z ); F := GF( FS76_P ); if Length( mp ) = 1 then return [ Z ]; fi;
  ms := List( Concatenation( a.glAutos, a.agAutos ), f -> ImmutableMatrix( F, List( mp, x -> ExponentsOfPcElement( mp, ImagesRepresentative( f, x ) )*One( F ) ) ) ); if ms = [] then ms := [ ImmutableMatrix( F, IdentityMat( Length( mp ), F ) ) ]; fi;
  return List( Filtered( MTX.BasesSubmodules( GModuleByMats( ms, F ) ), b -> Length( b ) > 0 ), b -> Subgroup( Z, List( b, v -> PcElementByExponents( mp, List( v, IntFFE ) ) ) ) ); end;
# the number of trivial composition factors of Aut(S) on the elementary abelian section U/V of S (a = the record of autpgrp)
FSN_Triv := function( S, U, V, a ) local mp, F, id, ms; if Size( U ) = Size( V ) then return 0; fi; mp := ModuloPcgs( U, V ); F := GF( FS76_P ); id := ImmutableMatrix( F, IdentityMat( Length( mp ), F ) );
  ms := Concatenation( [ id ], List( Concatenation( a.glAutos, a.agAutos ), f -> ImmutableMatrix( F, List( mp, x -> ExponentsOfPcElement( mp, ImagesRepresentative( f, x ) )*One( F ) ) ) ) );
  return Number( MTX.CompositionFactors( GModuleByMats( ms, F ) ), m -> m.dimension = 1 and ForAll( m.generators, IsOne ) ); end;
# is the smallest subgroup of E containing X that is invariant under Aut(E) (or: a visible characteristic subgroup) centralized by N_S(E) ?  Then O^{p'}(Aut_F(E)) centralizes X
FSN_Fixed := function( E, N, X ) local a, C, fs, Y, Y1, f; C := Centralizer( Center( E ), N ); if not IsSubset( C, X ) then return false; fi;
  if HasFSAutRec( E ) then a := FSAutRec( E ); fs := Concatenation( a.glAutos, a.agAutos ); Y := X; repeat Y1 := Y; for f in fs do Y := ClosureGroup( Y, List( GeneratorsOfGroup( Y1 ), x -> ImagesRepresentative( f, x ) ) ); od; if not IsSubset( C, Y ) then return false; fi; until Size( Y1 ) = Size( Y ); return true; fi;
  if IsAbelian( E ) and IsElementaryAbelian( E ) then return false; fi; return ForAny( FS76_CharListPlus( E, FS76_CharList( E ) ), Y -> IsSubset( Y, X ) and IsSubset( C, Y ) ); end;
# the pruning; L = representatives of the S-classes of the candidates (with the attribute FSAutRec, if their automorphism groups are known).  Returns rec( left := indices, info := .., reason := fail or a string )
FSN_Reduce := function( S, L )
  local p, I, n, i, l, ext, left, changed, res, k, sub, subs, Z, a, X, ok, all, good, mp, vec, rX, lhs, c, bigQ; p := FS76_P; n := Length( L ); I := List( L, E -> FSN_Info( S, E ) );
  # conf[i] = the index of the class of N_S(E_i), if it is a candidate and (N2) or (N2b) applies; into[i] = the indices of the classes containing a conjugate of N_S(E_i)
  res := rec( info := I, conf := ListWithIdenticalEntries( n, 0 ), reason := fail );
  for i in [ 1 .. n ] do I[i].into := Filtered( [ 1 .. n ], l -> l <> i and Size( L[l] ) >= Size( I[i].N ) and FSN_Into( S, I[i].N, L[l] ) );
    if I[i].natural then l := First( I[i].into, l -> Size( L[l] ) = Size( I[i].N ) ); if l <> fail and ( ( I[l].idx = p and Number( I[l].VT, x -> x > 1 ) = 1 and I[l].VT[1] <= 3 ) or FSN_N2b( S, I[i], L[l] ) ) then res.conf[i] := l; fi; fi; od;
  ext := function( i, left ) return ForAll( I[i].into, l -> not l in left or l = res.conf[i] ); end;
  for i in [ 1 .. n ] do I[i].hasC := not I[i].natural or FSN_HasC( S, I[i] ); od;
  left := Filtered( [ 1 .. n ], i -> FSN_Blocks( I[i] ) ); if left = [] then res.reason := "no candidate left (N10)"; res.left := []; return res; fi; repeat changed := false; for i in ShallowCopy( left ) do if not I[i].hasC and ext( i, left ) then RemoveSet( left, i ); changed := true; fi; od; until not changed; res.left := left;
  if left = [] then res.reason := "no candidate left (N1)"; return res; fi;
  if Length( left ) = 1 and IsNormal( S, L[left[1]] ) then res.reason := "one candidate left, normal in S (N1, R3a)"; return res; fi;
  # the possible sets of S-classes of essential subgroups; for more than 12 classes only the set of all classes is used, with the conditions that are inherited by subsets
  k := RankPGroup( Center( S ) ); Z := Omega( Center( S ), p ); all := Length( left ) > 12; if all then subs := [ left ]; else subs := Filtered( Combinations( left ), x -> x <> [] ); fi;
  # normal subgroups, (N2), (N1), (N3)
  subs := Filtered( subs, sub -> not ( Length( sub ) = 1 and IsNormal( S, L[sub[1]] ) ) ); if not all then subs := Filtered( subs, sub -> ForAll( sub, i -> not res.conf[i] in sub and ( I[i].hasC or not ext( i, sub ) ) ) ); fi;
  if subs = [] then res.reason := "no possible set of essential subgroups (N1, N2)"; return res; fi;
  # lhs( sub, j ) = rank of the product of the groups X n Y(E), E in sub with (ext) and without blocks of size p, plus the sum of the numbers min( rank X, e(E) ) for the other E in sub;  X = X[j], X = Z for j = 0;
  # the E that are known to centralize X (fix) are left out.  It must be at least the rank of X.  (If the condition holds for a set, it holds for every larger set.)
  mp := Pcgs( Z ); vec := U -> List( GeneratorsOfGroup( U ), x -> ExponentsOfPcElement( mp, x )*One( GF( p ) ) ); rX := []; for i in left do I[i].vx := []; if I[i].nop then I[i].vz := vec( Intersection( I[i].y, Z ) ); fi; od;
  lhs := function( sub, j ) local m, s, i, rk; m := []; s := 0; if j = 0 then rk := k; else rk := rX[j]; fi; for i in sub do if I[i].e = 0 or ( j > 0 and I[i].fix[j] ) then continue; fi;
      if I[i].nop and ext( i, sub ) then if j = 0 then Append( m, I[i].vz ); else Append( m, I[i].vx[j] ); fi; else s := s+Minimum( rk, I[i].e ); fi; od; if m <> [] then s := s+RankMat( m ); fi; return s; end;
  good := Filtered( subs, sub -> lhs( sub, 0 ) >= k ); if good = [] then res.reason := Concatenation( "the centre: ", String( Maximum( List( subs, sub -> lhs( sub, 0 ) ) ) ), " < rank ", String( k ), " (N3)" ); return res; fi; subs := good;
  # (N4)
  ok := sub -> ForAll( sub, i -> I[i].e = 0 or ( I[i].refl and ext( i, sub ) ) ); res.n4 := ok( left );
  # (for UT_3(p^2), a group of class 2, AutomorphismGroupPGroup needs too much memory: p = 7, SmallGroup( 7^6, 302 ))
  if FS_IsHeisenbergOverSquareField( S ) then return res; fi;
  a := AutomorphismGroupPGroup( S ); res.aut := a.size; if a.size mod (p-1)^k <> 0 then good := Filtered( subs, sub -> not ok( sub ) ); if good = [] then res.reason := Concatenation( "(p-1)^", String( k ), " does not divide |Aut(S)| (N4)" ); return res; fi; subs := good; fi;
  # (N5): the same condition for every subgroup X of Z which is invariant under Aut(S)
  X := FSN_InvSub( S, Z, a ); rX := List( X, x -> LogInt( Size( x ), p ) );
  for i in left do I[i].fix := List( X, x -> I[i].e = 0 or ( I[i].natural and IsSubset( FrattiniSubgroup( L[i] ), x ) ) or FSN_Fixed( L[i], I[i].N, x ) ); if I[i].nop then I[i].vx := List( X, x -> vec( Intersection( x, I[i].y ) ) ); fi; od;
  good := Filtered( subs, sub -> ForAll( [ 1 .. Length( X ) ], j -> lhs( sub, j ) >= rX[j] ) );
  if good = [] then res.reason := "an Aut(S)-invariant subgroup of the centre is normal in F (N5)"; return res; fi;
  # (N6), (N7)
  subs := good; c := FSN_Triv( S, S, FrattiniSubgroup( S ), a ); if c > 0 then good := Filtered( subs, sub -> c <= Sum( Filtered( sub, i -> not ( I[i].nov and ext( i, sub ) ) ), i -> I[i].m ) ); fi;
  if good = [] then res.reason := "Aut(S) has a trivial composition factor on S/Phi(S) (N6)"; return res; fi;
  subs := good; c := List( X, x -> FSN_Triv( S, x, TrivialSubgroup( S ), a ) ); if Maximum( c ) > 0 then
    good := Filtered( subs, sub -> ForAll( [ 1 .. Length( X ) ], j -> c[j] <= Sum( Filtered( sub, i -> not I[i].fix[j] and not ( I[i].nop and ext( i, sub ) ) ), i -> Minimum( rX[j], I[i].e ) ) ) ); fi;
  if good = [] then res.reason := "Aut(S) has a trivial composition factor on Omega_1(Z(S)) (N7)"; return res; fi;
  # (N8): classes i with (ext) for which Aut(S) does not contain the torus  (sets7 = the sets that are left by the other rules)
  subs := good; res.sets7 := good; for i in left do I[i].tor := true; if ( I[i].natural or I[i].idx = p^2 ) and ForAny( subs, sub -> i in sub and ext( i, sub ) ) then I[i].tor := TT_Test( S, a, L[i] ).ok; fi; od;
  # (N9): bigQ( i, sub ) = the class of Q, if the condition of (N9) holds for the set sub of essential subgroups, else fail
  bigQ := function( i, sub ) local l; l := Filtered( sub, x -> x <> i and x <> res.conf[i] and Size( L[x] ) >= Size( I[i].N ) ); if Length( l ) = 1 and l[1] in I[i].into and IsBound( I[l[1]].char ) and I[l[1]].char then return l[1]; fi; return fail; end;
  if not all then for i in left do if ( I[i].natural or I[i].idx = p^2 ) then for sub in subs do if i in sub and not ext( i, sub ) then for l in Intersection( sub, I[i].into ) do if not IsBound( I[l].char ) then
        I[l].char := IsNormal( S, L[l] ) and ForAll( Concatenation( a.glAutos, a.agAutos ), f -> ForAll( GeneratorsOfGroup( L[l] ), x -> ImagesRepresentative( f, x ) in L[l] ) ); fi; od;
        l := bigQ( i, sub ); if l <> fail then if not IsBound( I[i].torQ ) then I[i].torQ := []; fi; if not IsBound( I[i].torQ[l] ) then I[i].torQ[l] := not HasFSAutRec( L[l] ) or TT_Test( L[l], FSAutRec( L[l] ), L[i] ).ok; fi; fi; fi; od; fi; od;
    subs := Filtered( subs, sub -> ForAll( sub, i -> not IsBound( I[i].torQ ) or ext( i, sub ) or bigQ( i, sub ) = fail or I[i].torQ[bigQ( i, sub )] <> false ) ); if subs = [] then res.reason := "Aut(Q) does not contain the torus of a candidate (N9)"; return res; fi; fi;
  if not all then good := Filtered( subs, sub -> ForAll( sub, i -> I[i].tor <> false or not ext( i, sub ) ) ); if good = [] then res.reason := "Aut(S) does not contain the torus of a candidate (N8)"; return res; fi; res.left := Union( good ); res.sets := good; return res; fi;
  sub := ShallowCopy( left ); repeat changed := false; for i in ShallowCopy( sub ) do if I[i].tor = false and ext( i, sub ) then RemoveSet( sub, i ); changed := true; fi; od; until not changed;
  if Length( sub ) = Length( left ) then return res; fi; if sub = [] then res.reason := "Aut(S) does not contain the torus of a candidate (N8)"; res.left := []; return res; fi; c := FSN_Reduce( S, L{sub} ); res.reason := c.reason; res.left := sub{c.left}; if IsBound( c.sets ) then res.sets := List( c.sets, x -> sub{x} ); fi; return res; end;
# for the records of the candidates returned by the Stage 1a:  the subgroups with their automorphism groups
FSN_Cands := function( cands ) local c; for c in cands do if not c.elab and IsBound( c.aut ) and IsRecord( c.aut ) and not HasFSAutRec( c.E ) then SetFSAutRec( c.E, c.aut ); fi; od; return List( cands, c -> c.E ); end;
