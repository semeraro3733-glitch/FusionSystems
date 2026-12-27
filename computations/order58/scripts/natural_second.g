#############################################################################
##
##  natural_second.g    A second version of natural.g, in which the rules (N8)-(N10) were written independently by one of the helper sessions, with its own proofs, before it had seen the version of natural.g.
##               It is used for comparison only:  check_natural.g with RULES := "natural_second.g".  The numbers in the header below are those of this version; the statements are slightly more general.
##
##  Rules (N1)-(N10) for the centre of S, for S/Phi(S) and for candidates of natural type; the theory is Section 9 of ../THEORY.md.  Used for the orders 5^8 and 7^7 (p = FS76_P >= 5).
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
##  (N8) Suppose that (ext) holds for E.  (a) Let |T| = p, T = <t>, and suppose that all Jordan blocks of t on V have size at most (p+1)/2.  Then there is an automorphism psi of S of order dividing p-1 with psi(E) = E and
##       t^psi = t^(a^-2) modulo E (a a generator of GF(p)^*), such that for V, Omega_1(Z(E)) and every factor U = L_i(E)/L_{i+1}(E), i >= 2, on which t has only blocks of size at most (p+1)/2, psi acts on the top of the
##       blocks of size m, i.e. on ker N^m/( ker N^(m-1) + (ker N^(m+1))N ) with N = t-1 on U, as multiplication by a^(m-1).  (For natural type: a and a^-1 on V/C_V(T) and [V,T], 1 on C_V(T)/[V,T] and on Phi(E).)
##       (b) If |T| = p^2, then N_Aut(S)(E) contains an element that induces on T an automorphism of order (p^2-1)/2; if moreover [V,T,T] = 1, it induces on V/C_V(T) an automorphism of order p^2-1.
##  (N9) Let E be as in (N8), but without (ext), and R = N_S(E).  Then the statement of (N8) holds with Aut(R) in place of Aut(S).  If the essential subgroups of order at least |R| form one S-class { Q }, Q normal in S and
##       invariant under Aut_F(S), and R <= Q, then it holds with Aut(Q) in place of Aut(S).
##  (N10) Let |T| = p, and suppose that all composition factors of Aut(E) on V have dimension at most (p+1)/2 (at most 2 for p = 5).  Then the number of Jordan blocks of size 1 of T on V is at least the number of the
##       composition factors of dimension 1.
##  The rules are applied to all sets of S-classes that can be the set of the essential subgroups of F; S is rejected if there is no such set.
##
FSN_Jordan := function( X, Y, t )      # Jordan block sizes (decreasing) of t on the elementary abelian section X/Y
  local p, mp, n, m, r, a, i, ty; p := FS76_P; mp := ModuloPcgs( X, Y ); n := Length( mp ); if n = 0 then return []; fi;
  m := List( mp, x -> ExponentsOfPcElement( mp, x^t )*Z(p)^0 )-IdentityMat( n, GF( p ) ); r := [ n ]; a := m^0; for i in [ 1 .. n+1 ] do a := a*m; Add( r, RankMat( a ) ); od;
  ty := []; for i in [ 1 .. n ] do Append( ty, ListWithIdenticalEntries( ( r[i]-r[i+1] )-( r[i+1]-r[i+2] ), i ) ); od; return Reversed( ty ); end;
FSN_LowerP := function( E )            # the lower exponent-p central series of E
  local p, L, U, x, y; p := FS76_P; L := [ E ]; U := E; while Size( U ) > 1 do U := ClosureGroup( CommutatorSubgroup( U, E ), List( GeneratorsOfGroup( U ), x -> x^p ) ); Add( L, U ); od; return L; end;
FSN_Info := function( S, E )
  local p, r, L, k, i, b; p := FS76_P; r := rec( E := E, N := Normalizer( S, E ), k := RankPGroup( Center( S ) ), natural := false, refl := false, nop := false, nov := false ); r.idx := Index( r.N, E ); r.e := r.k; r.VT := []; r.WT := []; r.m := LogInt( Size( ClosureGroup( FrattiniSubgroup( S ), E ) )/Size( FrattiniSubgroup( S ) ), p );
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
# generators of the stabilizer of E in Aut(S)  (a = the record of autpgrp for S)
FSN_Stab := function( S, E, a ) local pc, A, act, act1, code; pc := Pcgs( S );
  code := gens -> List( CanonicalPcgs( InducedPcgsByGeneratorsNC( pc, gens ) ), x -> ExponentsOfPcElement( pc, x ) );
  act := function( v, f, info ) return code( List( v, x -> ImagesRepresentative( f, PcElementByExponentsNC( pc, x ) ) ) ); end;
  # the functions of autpgrp work with its own objects for automorphisms;  NICE_STAB = false: no new generators for the non-soluble part (this would need the matrices that belong to them)
  A := ShallowCopy( a ); A.one := IdentityPGAutomorphism( S ); for act1 in [ "glAutos", "agAutos" ] do A.(act1) := List( a.(act1), f -> PGAutomorphism( S, pc, List( pc, x -> ImagesRepresentative( f, x ) ) ) ); od;
  NICE_STAB := false; PGHybridOrbitStabilizer( A, A.glAutos, A.agAutos, code( GeneratorsOfGroup( E ) ), act, true ); NICE_STAB := true; return Concatenation( A.glAutos, A.agAutos ); end;
