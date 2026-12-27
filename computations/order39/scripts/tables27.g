#############################################################################
##
##  tables27.g   Automizer candidates for an elementary abelian subgroup P of
##               order 3^6 with |Out_S(P)| = 27, from data/gl6_27_table.g
##               (scripts/gl6_27_tables.g).  To be read after
##               ../order38/scripts/stage2.g.
##
##  FS39_Stage2Candidates( S, P ) is the candidates function of Stage 2:
##  these candidates for such P, FS38_Stage2Candidates( S, P ) otherwise.
##
Read( FS39_Path( "data/gl6_27_table.g" ) );
Read( FS39_Path( "scripts/pattern32.g" ) );
Read( FS39_Path( "scripts/pclass2_a2.g" ) );
Read( FS39_Path( "scripts/transvection.g" ) );
if not IsBound( FS39_USE_CYCLIC9 ) then FS39_USE_CYCLIC9 := true; fi;
Read( FS39_Path( "scripts/pclass2_a1.g" ) );
Read( FS39_Path( "scripts/closures32.g" ) );
Read( FS39_Path( "scripts/flag_closures.g" ) );
Read( FS39_Path( "scripts/e3std7.g" ) );
Read( FS39_Path( "scripts/c9e5.g" ) );
FS39_Tables27 := List( GLTABLE39_27_6, r -> rec( Ttype := r.Ttype,
    Tmats := List( r.Tmats, m -> ImmutableMatrix( GF( 3 ), m * One( GF( 3 ) ) ) ),
    cands := List( r.cands, c -> List( c.gens, m -> ImmutableMatrix( GF( 3 ), m * One( GF( 3 ) ) ) ) ),
    descs := List( r.cands, c -> c.desc ) ) );

# A matrix g with g^-1 a_i g = c_i for the generators a_i = T0mats[i] of the
# group T0 of the table and suitable generators c_i of the group Tm of order
# 27, or fail if T0 and Tm are not conjugate in GL_6(3): T0 and Tm are
# conjugate iff for some isomorphism a_i -> c_i the two modules are
# isomorphic.  For T0 = 3^3 (the Sylow 3-subgroup of SL_2(27), on whose
# non-trivial elements the normalizer GL_2(27) is transitive) c_1 may be
# fixed; for T0 = 3^{1+2}_+ all pairs of non-central generators are tried,
# after a comparison of Jordan signatures.
FS39_Conjugator27 := function( type, T0mats, Tm )
    local F3, M1, els, c1, c2, c3, try, ZT, s1, s2, s12, s0, g;
    F3 := GF( 3 );
    if Size( Tm ) <> 27 then return fail; fi;
    M1 := GModuleByMats( T0mats, F3 );
    try := function( cs )
        local M2, X;
        M2 := GModuleByMats( cs, F3 );
        X := MTX.IsomorphismModules( M1, M2 );
        if X = fail then return fail; fi;
        if ForAll( [ 1 .. Length( cs ) ], i -> X^-1 * T0mats[i] * X = cs[i] ) then return ImmutableMatrix( F3, X ); fi;
        if ForAll( [ 1 .. Length( cs ) ], i -> X * T0mats[i] * X^-1 = cs[i] ) then return ImmutableMatrix( F3, X^-1 ); fi;
        Error( "unexpected convention of MTX.IsomorphismModules" );
    end;
    if type = "3^3" then
        if not IsElementaryAbelian( Tm ) then return fail; fi;
        els := Filtered( Elements( Tm ), x -> not IsOne( x ) );
        s0 := FS38_JordanSig( T0mats[1] );
        if ForAny( els, x -> FS38_JordanSig( x ) <> s0 ) then return fail; fi;
        c1 := els[1];
        for c2 in els do
            if c2 in Group( c1 ) then continue; fi;
            for c3 in els do
                if c3 in Group( c1, c2 ) then continue; fi;
                g := try( [ c1, c2, c3 ] );
                if g <> fail then return g; fi;
            od;
        od;
        return fail;
    elif type = "3^{1+2}_+" then
        if IsAbelian( Tm ) or Exponent( Tm ) <> 3 then return fail; fi;
        ZT := Centre( Tm );
        els := Filtered( Elements( Tm ), x -> not x in ZT );
        s1 := FS38_JordanSig( T0mats[1] ); s2 := FS38_JordanSig( T0mats[2] ); s12 := FS38_JordanSig( T0mats[1] * T0mats[2] );
        for c1 in els do
            if FS38_JordanSig( c1 ) <> s1 then continue; fi;
            for c2 in els do
                if c2 in ClosureGroup( ZT, c1 ) or FS38_JordanSig( c2 ) <> s2 or FS38_JordanSig( c1 * c2 ) <> s12 then continue; fi;
                g := try( [ c1, c2 ] );
                if g <> fail then return g; fi;
            od;
        od;
        return fail;
    fi;
    return fail;
