#############################################################################
##  next.g   the second stage for the survivors ( S, V_0 ) of V5_Test: all candidates with their automorphism groups, E included, and
##           (T1) is only recorded (component t1: the reason of the rejection without the small non-normal candidates, or "-"),
##           (R5) the largest subgroup of the intersection that is invariant under Aut(S) and all Aut(P) is not 1,
##           (R6') S' [S,O^3(Aut(S))] prod_P [P,O^3(Aut(P))] Phi(P) < S      (then O^3(F) < F)
##
NX_Count := rec( groups := 0, t1c := 0, deferred := 0, t1 := 0, t1only := 0, only := 0, r5 := 0, r6 := 0, surv := 0 );;
NX_Time := rec( cands := 0, t1 := 0, aut := 0, autE := 0, autS := 0, r5 := 0, r6 := 0 );;
# [ P, O^3( Aut( P ) ) ] Phi( P ) for the record a of AutomorphismGroupPGroup( P )
NX_Residual := function( P, a )
    local F, Phi, pc, mats, r, G, hom, PG, O, q, gens, v, m, one;
    F := GF( 3 ); Phi := FrattiniSubgroup( P ); pc := ModuloPcgs( P, Phi ); r := Length( pc );
    if IsBound( a.deferred ) then return P; fi;
    if a.size = 3^LogInt( a.size, 3 ) then return Phi; fi;
    mats := Set( List( Concatenation( a.glAutos, a.agAutos ), f -> FS38_FrattiniMatrix( pc, g -> ImagesRepresentative( f, g ) ) ) );
    mats := Filtered( mats, m -> not IsOne( m ) );
    one := IdentityMat( r, F ); G := Group( mats, one );
    hom := ActionHomomorphism( G, Filtered( Elements( F^r ), x -> not IsZero( x ) ), OnRight ); PG := Image( hom );
    O := TrivialSubgroup( PG );
    for q in Set( Factors( Size( PG ) ) ) do if q > 1 and q <> 3 then O := ClosureGroup( O, SylowSubgroup( PG, q ) ); fi; od;
    O := NormalClosure( PG, O );
    gens := List( GeneratorsOfGroup( O ), x -> PreImagesRepresentative( hom, x ) );
    v := Concatenation( List( gens, m -> m - one ) ); if Length( v ) > 0 then v := BaseMat( v ); fi;
    return ClosureGroup( Phi, List( v, x -> PcElementByExponentsNC( pc, List( x, IntFFE ) ) ) );
end;;
# (R5): the largest subgroup of the intersection of the candidates that is invariant under Aut(S) and all Aut(P)
NX_R5 := function( cands, S, aS )
    local X, X0, c, ar, auts, a, img, ch, elab;
    X := S; for c in cands do X := Intersection( X, c.E ); od;
    if Size( X ) = 1 or IsBound( aS.deferred ) then return false; fi;
    if ForAny( cands, c -> c.elab and c.E <> X ) then return false; fi;       # P elementary abelian: only P itself is invariant under Aut( P )
    elab := ForAny( cands, c -> c.elab );         # then X = P for the elementary abelian candidate P, and no proper subgroup of X is allowed
    auts := Concatenation( aS.glAutos, aS.agAutos );
    for c in cands do
        if c.elab then continue; fi;
        ar := c.aut;
        if IsBound( ar.deferred ) then
            # only visibly characteristic subgroups of S, tested in all candidates
            ch := Filtered( FS38_CHARS( S ), U -> IsSubset( X, U ) );
            return ForAny( ch, U -> ForAll( cands, d -> U = d.E or ( not d.elab and ( ( IsBound( d.aut.deferred ) and U in FS38_CHARS( d.E ) ) or ( not IsBound( d.aut.deferred ) and FS39_KC3_CharAutOrig( d.aut, U ) ) ) ) ) );
        fi;
        Append( auts, Concatenation( ar.glAutos, ar.agAutos ) );
    od;
    repeat
        X0 := X;
        for a in auts do
            img := SubgroupNC( S, List( GeneratorsOfGroup( X ), x -> ImagesRepresentative( a, x ) ) );
            if not IsSubset( img, X ) then
                if elab then return false; fi;
                X := Intersection( X, img );
            fi;
            if Size( X ) = 1 then return false; fi;
        od;
    until Size( X ) = Size( X0 );
    return true;
