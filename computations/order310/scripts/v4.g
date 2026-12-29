#############################################################################
##  v4.g   the first filter for the items ( S, V_0 ) of the normal large case with |S/E| = 3 (notes6.md):
##   * candidates of Gautam's list that contain V_0, and those of Lemma V (b'); E = C_S( V_0 ) itself is only used for
##     the common characteristic subgroups;
##   * candidates P with |N_S(P)/P| >= 9: the action of T = N_S(P)/P on P/Phi(P) must be that of a known module (V4_ModuleTest);
##   * greedy radical test, order tests, Aut(P) as before;
##   * rejection if S does not move E and (a) no candidate P <> E is left, or (b) V_0 is Aut(P)-invariant for all of them, or (c) (R3), (R3') hold.
##
Read( Concatenation( GENDIR, "/v0test.g" ) );;
V4_Count := rec( groups := 0, cands := 0, contain := 0, classes := 0, module := 0, elab := 0, greedy := 0, order := 0, aut := 0, left := 0, autS := 0, autE := 0, onlyE := 0, v0inv := 0, r3 := 0, surv := 0, moveS := 0, extra := 0 );;
V4_Time := rec( cands := 0, cheap := 0, module := 0, greedy := 0, order := 0, aut := 0, S := 0, r3 := 0 );;
V4_F := GF( 3 );;
V4_Mats := function( N, P, A, B )      # the action of the generators of N on the elementary abelian section A/B
    local pc;
    pc := ModuloPcgs( A, B );
    return List( GeneratorsOfGroup( N ), n -> ImmutableMatrix( V4_F, List( pc, x -> ExponentsOfPcElement( pc, x^n ) * One( V4_F ) ) ) );
end;;
# the numbers [ blocks of size 2, blocks of size 3 ] of an element x of S - C_S( W ) on W (|S:C_S(W)| = 3)
V5_Blocks := function( S, W )
    local E, x, c1, c2;
    E := Centralizer( S, W ); x := First( GeneratorsOfGroup( S ), g -> not g in E );
    c1 := List( GeneratorsOfGroup( W ), w -> Comm( w, x ) ); c2 := List( c1, w -> Comm( w, x ) );
    c1 := LogInt( Size( Subgroup( S, c1 ) ), 3 ); c2 := LogInt( Size( Subgroup( S, c2 ) ), 3 );
    return [ c1 - 2 * c2, c2 ];
end;;
# Lemma V (b'): essential subgroups P with W not in P and V_P = 3^{1+2} are possible only if S/E has exactly one non-trivial block on W and this
# is a block J_3; then P contains [ W, S ], the group returned here (otherwise fail)
V5_W2 := function( S, W )
    if V5_Blocks( S, W ) = [ 0, 1 ] then return CommutatorSubgroup( W, S ); fi;
    return fail;
end;;
# necessary conditions for |N/P| >= 9 (dim P/Phi(P) <= 8, |N| <= 3^10)
V4_ModuleTest := function( N, P, Phi, idx, type )
    local d, pc, gens, one, act, t1, t2, reps, vec, sec, x, U, r, T, ok, m, z, els, M;
    pc := ModuloPcgs( P, Phi ); d := Length( pc ); one := IdentityMat( d, V4_F );
    if idx >= 81 then return false; fi;
    act := n -> ImmutableMatrix( V4_F, List( pc, x -> ExponentsOfPcElement( pc, x^n ) * One( V4_F ) ) );
    if type = "C9" then
        # Q_8^3:9 on 3^6 (one block J_6), L_2(8) on 3^7 (J_7), 2^{1+6}_-:9 on 3^8 (J_8)
        if d < 6 then return false; fi;
        x := First( GeneratorsOfGroup( N ), g -> not g^3 in P );
        return RankMat( act( x ) - one ) >= 5;
    fi;
    if type = "3^2" then
        # the four subgroups of order 3 of N/P
        gens := Filtered( GeneratorsOfGroup( N ), g -> not g in P ); t1 := gens[1]; t2 := First( gens, g -> not g in ClosureGroup( P, t1 ) );
        reps := [ t1, t2, t1*t2, t1*t2^2 ];
        r := List( reps, t -> RankMat( act( t ) - one ) );
        if Minimum( r ) < 2 then return false; fi;
        vec := List( [ 1 .. 4 ], i -> [ r[i] ] );
        # further characteristic sections
        sec := [];
        if d < 8 and Size( Phi ) > 1 then
            U := Omega( Center( P ), 3 ); Add( sec, [ U, TrivialSubgroup( P ) ] );
            U := DerivedSubgroup( P ); if Size( U ) > 1 then Add( sec, [ U, ClosureGroup( CommutatorSubgroup( U, P ), Agemo( U, 3 ) ) ] ); fi;
            Add( sec, [ Phi, ClosureGroup( CommutatorSubgroup( Phi, P ), Agemo( Phi, 3 ) ) ] );
        fi;
        for x in sec do
            pc := ModuloPcgs( x[1], x[2] ); one := IdentityMat( Length( pc ), V4_F );
            for r in [ 1 .. 4 ] do Add( vec[r], RankMat( List( pc, y -> ExponentsOfPcElement( pc, y^reps[r] ) * One( V4_F ) ) - one ) ); od;
        od;
        return ( vec[1] = vec[2] and vec[3] = vec[4] ) or ( vec[1] = vec[3] and vec[2] = vec[4] ) or ( vec[1] = vec[4] and vec[2] = vec[3] );
    fi;
    if idx = 27 then
        if d < 6 then return false; fi;
        M := List( GeneratorsOfGroup( N ), act );
        T := Group( Filtered( M, m -> m <> one ) ); if Size( T ) <> 27 then return false; fi;
        els := Filtered( Elements( T ), m -> Order( m ) = 3 );
        if type = "3^3" then
            return ForAll( els, m -> RankMat( m - one ) = 3 ) and RankMat( Concatenation( List( GeneratorsOfGroup( T ), m -> m - one ) ) ) = 3;
        elif type = "3^{1+2}_-" then
            return d >= 7 and ForAll( els, m -> RankMat( m - one ) >= 4 );
        else  # U_3(3)
            z := Center( T );
            return ForAll( els, m -> RankMat( m - one ) >= 2 and ( m in z or RankMat( m - one ) >= 4 ) );
        fi;
    fi;
    return true;
