# The maxenough closure candidates A = K^w AutB (AutB <= N_W(K^w), N_K(T)^w <= AutB) by coprime action
# (Glauberman's lemma), against the coset action of FS_MaxenoughClosureCandidates, for the closures of the
# 3-closure class of pc2fibre.495 with |W : N_W(K)| = 26244 and many AutB = T Q0 (Q0 a 2-subgroup of W).
FS_MaxenoughCoprime := function( K, R, NKT, T, AutB, W, p )
    local U, primes, Q0, UQ0, CU, RU, tr, w, Y, C, g, v0, Stab, c, v, res, A;
    U := PCore( W, p );
    if Gcd( Size( W ) / Size( U ), p ) <> 1 then return fail; fi;
    if not IsSubset( R, T ) or not IsNormal( W, T ) then return fail; fi;
    if Size( AutB ) mod Size( NKT ) <> 0 then return []; fi;
    primes := Filtered( PrimeDivisors( Size( AutB ) ), q -> q <> p );
    if Gcd( Size( AutB ) / Size( T ), p ) <> 1 or not IsNormal( AutB, T ) then return fail; fi;
    if Size( AutB ) = Size( T ) then Q0 := TrivialSubgroup( W ); else
        Q0 := ComplementClassesRepresentatives( AutB, T );
        if Length( Q0 ) = 0 then return fail; fi;
        Q0 := Q0[1];
    fi;
    UQ0 := ClosureGroup( U, Q0 );
    CU := Centralizer( U, Q0 );
    RU := ClosureGroup( R, U );
    tr := RightTransversal( W, RU );
    res := [];
    for w in tr do
        # the U-orbit R U w of cosets R x is Q0-invariant iff Q0 <= (RU)^w
        if not ForAll( GeneratorsOfGroup( Q0 ), q -> w * q * w^-1 in RU ) then continue; fi;
        # a Q0-fixed coset in it: a complement C of U in U Q0 inside R^w, C = Q0^g (Schur-Zassenhaus), v0 = w g^-1
        Y := Intersection( ConjugateGroup( R, w ), UQ0 );
        if Size( Q0 ) = 1 then C := TrivialSubgroup( W ); else
            C := ComplementClassesRepresentatives( Y, Intersection( Y, U ) );
            if Length( C ) = 0 then Error( "no complement" ); fi;
            C := C[1];
        fi;
        g := RepresentativeAction( UQ0, Q0, C );
        if g = fail then Error( "complements not conjugate" ); fi;
        v0 := w * g^-1;
        if not ForAll( GeneratorsOfGroup( Q0 ), q -> v0 * q * v0^-1 in R ) then Error( "v0 not fixed" ); fi;
        # all fixed cosets in the orbit: R v0 c, c in C_U(Q0) (Glauberman), up to the stabilizer
        Stab := Intersection( CU, ConjugateGroup( R, v0 ) );
        for c in RightTransversal( CU, Stab ) do
            v := v0 * c;
            if not ForAll( GeneratorsOfGroup( NKT ), x -> x^v in AutB ) then continue; fi;
            A := ClosureGroup( ConjugateGroup( K, v ), AutB );
            if not ForAny( res, X -> Size( X ) = Size( A ) and X = A ) then Add( res, A ); fi;
        od;
    od;
    return res;
end;
FS_MaxenoughCosets := function( K, R, NKT, T, AutB, W, hom, tr )
    local imgs, res, i, w, A;
    res := [];
    if Size( AutB ) mod Size( NKT ) <> 0 then return res; fi;
    imgs := List( GeneratorsOfGroup( AutB ), g -> ImagesRepresentative( hom, g ) );
    for i in [ 1 .. Length( tr ) ] do
        if not ForAll( imgs, g -> i^g = i ) then continue; fi;
        w := tr[i];
        if not ForAll( GeneratorsOfGroup( NKT ), x -> x^w in AutB ) then continue; fi;
        A := ClosureGroup( ConjugateGroup( K, w ), AutB );
        if not ForAny( res, X -> Size( X ) = Size( A ) and X = A ) then Add( res, A ); fi;
    od;
    return res;
end;
S := PcGroupCode( 15843359495416011575864695202561, 3^9 );
cheap := FS38_Cheap( S );
for cc in cheap.cands do
  P := cc.E;
  if Size( P ) <> 6561 then continue; fi;
  r := FS39_PClass2A1Closures( S, P );
  if r = fail or not IsRecord( r ) or Length( r.closures ) <> 3 then continue; fi;
  h := FS_AutHandle( P ); M := h.model;
  T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) );
  W := Normalizer( M, T );
  S2 := SylowSubgroup( W, 2 );
  Q0s := Filtered( List( ConjugacyClassesSubgroups( S2 ), Representative ), Q -> Size( Q ) in [ 1, 2, 4, 8, 16, 32 ] );
  Print( "#T |W| = ", Size( W ), ", ", Length( Q0s ), " classes of 2-subgroups of a Sylow 2-subgroup of order <= 32\n" );
  for K in r.closures do
    K := ClosureGroup( h.inn, K );
    R := Normalizer( W, K ); NKT := Normalizer( K, T );
    if Index( W, R ) > 200000 then continue; fi;
    t := Runtime(); tr := RightTransversal( W, R ); hom := ActionHomomorphism( W, tr, OnRight );
    Print( "#T closure |K| = ", Size( K ), ", |W:R| = ", Index( W, R ), ": coset action ", Runtime() - t, " ms\n" );
    nsame := 0; ndiff := 0; nfail := 0; tc := 0; to := 0; nonempty := 0;
    for Q0 in Q0s do
      for k in [ 1 .. 3 ] do
        Q := ConjugateGroup( Q0, PseudoRandom( W ) );
        AutB := ClosureGroup( T, Q );
        t := Runtime(); a := FS_MaxenoughCoprime( K, R, NKT, T, AutB, W, 3 ); tc := tc + Runtime() - t;
        t := Runtime(); b := FS_MaxenoughCosets( K, R, NKT, T, AutB, W, hom, tr ); to := to + Runtime() - t;
        if a = fail then nfail := nfail + 1; continue; fi;
        if Length( b ) > 0 then nonempty := nonempty + 1; fi;
        if Length( a ) = Length( b ) and ForAll( a, X -> ForAny( b, Y -> Size( Y ) = Size( X ) and X = Y ) ) then nsame := nsame + 1; else ndiff := ndiff + 1; Print( "#T   DIFFERENT for |Q0| = ", Size( Q ), ": ", Length( a ), " vs ", Length( b ), "\n" ); fi;
      od;
    od;
    Print( "#T   ", nsame, " same, ", ndiff, " different, ", nfail, " not applicable; ", nonempty, " with candidates; coprime ", tc, " ms, cosets ", to, " ms\n" );
  od;
  break;
od;
QUIT;