end;;
# the decision for a list left of candidates (without E); Em = the record of E
NX_Decide := function( S, left, Em, a, moveS )
    local foc, P, t, ok, l;
    if Length( left ) = 0 and not moveS then NX_Count.only := NX_Count.only + 1; return [ "reject", "only E" ]; fi;
    # (R6')
    t := Runtime(); l := Concatenation( left, [ Em ] );
    if IsBound( a.deferred ) then foc := S; elif a.size = 3^LogInt( a.size, 3 ) then foc := DerivedSubgroup( S ); else foc := ClosureGroup( DerivedSubgroup( S ), NX_Residual( S, a ) ); fi;
    for P in l do
        if P.elab then foc := ClosureGroup( foc, P.E ); else foc := ClosureGroup( foc, NX_Residual( P.E, P.aut ) ); fi;
    od;
    NX_Time.r6 := NX_Time.r6 + Runtime() - t; t := Runtime();
    if Size( foc ) < Size( S ) then NX_Count.r6 := NX_Count.r6 + 1; return [ "reject", Concatenation( "focal subgroup of index at least ", String( Index( S, foc ) ), " (R6')" ) ]; fi;
    ok := NX_R5( l, S, a ); NX_Time.r5 := NX_Time.r5 + Runtime() - t;
    if ok then NX_Count.r5 := NX_Count.r5 + 1; return [ "reject", "characteristic subgroup in all candidates (R5)" ]; fi;
    NX_Count.surv := NX_Count.surv + 1; return [ "survive", "" ];