end;

# the candidates for P (lists of automorphisms of P, conjugated so that
# Aut_S(P) is their Sylow 3-subgroup); [] if Aut_S(P) is not conjugate to the
# group T of the table; fail if P is not of this kind
FS39_TableCandidates27 := function( S, P )
    local N, type, Tmat, r, gmat, pcgs, res, H, mats;
    if Size( P ) <> 3^6 or not IsElementaryAbelian( P ) then return fail; fi;
    N := Normalizer( S, P );
    if Index( N, P ) <> 27 then return fail; fi;
    type := FS38_SylowType( N / P );
    if type = fail then return []; fi;
    if not type in [ "3^3", "3^{1+2}_+" ] then return fail; fi;
    Tmat := FS38_AutSMatrices( S, P, N );
    r := First( FS39_Tables27, r -> r.Ttype = type );
    gmat := FS39_Conjugator27( type, r.Tmats, Tmat );
    if gmat = fail then return []; fi;
    pcgs := Pcgs( P ); res := [];
    for H in r.cands do
        mats := List( H, m -> gmat^-1 * m * gmat );
        Add( res, List( mats, m -> GroupHomomorphismByImagesNC( P, P, pcgs, List( [ 1 .. 6 ], i -> PcElementByExponentsNC( pcgs, List( m[i], IntFFE ) ) ) ) ) );
    od;
    return res;
end;

# P = 3^{1+6}_+ (extraspecial of order 3^7 and exponent 3).  Out(P) =
# CSp_6(3) acts faithfully on P/Z(P) = GF(3)^6, so an automizer candidate
# for P (a subgroup H of Out(P) with the Sylow 3-subgroup T = Out_S(P) and a
# strongly 3-embedded subgroup) is, in this action, a subgroup of GL_6(3)
# of the kind tabulated in ../order38/data for the elementary abelian
# subgroups of rank 6 (gl6_c3_table.g, gl6_3x3_table.g: the classes of T of
# order 3 and of elementary abelian T of order 9 in GL_6(3) with their
# candidates).  If T, acting on P/Z(P), is not conjugate in GL_6(3) to the
# group T of a row with candidates, P has no automizer candidate.  The
# generic method of the package cannot decide this (the perfect subgroups
# of CSp_6(3), of order 18341406720, are out of reach).
# Returns true (no candidate), or false (not decided here).
FS39_ExtraspecialExcluded := function( S, P )
    local N, type, pcgsQ, mats, Tmat, r, gmat;
    if Size( P ) <> 3^7 or not FS39_IsExtraspecialPlus( P ) then return false; fi;
    if not IsBound( FS38_GLTables[6] ) then return false; fi;
    N := Normalizer( S, P );
    if N = P then return true; fi;
    type := FS38_SylowType( N / P );
    if type = fail then return true; fi;
    if not type in [ "C3", "3^2" ] then return false; fi;
    if FS38_GLTableTypes[6] <> fail and not type in FS38_GLTableTypes[6] then return false; fi;
    pcgsQ := ModuloPcgs( P, Center( P ) );
    mats := List( GeneratorsOfGroup( N ), g -> ImmutableMatrix( GF( 3 ), List( pcgsQ, x -> ExponentsOfPcElement( pcgsQ, x^g ) ) * One( GF( 3 ) ) ) );
    Tmat := Group( mats, IdentityMat( 6, GF( 3 ) ) );
    if Size( Tmat ) <> Index( N, P ) then return false; fi;
    for r in FS38_GLTables[6] do
        if Size( r.T ) <> Size( Tmat ) then continue; fi;
        if Size( Tmat ) = 3 then
            gmat := FS38_CyclicConjugator( r.Tmats[1], First( GeneratorsOfGroup( Tmat ), x -> not IsOne( x ) ) );
        else
            gmat := FS38_ModuleConjugator( r.Tmats, GeneratorsOfGroup( Tmat ) );
        fi;
        if gmat = fail then continue; fi;
        # T is conjugate to the group of this row
        if IsBound( r.closures ) then return Length( r.closures ) = 0 and ( not IsBound( r.cands ) or Length( r.cands ) = 0 ); fi;
        return Length( r.cands ) = 0;
    od;
    return true;
end;

