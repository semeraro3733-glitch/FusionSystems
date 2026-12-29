#############################################################################
##  v5b.g   V5_Test( S, W ): the filter of notes6.md (same rules as V4_Test), with
##    - the fast candidate list V5_Candidates (v5.g), - the colour test before any automorphism group,
##    - automorphism groups only for the candidates left, and only as long as a rejection is still possible.
##
Read( Concatenation( GENDIR, "/autlim.g" ) );;
Read( Concatenation( GENDIR, "/t1.g" ) );;
Read( Concatenation( GENDIR, "/small.g" ) );;
V5_Count.t1 := 0;;
V5_Count.v0vis := 0;; V5_Count.r3vis := 0;; V5_Time.vis := 0;;
V5_AUTRANK := 7;;      # candidates of larger rank count as left without a computation of Aut( P )

# round 0 (ranks only), then up to 3 rounds of refinement: true as soon as N acts trivially on the factors of an invariant chain
V5_ColourReject := function( N, P, chars )
    local r, x, y, k;
    r := V5_ColourStart( P, chars ); if r = fail then return false; fi;
    x := First( GeneratorsOfGroup( N ), g -> not g in P );
    y := ImmutableMatrix( GF( 3 ), List( r.pc, g -> ExponentsOfPcElement( r.pc, g^x ) * One( GF( 3 ) ) ) );
    for k in [ 0 .. 3 ] do
        if k > 0 and not V5_ColourRefine( r, 1 ) then return false; fi;
        if V5_TrivialOnChain( V5_Chain( r ), y ) then return true; fi;
        if r.num = Length( r.tab.pts ) or ( r.d >= 6 and k = 1 ) then return false; fi;
    od;
    return false;
end;;
# is the maximal subgroup E a union of colour classes of S/Phi( S )?  (then it is characteristic in S)
V5_HyperplaneByColour := function( S, E, chars )
    local r, f, v, i, inn, outn;
    r := V5_Colour( S, chars, 2 ); if r = fail then return false; fi;
    v := List( GeneratorsOfGroup( E ), g -> ExponentsOfPcElement( r.pc, g ) * One( GF( 3 ) ) );
    f := NullspaceMat( TransposedMat( v ) )[1]; inn := []; outn := [];
    for i in r.tab.pts do if IsZero( r.tab.gf[i] * f ) then AddSet( inn, r.cols[i] ); else AddSet( outn, r.cols[i] ); fi; od;
    return Length( Intersection( inn, outn ) ) = 0;
end;;

# characteristic subgroups of S (FS38_CharListPlus without Omega_1 of non-abelian groups, which can take 5 seconds)
V5_CharPlus := function( S, base )
    local L, X, add, n;
    n := Size( S ); L := [];
    add := function( Y ) if Size( Y ) > 1 and Size( Y ) < n and not Y in L then Add( L, Y ); fi; end;
    for X in base do add( X ); od; add( Agemo( S, 3 ) );
    for X in ShallowCopy( L ) do
        add( Centralizer( S, X ) ); if IsAbelian( X ) then add( Omega( X, 3 ) ); fi; add( Agemo( X, 3 ) ); add( Center( X ) ); add( CommutatorSubgroup( X, S ) );
    od;
    return L;