# (N8): the tops of the Jordan blocks of t on the elementary abelian section X/Y of E:  list of records rec( w := m-1, act := function giving the matrix of an automorphism );  [] if there is a block of size more than (p+1)/2
FSN_Tops := function( X, Y, t ) local p, F, mp, n, N, res, m, K0, K1, K2, B, bs, v, mat, one; p := FS76_P; F := GF( p ); mp := ModuloPcgs( X, Y ); n := Length( mp ); if n = 0 then return []; fi; one := One( F );
  N := List( mp, x -> ExponentsOfPcElement( mp, x^t )*one )-IdentityMat( n, F ); if RankMat( N^( (p+1)/2 ) ) > 0 then return []; fi; res := []; mat := f -> List( mp, x -> ExponentsOfPcElement( mp, ImagesRepresentative( f, x ) )*one );
  for m in [ 1 .. (p+1)/2 ] do K0 := NullspaceMat( N^(m-1) ); K1 := NullspaceMat( N^m ); K2 := NullspaceMat( N^(m+1) ); B := Filtered( BaseMat( Concatenation( K0, K2*N, [ 0*N[1] ] ) ), v -> not IsZero( v ) ); bs := [];
    for v in K1 do if RankMat( Concatenation( B, bs, [ v ] ) ) > Length( B )+Length( bs ) then Add( bs, v ); fi; od;
    if bs <> [] then Add( res, rec( w := m-1, n := Length( bs ), act := CallFuncList( function( bs, B ) return f -> List( bs*mat( f ), v -> SolutionMat( Concatenation( bs, B ), v ){[ 1 .. Length( bs ) ]} ); end, [ bs, B ] ) ) ); fi; od; return res; end;
FSN_Small := r -> ( r.idx = FS76_P and ForAll( r.VT, x -> x <= ( FS76_P+1 )/2 ) ) or r.idx = FS76_P^2;
# G = S, or a subgroup of S that contains N_S(E); a = the record of autpgrp for G
FSN_Torus := function( S, r, a ) local p, F, L, secs, i, mats, z, tgt, gens, mpT, G, act, m, C, B, v; p := FS76_P; F := GF( p ); z := Z( p ); mpT := ModuloPcgs( r.N, r.E ); gens := FSN_Stab( S, r.E, a );
  act := f -> List( mpT, x -> ExponentsOfPcElement( mpT, ImagesRepresentative( f, x ) )*One( F ) );
  L := FSN_LowerP( r.E ); if r.idx = p^2 then if ForAny( AsList( mpT ), x -> not x^p in r.E ) then return true; fi; i := ModuloPcgs( r.E, L[2] ); m := List( mpT, t -> List( i, x -> ExponentsOfPcElement( i, x^t )*One( F ) )-IdentityMat( Length( i ), F ) );
    if ForAll( m, x -> ForAll( m, y -> IsZero( x*y ) ) ) then      # [V,T,T] = 1:  the action on V/C_V(T) (a basis B of a complement of C = C_V(T))
      C := Filtered( BaseMat( Concatenation( NullspaceMat( TransposedMat( Concatenation( TransposedMat( m[1] ), TransposedMat( m[2] ) ) ) ), [ 0*m[1][1] ] ) ), v -> not IsZero( v ) ); B := [];
      for v in IdentityMat( Length( i ), F ) do if RankMat( Concatenation( C, B, [ v ] ) ) > Length( C )+Length( B ) then Add( B, v ); fi; od;
      mats := List( gens, f -> List( B*List( i, x -> ExponentsOfPcElement( i, ImagesRepresentative( f, x ) )*One( F ) ), v -> SolutionMat( Concatenation( B, C ), v ){[ 1 .. Length( B ) ]} ) );
    else B := []; mats := []; fi;
    G := Group( Concatenation( [ IdentityMat( 2+Length( B ), F ) ], List( [ 1 .. Length( gens ) ], function( j ) if B = [] then return act( gens[j] ); fi; return DirectSumMat( act( gens[j] ), mats[j] ); end ) ) ); if Size( G ) mod ( (p^2-1)/2 ) <> 0 then return false; fi;
    return ForAny( ConjugacyClasses( G ), function( c ) local g; g := Representative( c ); if Order( g{[ 1, 2 ]}{[ 1, 2 ]} ) mod ( (p^2-1)/2 ) <> 0 then return false; fi;
      return B = [] or Order( g{[ 3 .. Length( g ) ]}{[ 3 .. Length( g ) ]} ) mod ( p^2-1 ) = 0; end ); fi;
  secs := [ rec( w := -2, n := 1, act := act ) ]; for i in [ 1 .. Length( L )-1 ] do Append( secs, FSN_Tops( L[i], L[i+1], r.t ) ); od; Append( secs, FSN_Tops( Omega( Center( r.E ), p ), TrivialSubgroup( r.E ), r.t ) );
  mats := List( gens, f -> ImmutableMatrix( F, DirectSumMat( List( secs, s -> s.act( f ) ) ) ) ); if mats = [] then return false; fi;
  tgt := DirectSumMat( List( secs, s -> z^s.w*IdentityMat( s.n, F ) ) ); return ImmutableMatrix( F, tgt ) in Group( mats ); end;