end;;
NX_Test := function( S0, W0 )
    local ad, S, W, E, W2, ex, cands, seenkeys, pcgsS, P, N, idx, type, Phi, elab, key, g, t, n, T, ok, a, asize, rt, left, r, info, Emain, moveS, dec, l1;
    NX_Count.groups := NX_Count.groups + 1; t := Runtime();
    ad := V5_Adapt( S0, W0 ); S := ad.S; W := ad.W; E := Centralizer( S, W );
    W2 := V5_W2( S, W );
    cands := V5_Candidates( S, W, W2, E, ad.k0, ad.n );
    seenkeys := []; pcgsS := Pcgs( S ); left := [];
    for P in cands do
        if Size( P ) <= 9 then continue; fi;
        N := Normalizer( S, P ); idx := Index( N, P ); ex := not IsSubset( P, W );
        if ( ex and ( idx <> 3 or not IsSubset( N, W ) ) ) or idx = 1 or idx >= 81 or Size( P ) < idx^2 then continue; fi;
        if idx = 3 then type := "C3"; elif idx = 9 then if ForAny( GeneratorsOfGroup( N ), g -> not g^3 in P ) then type := "C9"; else type := "3^2"; fi;
        else type := V0_SylowType( N / P ); fi;
        if type = fail then continue; fi;
        Phi := FrattiniSubgroup( P ); elab := Size( Phi ) = 1;
        if Index( P, Phi ) < idx^2 then continue; fi;
        if elab then ok := IsSubset( P, Centralizer( S, P ) ); else ok := FS38_FaithfulOnFrattiniQuotient( N, P, Phi ); fi;
        if not ok then continue; fi;
        key := FS38_SubgroupKey( pcgsS, P ); if key in seenkeys then continue; fi;
        for g in RightTransversal( S, N ) do AddSet( seenkeys, FS38_SubgroupKey( pcgsS, ConjugateSubgroup( P, g ) ) ); od;
        if idx >= 9 and not V4_ModuleTest( N, P, Phi, idx, type ) then continue; fi;
        if idx = 3 and N <> S and T1_Small32( N, P ) and not SM_IsPossible( S, N, P ) then NX_Count.t1c := NX_Count.t1c + 1; continue; fi;
        a := fail;
        if elab then
            n := RankPGroup( P ); ok := true;
            if IsBound( FS38_GLAdmissible[n] ) and ( FS38_GLTableTypes[n] = fail or type in FS38_GLTableTypes[n] ) then
                T := GeneratorsOfGroup( FS38_AutSMatrices( S, P, N ) );
                if type = "C3" then ok := FS38_JordanSig( First( T, x -> Order( x ) = 3 ) ) in FS38_GLJordan[n].( type );
                elif type = "3^2" then ok := ForAny( FS38_GLAdmissibleMats[n], T0 -> Length( T0 ) >= 2 and FS38_ModuleConjugator( T0, T ) <> fail ); fi;
            fi;
        else
            if idx = 3 then
                if RankPGroup( P ) >= V5_MAXD and V0_Greedy( N, P ) then continue; fi;
                if V5_ColourReject( N, P, [] ) or V5_ColourReject( N, P, FS38_CHARS( P ) ) then continue; fi;
            fi;
            if FS39_EC_EarlyOrig( P, type ) then continue; fi;
            NX_Time.cands := NX_Time.cands + Runtime() - t; t := Runtime();
            a := V5_Aut( P );
            if IsBound( a.deferred ) then NX_Count.deferred := NX_Count.deferred + 1; asize := fail; ok := true;
            else asize := a.size; ok := asize <> 3^LogInt( asize, 3 ) and asize mod V0_RequiredDivisor( type ) = 0; fi;
            if ok and asize <> fail then rt := FS38_RadicalTestGL( P, N, Phi, a ); ok := rt[1] and ( type = "C3" or type[1] = 'C' or not IsSolvableGroup( rt[2] ) ); fi;
            NX_Time.aut := NX_Time.aut + Runtime() - t; t := Runtime();
        fi;
        if ok then Add( left, rec( E := P, N := N, order := Size( P ), index := idx, type := type, elab := elab, extra := ex, aut := a ) ); fi;
    od;
    NX_Time.cands := NX_Time.cands + Runtime() - t; t := Runtime();
    info := List( left, r -> [ LogInt( r.order, 3 ), r.index, r.elab, IsNormal( S, r.E ) ] );
    r := rec( S := S, W := W, E := E, left := left, cands := info );
    a := V5_Aut( E ); Emain := rec( E := E, N := S, order := Size( E ), index := 3, type := "C3", elab := Size( FrattiniSubgroup( E ) ) = 1, extra := false, aut := a, main := true );
    NX_Time.autE := NX_Time.autE + Runtime() - t; t := Runtime();
    a := V5_Aut( S ); r.autS := a; moveS := IsBound( a.deferred ) or ( a.size <> 3^LogInt( a.size, 3 ) and not V0_HyperplaneFixed( S, E, a ) );
    NX_Time.autS := NX_Time.autS + Runtime() - t;
    dec := NX_Decide( S, left, Emain, a, moveS ); r.status := dec[1]; r.reason := dec[2]; r.t1 := "-";
    if r.status = "survive" then
        # rule (T1): non-normal candidates that can only be small with V_P = 3^2 belong to the lists (3), (5); would S be rejected without them?
        t := Runtime();
        l1 := Filtered( left, r -> r.index <> 3 or IsNormal( S, r.E ) or not T1_Small32( r.N, r.E ) );
        if Length( l1 ) < Length( left ) then dec := NX_Decide( S, l1, Emain, a, moveS ); if dec[1] = "reject" then r.t1 := dec[2]; NX_Count.t1 := NX_Count.t1 + 1; fi; fi;
        NX_Time.t1 := NX_Time.t1 + Runtime() - t;
    fi;
    Add( left, Emain );
    return r;
end;;