end;;
V5_Last := rec();;      # the data of the last item: S (with the adapted pcgs), W, E, k0, n
V5_Test := function( S0, W0 )
    local ad, S, W, E, W2, ex, cands, seenkeys, pcgsS, P, N, idx, type, Phi, elab, key, g, t, n, T, ok, a, asize, rt, open, left, moveS, charS, aE, chE, info, inE, dec, r, chars;
    V5_Count.groups := V5_Count.groups + 1;
    t := Runtime();
    ad := V5_Adapt( S0, W0 ); S := ad.S; W := ad.W;
    E := Centralizer( S, W ); if Index( S, E ) <> 3 then Error( "V5_Test: |S : C_S(W)| <> 3" ); fi;
    W2 := V5_W2( S, W );
    V5_Last := rec( S := S, W := W, E := E, k0 := ad.k0, n := ad.n );
    V5_Time.adapt := V5_Time.adapt + Runtime() - t; t := Runtime();
    cands := V5_Candidates( S, W, W2, E, ad.k0, ad.n );
    V5_Count.contain := V5_Count.contain + Length( cands );
    V5_Time.cands := V5_Time.cands + Runtime() - t;
    seenkeys := []; pcgsS := Pcgs( S ); open := [];
    for P in cands do
        t := Runtime();
        if Size( P ) <= 9 then continue; fi;
        N := Normalizer( S, P ); idx := Index( N, P ); ex := not IsSubset( P, W );
        if ex and ( idx <> 3 or not IsSubset( N, W ) ) then V5_Time.cheap := V5_Time.cheap + Runtime() - t; continue; fi;
        if idx = 1 or idx >= 81 or Size( P ) < idx^2 then V5_Time.cheap := V5_Time.cheap + Runtime() - t; continue; fi;
        if idx = 3 then type := "C3"; elif idx = 9 then if ForAny( GeneratorsOfGroup( N ), g -> not g^3 in P ) then type := "C9"; else type := "3^2"; fi;
        else type := V0_SylowType( N / P ); fi;
        if type = fail then V5_Time.cheap := V5_Time.cheap + Runtime() - t; continue; fi;
        Phi := FrattiniSubgroup( P ); elab := Size( Phi ) = 1;
        if Index( P, Phi ) < idx^2 then V5_Time.cheap := V5_Time.cheap + Runtime() - t; continue; fi;
        if elab then ok := IsSubset( P, Centralizer( S, P ) ); else ok := FS38_FaithfulOnFrattiniQuotient( N, P, Phi ); fi;
        if not ok then V5_Time.cheap := V5_Time.cheap + Runtime() - t; continue; fi;
        key := FS38_SubgroupKey( pcgsS, P );
        if key in seenkeys then V5_Time.cheap := V5_Time.cheap + Runtime() - t; continue; fi;
        for g in RightTransversal( S, N ) do AddSet( seenkeys, FS38_SubgroupKey( pcgsS, ConjugateSubgroup( P, g ) ) ); od;
        V5_Count.classes := V5_Count.classes + 1; if ex then V5_Count.extra := V5_Count.extra + 1; fi;
        # rule (T1''): a candidate that can only be small with V_P = 3^2 and is not normal in S
        if idx = 3 and N <> S and T1_Small32( N, P ) and not SM_IsPossible( S, N, P ) then V5_Count.t1 := V5_Count.t1 + 1; V5_Time.cheap := V5_Time.cheap + Runtime() - t; continue; fi;
        V5_Time.cheap := V5_Time.cheap + Runtime() - t; t := Runtime();
        if idx >= 9 and not V4_ALLMODULE and not V4_ModuleTest( N, P, Phi, idx, type ) then V5_Count.module := V5_Count.module + 1; V5_Time.module := V5_Time.module + Runtime() - t; continue; fi;
        V5_Time.module := V5_Time.module + Runtime() - t; t := Runtime();
        if elab then
            V5_Count.elab := V5_Count.elab + 1; ok := true;
            n := RankPGroup( P );
            if IsBound( FS38_GLAdmissible[n] ) and ( FS38_GLTableTypes[n] = fail or type in FS38_GLTableTypes[n] ) then
                T := GeneratorsOfGroup( FS38_AutSMatrices( S, P, N ) );
                if type = "C3" then ok := FS38_JordanSig( First( T, x -> Order( x ) = 3 ) ) in FS38_GLJordan[n].( type );
                elif type = "3^2" then ok := ForAny( FS38_GLAdmissibleMats[n], T0 -> Length( T0 ) >= 2 and FS38_ModuleConjugator( T0, T ) <> fail ); fi;
            fi;
            V5_Time.order := V5_Time.order + Runtime() - t;
            if ok then Add( open, rec( E := P, N := N, Phi := Phi, order := Size( P ), index := idx, type := type, elab := true, extra := ex, rank := 0 ) ); fi;
            continue;
        fi;
        if idx = 3 then
            if RankPGroup( P ) = V5_MAXD and V0_Greedy( N, P ) then V5_Count.colour2 := V5_Count.colour2 + 1; V5_Time.colour2 := V5_Time.colour2 + Runtime() - t; continue; fi;
            if V5_ColourReject( N, P, [] ) or V5_ColourReject( N, P, FS38_CHARS( P ) ) then V5_Count.colour := V5_Count.colour + 1; V5_Time.colour := V5_Time.colour + Runtime() - t; continue; fi;
            V5_Time.colour := V5_Time.colour + Runtime() - t; t := Runtime();
            if RankPGroup( P ) > V5_MAXD and V0_Greedy( N, P ) then V5_Count.colour2 := V5_Count.colour2 + 1; V5_Time.colour2 := V5_Time.colour2 + Runtime() - t; continue; fi;
            V5_Time.colour2 := V5_Time.colour2 + Runtime() - t; t := Runtime();
        fi;
        if FS39_EC_EarlyOrig( P, type ) then V5_Count.order := V5_Count.order + 1; V5_Time.order := V5_Time.order + Runtime() - t; continue; fi;
        V5_Time.order := V5_Time.order + Runtime() - t;
        Add( open, rec( E := P, N := N, Phi := Phi, order := Size( P ), index := idx, type := type, elab := false, extra := ex, rank := RankPGroup( P ) ) );
    od;
    V5_Count.open := V5_Count.open + Length( open );
    # does a 3'-automorphism of S move E ?
    t := Runtime(); moveS := false;
    if not V0_CharSearch( S, E ) and not V5_HyperplaneByColour( S, E, FS38_CHARS( S ) ) then
        V5_Time.S := V5_Time.S + Runtime() - t; t := Runtime();
        V5_Count.autS := V5_Count.autS + 1;
        a := V5_Aut( S );
        moveS := IsBound( a.deferred ) or ( a.size <> 3^LogInt( a.size, 3 ) and not V0_HyperplaneFixed( S, E, a ) );
        V5_Time.autS := V5_Time.autS + Runtime() - t;
    else V5_Time.S := V5_Time.S + Runtime() - t; fi;
    if moveS then V5_Count.moveS := V5_Count.moveS + 1; fi;
    if Length( open ) = 0 and not moveS then V5_Count.onlyE := V5_Count.onlyE + 1; return rec( status := "reject", reason := "only E", cands := [] ); fi;
    # the candidates one after the other; dec = true: neither (a) nor (b) is possible any more
    dec := moveS; left := [];
    # without any automorphism group: V_0 visibly characteristic in all open candidates, or a common visibly characteristic subgroup
    t := Runtime();
    for r in open do r.vis := not r.elab and not r.extra and V0_CharSearch( r.E, W ); od;
    if not moveS and ForAll( open, r -> r.vis ) then
        V5_Count.v0vis := V5_Count.v0vis + 1; V5_Time.vis := V5_Time.vis + Runtime() - t;
        return rec( status := "reject", reason := "V_0 invariant", cands := List( open, r -> [ LogInt( r.order, 3 ), r.index, r.elab ] ) );
    fi;
    charS := Filtered( V5_CharPlus( S, FS38_CHARS( S ) ), U -> IsSubset( E, U ) );
    chE := ShallowCopy( FS38_CHARS( E ) ); Add( chE, E ); inE := Filtered( charS, U -> U in chE );
    for r in open do
        if Length( inE ) = 0 then break; fi;
        if r.elab then inE := Filtered( inE, U -> U = r.E ); else chars := FS38_CHARS( r.E ); inE := Filtered( inE, U -> U = r.E or U in chars ); fi;
    od;
    V5_Time.vis := V5_Time.vis + Runtime() - t;
    if Length( inE ) > 0 then V5_Count.r3vis := V5_Count.r3vis + 1; return rec( status := "reject", reason := Concatenation( "characteristic subgroup of order ", String( Size( inE[1] ) ) ), cands := List( open, r -> [ LogInt( r.order, 3 ), r.index, r.elab ] ) ); fi;
    SortBy( open, r -> [ r.vis, r.rank, r.order ] );
    for r in open do
        P := r.E;
        if r.elab then ok := true; dec := true; charS := Filtered( charS, U -> U = P );
        elif r.rank > V5_AUTRANK then ok := true; dec := true; charS := [];
        else
            t := Runtime(); V5_Count.aut := V5_Count.aut + 1;
            a := V5_Aut( P );
            if IsBound( a.deferred ) then          # Aut( P ) not computed: P counts as left
                Add( left, r ); dec := true; chars := FS38_CHARS( P ); charS := Filtered( charS, U -> U = P or U in chars );
                if Length( charS ) = 0 then break; fi; continue;
            fi;
            asize := a.size;
            ok := asize <> 3^LogInt( asize, 3 ) and asize mod V0_RequiredDivisor( r.type ) = 0;
            if ok then rt := FS38_RadicalTestGL( P, r.N, r.Phi, a ); ok := rt[1] and ( r.type = "C3" or r.type[1] = 'C' or not IsSolvableGroup( rt[2] ) ); fi;
            if ok then
                if r.extra or not V0_IsInvariant( a, W ) then dec := true; fi;
                charS := Filtered( charS, U -> IsSubset( P, U ) and FS39_KC3_CharAutOrig( a, U ) );
            fi;
            V5_Time.aut := V5_Time.aut + Runtime() - t;
        fi;
        if ok then Add( left, r ); fi;
        if dec and Length( charS ) = 0 then break; fi;
    od;
    V5_Count.left := V5_Count.left + Length( left );
    info := List( left, r -> [ LogInt( r.order, 3 ), r.index, r.elab ] );
    if not moveS and Length( left ) = 0 then V5_Count.onlyE := V5_Count.onlyE + 1; return rec( status := "reject", reason := "only E", cands := info ); fi;
    if not dec then V5_Count.v0inv := V5_Count.v0inv + 1; return rec( status := "reject", reason := "V_0 invariant", cands := info ); fi;
    t := Runtime();
    if Length( charS ) > 0 then
        chE := FS38_CHARS( E ); Add( chE, E ); inE := First( charS, U -> U in chE );
        if inE = fail then V5_Count.autE := V5_Count.autE + 1; aE := V5_Aut( E ); if not IsBound( aE.deferred ) then inE := First( charS, U -> FS39_KC3_CharAutOrig( aE, U ) ); fi; fi;
        if inE <> fail then V5_Count.r3 := V5_Count.r3 + 1; V5_Time.r3 := V5_Time.r3 + Runtime() - t; return rec( status := "reject", reason := Concatenation( "characteristic subgroup of order ", String( Size( inE ) ) ), cands := info ); fi;
    fi;
    V5_Time.r3 := V5_Time.r3 + Runtime() - t;
    V5_Count.surv := V5_Count.surv + 1;
    return rec( status := "survive", moveS := moveS, cands := info, left := left );
end;;