# the pruning; L = representatives of the S-classes of the candidates (with the attribute FSAutRec, if their automorphism groups are known).  Returns rec( left := indices, info := .., reason := fail or a string )
FSN_USE_N9 := true; FSN_USE_N10 := true;
FSN_AutRec := function( G ) if HasFSAutRec( G ) then return FSAutRec( G ); fi; return AutomorphismGroupPGroup( G ); end;
# the orbit of the normal subgroup Q under Aut(S)
FSN_OrbNormal := function( S, Q, a ) local orb, X, f, Y; orb := [ Q ]; for X in orb do for f in Concatenation( a.glAutos, a.agAutos ) do Y := SubgroupNC( S, List( GeneratorsOfGroup( X ), x -> ImagesRepresentative( f, x ) ) ); if not Y in orb then Add( orb, Y ); fi; od; od; return orb; end;
# the class of Q of (N9) for the class i in the set sub, or fail
FSN_ClassQ := function( S, L, I, i, sub, a ) local big, q; big := Filtered( sub, l -> Size( L[l] ) >= Size( I[i].N ) ); if Length( big ) <> 1 or not big[1] in I[i].into or not IsNormal( S, L[big[1]] ) then return fail; fi; q := big[1];
  if not IsBound( I[q].orb ) then I[q].orb := FSN_OrbNormal( S, L[q], a ); fi; if Length( I[q].orb ) > 1 and ForAny( sub, l -> l <> q and Size( L[l] ) = Size( L[q] ) and L[l] in I[q].orb ) then return fail; fi; return q; end;
# (N10): a = the record of autpgrp for E;  true if E passes
FSN_Blocks := function( r, a ) local p, F, L, mp, ms, d; p := FS76_P; F := GF( p ); if r.idx <> p then return true; fi; L := FSN_LowerP( r.E ); mp := ModuloPcgs( r.E, L[2] );
  ms := Concatenation( [ ImmutableMatrix( F, IdentityMat( Length( mp ), F ) ) ], List( Concatenation( a.glAutos, a.agAutos ), f -> ImmutableMatrix( F, List( mp, x -> ExponentsOfPcElement( mp, ImagesRepresentative( f, x ) )*One( F ) ) ) ) );
  d := List( MTX.CompositionFactors( GModuleByMats( ms, F ) ), m -> m.dimension ); if ForAny( d, x -> x > (p+1)/2 or ( p = 5 and x > 2 ) ) then return true; fi; return Number( r.VT, x -> x = 1 ) >= Number( d, x -> x = 1 ); end;