end;;
V4_ALLMODULE := false;;     # true: without the module test (for comparisons)

V4_Test := function( S, W )
    local E, W2, ex, cands, seenkeys, pcgsS, P, N, idx, type, Phi, elab, key, g, t, n, T, t1, ok, a, asize, rt, left, moveS, charS, W1, aE, chE, info, inE, reason;
    V4_Count.groups := V4_Count.groups + 1; left := [];
    E := Centralizer( S, W ); if Index( S, E ) <> 3 then Error( "V4_Test: |S : C_S(W)| <> 3" ); fi;
    W2 := V5_W2( S, W );
    t := Runtime();
    cands := FS38_Candidates( S );
    V4_Count.cands := V4_Count.cands + Length( cands );
    cands := Filtered( cands, C -> Size( C ) > 9 and C <> E and ( IsSubset( C, W ) or ( W2 <> fail and IsSubset( C, W2 ) and not IsSubset( E, C ) ) ) );
    V4_Count.contain := V4_Count.contain + Length( cands );
    V4_Time.cands := V4_Time.cands + Runtime() - t;
    seenkeys := []; pcgsS := Pcgs( S );
    for P in cands do
        t := Runtime();
        N := Normalizer( S, P ); idx := Index( N, P ); ex := not IsSubset( P, W );
        if ex and ( idx <> 3 or not IsSubset( N, W ) ) then V4_Time.cheap := V4_Time.cheap + Runtime() - t; continue; fi;
        if idx = 1 or idx >= 81 or Size( P ) < idx^2 then V4_Time.cheap := V4_Time.cheap + Runtime() - t; continue; fi;
        if idx = 3 then type := "C3"; elif idx = 9 then if ForAny( GeneratorsOfGroup( N ), g -> not g^3 in P ) then type := "C9"; else type := "3^2"; fi;
        else type := V0_SylowType( N / P ); fi;
        if type = fail then V4_Time.cheap := V4_Time.cheap + Runtime() - t; continue; fi;
        Phi := FrattiniSubgroup( P ); elab := Size( Phi ) = 1;
        if Index( P, Phi ) < idx^2 then V4_Time.cheap := V4_Time.cheap + Runtime() - t; continue; fi;
        if elab then ok := IsSubset( P, Centralizer( S, P ) ); else ok := FS38_FaithfulOnFrattiniQuotient( N, P, Phi ); fi;
        if not ok then V4_Time.cheap := V4_Time.cheap + Runtime() - t; continue; fi;
        key := FS38_SubgroupKey( pcgsS, P );
        if key in seenkeys then V4_Time.cheap := V4_Time.cheap + Runtime() - t; continue; fi;
        for g in RightTransversal( S, N ) do AddSet( seenkeys, FS38_SubgroupKey( pcgsS, ConjugateSubgroup( P, g ) ) ); od;
        V4_Count.classes := V4_Count.classes + 1; if ex then V4_Count.extra := V4_Count.extra + 1; fi;
        V4_Time.cheap := V4_Time.cheap + Runtime() - t; t := Runtime();
        if idx >= 9 and not V4_ALLMODULE and not V4_ModuleTest( N, P, Phi, idx, type ) then V4_Count.module := V4_Count.module + 1; V4_Time.module := V4_Time.module + Runtime() - t; continue; fi;
        V4_Time.module := V4_Time.module + Runtime() - t; t := Runtime();
        if elab then
            V4_Count.elab := V4_Count.elab + 1; ok := true;
            n := RankPGroup( P );
            if IsBound( FS38_GLAdmissible[n] ) and ( FS38_GLTableTypes[n] = fail or type in FS38_GLTableTypes[n] ) then
                T := GeneratorsOfGroup( FS38_AutSMatrices( S, P, N ) );
                if type = "C3" then ok := FS38_JordanSig( First( T, x -> Order( x ) = 3 ) ) in FS38_GLJordan[n].( type );
                elif type = "3^2" then ok := ForAny( FS38_GLAdmissibleMats[n], T0 -> Length( T0 ) >= 2 and FS38_ModuleConjugator( T0, T ) <> fail ); fi;
            fi;
            V4_Time.order := V4_Time.order + Runtime() - t;
            if ok then Add( left, rec( E := P, order := Size( P ), index := idx, type := type, elab := true, extra := ex ) ); fi;
            continue;
        fi;
        if idx = 3 and V0_Greedy( N, P ) then V4_Count.greedy := V4_Count.greedy + 1; V4_Time.greedy := V4_Time.greedy + Runtime() - t; continue; fi;
        V4_Time.greedy := V4_Time.greedy + Runtime() - t; t := Runtime();
        if FS39_EC_EarlyOrig( P, type ) then V4_Count.order := V4_Count.order + 1; V4_Time.order := V4_Time.order + Runtime() - t; continue; fi;
        V4_Time.order := V4_Time.order + Runtime() - t; t := Runtime();
        V4_Count.aut := V4_Count.aut + 1;
        a := AutomorphismGroupPGroup( P ); asize := a.size;
        ok := asize <> 3^LogInt( asize, 3 ) and asize mod V0_RequiredDivisor( type ) = 0;
        if ok then rt := FS38_RadicalTestGL( P, N, Phi, a ); ok := rt[1] and ( type = "C3" or type[1] = 'C' or not IsSolvableGroup( rt[2] ) ); fi;
        V4_Time.aut := V4_Time.aut + Runtime() - t;
        if ok then Add( left, rec( E := P, order := Size( P ), index := idx, type := type, elab := false, extra := ex, aut := a ) ); fi;
    od;
    V4_Count.left := V4_Count.left + Length( left );
    info := List( left, r -> [ LogInt( r.order, 3 ), r.index, r.elab ] );
    # does a 3'-automorphism of S move E ?
    t := Runtime(); moveS := false;
    if not V0_CharSearch( S, E ) then
        V4_Count.autS := V4_Count.autS + 1;
        a := AutomorphismGroupPGroup( S );
        moveS := a.size <> 3^LogInt( a.size, 3 ) and not V0_HyperplaneFixed( S, E, a );
    fi;
    V4_Time.S := V4_Time.S + Runtime() - t;
    if moveS then V4_Count.moveS := V4_Count.moveS + 1; fi;
    if not moveS then
        if Length( left ) = 0 then V4_Count.onlyE := V4_Count.onlyE + 1; return rec( status := "reject", reason := "only E", cands := info ); fi;
        if ForAll( left, r -> not r.elab and not r.extra and V0_IsInvariant( r.aut, W ) ) then V4_Count.v0inv := V4_Count.v0inv + 1; return rec( status := "reject", reason := "V_0 invariant", cands := info ); fi;
    fi;
    # (R3), (R3') with all candidates and E
    t := Runtime();
    charS := FS38_CharListPlus( S, FS38_CHARS( S ) );
    charS := Filtered( charS, U -> IsSubset( E, U ) and ForAll( left, r -> IsSubset( r.E, U ) and ( ( r.elab and r.E = U ) or ( not r.elab and FS39_KC3_CharAutOrig( r.aut, U ) ) ) ) );
    if Length( charS ) > 0 then
        chE := FS38_CHARS( E ); Add( chE, E ); inE := First( charS, U -> U in chE );
        if inE = fail then V4_Count.autE := V4_Count.autE + 1; aE := AutomorphismGroupPGroup( E ); inE := First( charS, U -> FS39_KC3_CharAutOrig( aE, U ) ); fi;
        if inE <> fail then V4_Count.r3 := V4_Count.r3 + 1; V4_Time.r3 := V4_Time.r3 + Runtime() - t; return rec( status := "reject", reason := Concatenation( "characteristic subgroup of order ", String( Size( inE ) ) ), cands := info ); fi;
    fi;
    V4_Time.r3 := V4_Time.r3 + Runtime() - t;
    V4_Count.surv := V4_Count.surv + 1;
    return rec( status := "survive", moveS := moveS, cands := info, left := left );
end;;
