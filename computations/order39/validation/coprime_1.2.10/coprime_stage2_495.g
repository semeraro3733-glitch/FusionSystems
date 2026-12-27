# The maxenough closure candidates A = K^w AutB (AutB <= N_W(K^w), N_K(T)^w <= AutB) by coprime action
# (Glauberman's lemma), against the coset action of FS_MaxenoughClosureCandidates, for the closures of the
# 3-closure class of pc2fibre.495 with |W : N_W(K)| = 26244 and many AutB = T Q0 (Q0 a 2-subgroup of W).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
FS_MaxenoughCoprime := function( K, R, NKT, T, AutB, W, p )
    local U, primes, Q0, UQ0, CU, RU, tr, w, Y, C, g, v0, Stab, c, v, res, A;
    U := PCore( W, p );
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
    if Index( W, RU ) > 10^5 then return fail; fi;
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

# During a Stage 2 run: every call of FS_MaxenoughClosureCandidates is also computed per closure by the
# coset action (from the cached closure data) and by the coprime method, for the closures with
# |W : N_W(K)| <= closureCosetBound, and the candidate lists are compared.
FS39CP := rec( calls := 0, compared := 0, same := 0, different := 0, notappl := 0, nonempty := 0, tcop := 0, tcos := 0 );
FS39CP_Orig := FS_MaxenoughClosureCandidates;
MakeReadWriteGlobal( "FS_MaxenoughClosureCandidates" ); UnbindGlobal( "FS_MaxenoughClosureCandidates" );
BindGlobal( "FS_MaxenoughClosureCandidates", function( F0, P, closures )
    local res, p, h, T, AutB, W, K, d, a, b, t;
    res := FS39CP_Orig( F0, P, closures );
    FS39CP.calls := FS39CP.calls + 1;
    p := F0!.p; h := FS_AutHandle( P );
    if not IsBound( h.closureNT ) then return res; fi;
    T := FS_AutSubgroup( h, FS_AutSGenerators( F0, P ) );
    AutB := FS_AutSubgroup( h, FS_AutBGenerators( F0, P ) );
    W := h.closureNT.W;
    for K in closures do
        if Size( K ) = Size( T ) or not HasFSClosureData( K ) then continue; fi;
        d := FSClosureData( K );
        if not IsBound( d.cosets ) or not IsBound( d.cosets.hom ) then continue; fi;
        t := Runtime(); b := FS_MaxenoughCosets( K, d.R, d.NKT, T, AutB, W, d.cosets.hom, d.cosets.tr ); FS39CP.tcos := FS39CP.tcos + Runtime() - t;
        t := Runtime(); a := FS_MaxenoughCoprime( K, d.R, d.NKT, T, AutB, W, p ); FS39CP.tcop := FS39CP.tcop + Runtime() - t;
        if a = fail then FS39CP.notappl := FS39CP.notappl + 1; continue; fi;
        FS39CP.compared := FS39CP.compared + 1;
        if Length( b ) > 0 then FS39CP.nonempty := FS39CP.nonempty + 1; fi;
        if Length( a ) = Length( b ) and ForAll( a, X -> ForAny( b, Y -> Size( Y ) = Size( X ) and X = Y ) ) then
            FS39CP.same := FS39CP.same + 1;
        else
            FS39CP.different := FS39CP.different + 1;
            Print( "#D DIFFERENT: |K| = ", Size( K ), ", |AutB| = ", Size( AutB ), ": coprime ", Length( a ), ", cosets ", Length( b ), "\n" );
        fi;
        if FS39CP.compared mod 50 = 0 then Print( "#S ", FS39CP, "\n" ); fi;
    od;
    return res;
end );
S := PcGroupCode( 15843359495416011575864695202561, 3^9 );
D := FS_Repo( "order39/validation/coprime_1.2.10" );
SetInfoLevel( InfoFusionSystems, 1 );
res := FS39_Stage2( S, "pc2fibre.495 (coprime check)", Concatenation( D, "/stage2_495_check.log" ), Concatenation( D, "/stage2_495_check_ckpt.txt" ) );
Print( "#S final ", FS39CP, "\n" );
QUIT;