FSN_N9 := function( S, L, res, a ) local I, i, sub, good, q, ext, bad; I := res.info; ext := function( i, sub ) return ForAll( I[i].into, l -> not l in sub or l = res.conf[i] ); end; bad := [];
  for i in Union( res.sets ) do I[i].torQ := []; od;
  for sub in res.sets do for i in sub do if FSN_Small( I[i] ) and not ext( i, sub ) then q := FSN_ClassQ( S, L, I, i, sub, a );
        if q <> fail then if not IsBound( I[i].torQ[q] ) then I[i].torQ[q] := FSN_Torus( L[q], I[i], FSN_AutRec( L[q] ) ); fi; if not I[i].torQ[q] then AddSet( bad, sub ); break; fi; fi; fi; od; od;
  good := Difference( res.sets, bad ); if good = [] then res.reason := "no torus element in Aut(Q) (N9)"; return res; fi;
  for i in Union( good ) do if FSN_Small( I[i] ) and ForAny( good, sub -> i in sub and not ext( i, sub ) ) then I[i].torR := FSN_Torus( I[i].N, I[i], FSN_AutRec( I[i].N ) ); if not I[i].torR then good := Filtered( good, sub -> not i in sub ); fi; fi; od;
  if good = [] then res.reason := "no torus element in Aut(N_S(E)) (N9)"; return res; fi; res.sets := good; res.left := Union( good ); return res; end;
FSN_Reduce := fail;; FSN_Reduce := function( S, L )
  local p, I, n, i, l, ext, left, changed, res, k, sub, subs, Z, a, X, ok, all, good, mp, vec, rX, lhs, c; p := FS76_P; n := Length( L ); I := List( L, E -> FSN_Info( S, E ) );
  # conf[i] = the index of the class of N_S(E_i), if it is a candidate and (N2) or (N2b) applies; into[i] = the indices of the classes containing a conjugate of N_S(E_i)
  res := rec( info := I, conf := ListWithIdenticalEntries( n, 0 ), reason := fail );
  for i in [ 1 .. n ] do I[i].into := Filtered( [ 1 .. n ], l -> l <> i and Size( L[l] ) >= Size( I[i].N ) and FSN_Into( S, I[i].N, L[l] ) );
    if I[i].natural then l := First( I[i].into, l -> Size( L[l] ) = Size( I[i].N ) ); if l <> fail and ( ( I[l].idx = p and Number( I[l].VT, x -> x > 1 ) = 1 and I[l].VT[1] <= 3 ) or FSN_N2b( S, I[i], L[l] ) ) then res.conf[i] := l; fi; fi; od;
  ext := function( i, left ) return ForAll( I[i].into, l -> not l in left or l = res.conf[i] ); end;
  for i in [ 1 .. n ] do I[i].hasC := not I[i].natural or FSN_HasC( S, I[i] ); od;
  left := [ 1 .. n ]; repeat changed := false; for i in ShallowCopy( left ) do if not I[i].hasC and ext( i, left ) then RemoveSet( left, i ); changed := true; fi; od; until not changed; res.left := left;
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
  # (N8)
  subs := good; for i in Union( subs ) do I[i].tor := not FSN_Small( I[i] ) or not ForAny( subs, sub -> i in sub and ext( i, sub ) ) or FSN_Torus( S, I[i], a ); od;
  if all then good := Filtered( left, i -> I[i].tor ); if Length( good ) < Length( left ) then ok := FSN_Reduce( S, L{good} ); if ok.reason <> fail then res.reason := Concatenation( ok.reason, " after (N8)" ); return res; fi;
      res.left := good{ok.left}; if IsBound( ok.sets ) then res.sets := List( ok.sets, x -> good{x} ); fi; return res; fi;
  else good := Filtered( subs, sub -> ForAll( sub, i -> I[i].tor or not ext( i, sub ) ) ); if good = [] then res.reason := "no torus element in Aut(S) (N8)"; return res; fi; res.left := Union( good ); res.sets := good; fi;
  # (N9)
  if IsBound( res.sets ) and FSN_USE_N9 then res := FSN_N9( S, L, res, a ); fi; if res.reason <> fail or not IsBound( res.sets ) or not FSN_USE_N10 then return res; fi;
  # (N10); Aut(E) is computed here if it is not known
  subs := res.sets; for i in res.left do if ForAny( subs, sub -> i in sub ) then I[i].blk := FSN_Blocks( I[i], FSN_AutRec( L[i] ) ); if not I[i].blk then subs := Filtered( subs, sub -> not i in sub ); fi; fi; od;
  if subs = [] then res.reason := "blocks of T on E/Phi(E) (N10)"; return res; fi; res.sets := subs; res.left := Union( subs ); return res; end;
# for the records of the candidates returned by the Stage 1a:  the subgroups with their automorphism groups
FSN_Cands := function( cands ) local c; for c in cands do if not c.elab and IsBound( c.aut ) and IsRecord( c.aut ) and not HasFSAutRec( c.E ) then SetFSAutRec( c.E, c.aut ); fi; od; return List( cands, c -> c.E ); end;