FS39_Stage2Candidates := function( S, P )
    local r;
    r := FS39_TableCandidates27( S, P );
    if r <> fail then return r; fi;
    # (9 December 2026) an elementary abelian P of order 3^7 with Aut_S(P) = 3^2 acting as P1 + P2 + F, e.g. the
    # class of E = 3^7 in Syl_3(Alt(21)): the 32 candidates of validation/known4_a6 (e3std7.g)
    r := FS39_E3Std7Candidates( S, P );
    if r <> fail then return r; fi;
    # an abelian P with Out_S(P) = 3^2 whose subgroups of order 3 have
    # Jordan types which no automizer allows (pattern32.g)
    r := FS39_Pattern32Candidates( S, P );
    if r <> fail then return r; fi;
    # a subgroup of index 9 of a group of p-class 2 (pclass2_a2.g)
    r := FS39_PClass2A2Candidates( S, P );
    if r <> fail then return r; fi;
    # a subgroup of index 3 of a group of p-class 2, not elementary abelian (pclass2_a1.g)
    if IsBound( FS39_USE_A1 ) and FS39_USE_A1 then
        r := FS39_PClass2A1Closures( S, P );
        if r <> fail then return r; fi;
    fi;
    # an elementary abelian P of rank >= 7 with Out_S(P) generated by a transvection (transvection.g)
    r := FS39_TransvectionClosures( S, P );
    if r <> fail then return r; fi;
    if FS39_Transvection32Excluded( S, P ) then return []; fi;
    # (8 December 2026) Out_S(P) = 3^2 with an element acting as a transvection on P/Phi(P), or on Omega_1(P)
    # for abelian P (transvection.g; r4c3.246994975, .246995025: P = C9 x 3^5); FS39_USE_TRANSV32S := false
    # switches it off
    if ( not IsBound( FS39_USE_TRANSV32S ) or FS39_USE_TRANSV32S ) and FS39_Transvection32SectionExcluded( S, P ) then return []; fi;
    # (9 December 2026) P = C9 x 3^r (r <= 5) abelian with Out_S(P) = 3^2 quadratic on Omega_1(P)/Agemo_1(P) but not
    # on P/Phi(P) (transvection.g; validation/incomplete_r3c3: r3c3.367883); FS39_USE_QUADC9 := false switches it off
    if ( not IsBound( FS39_USE_QUADC9 ) or FS39_USE_QUADC9 ) and FS39_QuadraticC9Excluded( S, P ) then return []; fi;
    # (13 December 2026) the other P = C9 x 3^5 with Out_S(P) = 3^2, where the package stops (|GL_1(3) x GL_5(3)| is
    # above perfectBound): the candidates through M11 and through the stabilizers of the Out_S(P)-invariant lines and
    # hyperplanes of Omega_1(P)/Agemo_1(P) (c9e5.g; validation/p9_29515/notes.md); FS39_USE_C9E5 := true switches it on
    r := FS39_C9E5Candidates( S, P );
    if r <> fail then return r; fi;
    if FS39_TransvectionCyclicExcluded( S, P ) then return []; fi;
    # a non-abelian P with Out_S(P) cyclic of order 9 on P/Phi(P) of dimension <= 6 not acting as a single
    # Jordan block of size 6 (transvection.g, Lemma l:c9 of the addendum; on by default since 23 November
    # 2026, 14:50 UTC, after validation/cyclic9/check.txt; FS39_USE_CYCLIC9 := false switches it off)
    if IsBound( FS39_USE_CYCLIC9 ) and FS39_USE_CYCLIC9 and FS39_CyclicJordanExcluded( S, P ) then return []; fi;
    if FS39_ExtraspecialExcluded( S, P ) then
        Info( InfoFusionSystems, 1, "3^{1+6}_+: Out_S(P) is not conjugate in GL_6(3) to the Sylow 3-subgroup of a group with a strongly 3-embedded subgroup (tables): no automizer candidate" );
        return [];
    fi;
    r := FS38_Stage2Candidates( S, P );
    if r <> fail then return r; fi;
    # a non-abelian P with |Out_S(P)| = 3 for which FS38_LayerClosures gives up: the t-closures
    # through the fixed-point flag of O_3(Out(P)) on P/Phi(P) (flag_closures.g; only if
    # FS39_USE_FLAG is true, the default since 22 November 2026; otherwise the package's
    # FS_CyclicClosures as before)
    if IsBound( FS39_USE_FLAG ) and FS39_USE_FLAG = true then
        r := FS39_FlagClosures( S, P );
        if r <> fail then return r; fi;
    fi;
    # a non-abelian P with Out_S(P) = 3^2 and a large Out(P): the closures O^{3'}(A) instead of all
    # candidates A (closures32.g; only if FS39_USE_CLOSURES32 is true, the default since 22 November
    # 2026, otherwise fail)
    return FS39_Closures32( S, P );
end;
