#############################################################################
##
##  stage2.g   Stage 2 (the enumeration of Parker and Semeraro) for a group
##             of order 3^9 of a family: FS_AllFusionSystemsSetup and
##             FS_FusionSystemsForBorel of the package with the candidates of
##             Stage 1a (FS38_Cheap) as proto-essential candidates and the
##             automizer candidates of ../order38/scripts (the GL_n(3)
##             tables, n <= 6, for elementary abelian subgroups; the layer
##             closures; the package methods otherwise) and of
##             scripts/tables27.g (elementary abelian subgroups of order
##             3^6 with |Out_S| = 27; the exclusion of 3^{1+6}_+).  Aut(X) is
##             written down for X = 3^{1+6}_+ (extraspecial.g) and for
##             S = UT_3(27) (aut_heisenberg27.g).
##
##  FS39_Stage2 is FS38_Stage2Ckpt of ../order38/scripts/stage2_ckpt.g with
##  the generators of the systems added: the checkpoint has, after each
##  description line "F: ...", a line "D: ..." with the data of
##  FS39_SystemData, and FS39_RunStage2 writes
##     logs/stage2_<label>.log, logs/stage2_<label>_ckpt.txt,
##     logs/stage2_<label>_result.log    (label;number of systems;ms;descriptions[;INCOMPLETE])
##     data/systems/<label>.g            (if there are systems)
##  for the group <label> = r<rank>c<pclass>.<index>.
##
##  usage: gap -q -b -l ";<repo>/gap" scripts/stage2.g -c 'FS39_RunStage2( 2, 8, 3 ); QUIT;'
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/common.g" ) );
Read( Concatenation( FS39_REPO, "/order38/scripts/stage2_ckpt.g" ) );
# (the candidates for elementary abelian subgroups of order 3^6 with |Out_S| = 27)
Read( FS39_Path( "scripts/tables27.g" ) );
# three filters before the setup (scripts/e34.g, 7 December 2026; FS39_USE_E34, see FS39_Stage2):
# candidates P of order 3^7 with |Z(P)| = 3^5, |Phi(P)| = 3 and |N_S(P) : P| = 9 (P = 3^{1+2}_+ x 3^4
# and the like), abelian candidates C9 x 3^4 with |N_S(P) : P| = 9, and elementary abelian candidates
# without automizer candidates in the GL_n(3) tables
Read( FS39_Path( "scripts/e34.g" ) );
# the SL_2(9) centre test (scripts/sl29.g, 13 December 2026; FS39_USE_SL29, see FS39_Stage2)
Read( FS39_Path( "scripts/sl29.g" ) );
# the tests of FS38_LayerClosures through the matrices of the layer action, before the quotient
# Out(P)/O_3(Out(P)) (scripts/layer_matrix.g, 29 November 2026; the same results; FS39_LAYER_MATRIX)
Read( FS39_Path( "scripts/layer_matrix.g" ) );
# (Aut(S) for S = UT_3(27), which autpgrp cannot compute)
Read( FS39_Path( "scripts/aut_heisenberg27.g" ) );
# candidates which cannot be essential on a group of p-class 2 (pclass2/notes.md)
Read( FS39_Path( "scripts/pclass2_filter.g" ) );
FS39_AutHandleHookExtraspecial := FS_Options.autHandleHook;
FS_Options.autHandleHook := function( X )
    if Size( X ) = 3^9 and FS39_IsUT327( X ) then return FS39_SetAutHandleHeisenberg( X ); fi;
    return FS39_AutHandleHookExtraspecial( X );
end;

# the U-test (scripts/utest.g) between the automizer candidates and the Borel subgroups; on since
# 19 November 2026, 11:55 UTC, after the checks of work/utest_check*.txt (it rejects none of the 19
# groups with systems tried, of orders 3^8 and 3^9, and holds for r7c3.12 and r7c3.14, as proved in
# r7c3_notes.md); set FS39_USE_UTEST := false before reading this file to switch it off
Read( FS39_Path( "scripts/utest.g" ) );
if not IsBound( FS39_USE_UTEST ) then FS39_USE_UTEST := true; fi;
# the U-test with the bound for incomplete classes already before the Borel loop (see the borelFilter
# hook in FS39_Stage2; 29 November 2026, about 09:00 UTC)
if not IsBound( FS39_U_EARLY ) then FS39_U_EARLY := true; fi;
# Out(P) through a smaller permutation representation of the model of Aut(P) when the model has
# degree above 1000 (scripts/outdata_smaller.g; the package's natural homomorphism did not finish
# for pc2fibre.235, .1750, .1855, .1920); on by default since 23 November 2026, 05:00 UTC; set
# FS39_USE_OUTDATA_SMALLER := false before reading this file to switch it off
if not IsBound( FS39_USE_OUTDATA_SMALLER ) then FS39_USE_OUTDATA_SMALLER := true; fi;
if FS39_USE_OUTDATA_SMALLER then Read( FS39_Path( "scripts/outdata_smaller.g" ) ); fi;
# Aut(P) and Out(P) of P = 3^{1+2}_+ x 3^k (exponent 3) transported from the first such subgroup of the same
# order in the GAP process (scripts/autcache.g, 9 December 2026; on by default from 08:21 UTC on 9 December
# 2026, after the checks of validation/autcache/README.md).  The hook comes after those of extraspecial.g and
# of the UT_3(27) hook above.  FS39_AUTCACHE := false before reading this file switches it off.
if not IsBound( FS39_AUTCACHE ) then FS39_AUTCACHE := true; fi;
Read( FS39_Path( "scripts/autcache.g" ) );
if not IsBound( FS39_UResult ) then FS39_UResult := fail; fi;
# FS39_BorelFilter( S, proto, classcands ): fail, or a function ( S, Kbar ) -> true/false for the borelFilter hook of the
# setup (necessary conditions for Out_F(S)); not used for the order 3^9, see ../../order310/scripts/borels.g
if not IsBound( FS39_BorelFilter ) then FS39_BorelFilter := fail; fi;
# rule (R3a) of Stage 1a and of the filters only with the characteristic check (scripts/r3a_rule.g,
# from 23 November 2026, about 10:00 UTC; read last, after every file which reads reduce.g)
Read( FS39_Path( "scripts/r3a_rule.g" ) );

# For the check of incomplete results in FS39_Stage2: the automizer candidates
# of each Aut(S)-class of proto-essential subgroups (one call of
# ProtoEssentialAutomizerCandidates per class in FS_AllFusionSystemsSetup) are
# recorded with their number and whether their enumeration was complete
# (FS_Diagnostics.incomplete set during the call).  The wrapper changes no
# computation and no random source.  (From 19 November 2026.)
# (9 December 2026) FS39_PEC_EARLY (on by default from 07:31 UTC on 9 December 2026): the
# fusion-pattern test of scripts/pattern32.g is made before the call, which computes Aut(P) and Out(P)
# first; if it leaves no candidate, the result is [] at once.  FS39_Stage2Candidates (tables27.g) gives
# [] for these P through the same test, after Out(P) (FS39_TableCandidates27 does not apply to them:
# |N_S(P) : P| = 9; the elementary abelian P of order 3^7 of e3std7.g are left to the call).  The
# closure of ProtoEssentialSubgroups adds back classes excluded by pattern32.g before the setup; for
# the q425 groups of r4c3 these were two classes of 3^{1+2} x 3^4 with 16 s of Out(P) each
# (validation/flag_check_once/README.md).  FS39_PEC_EARLY := false before reading this file switches it off.
if not IsBound( FS39_PEC_EARLY ) then FS39_PEC_EARLY := true; fi;
FS39_PECEarlyNone := function( S, P )
    if not IsBound( FS39_Pattern32Candidates ) then return false; fi;
    if IsElementaryAbelian( P ) and Size( P ) = 3^7 then return false; fi;
    return FS39_Pattern32Candidates( S, P ) = [];
end;
if not IsBound( FS39_PECOriginal ) then
    FS39_PECRecord := [];
    FS39_PECOriginal := ProtoEssentialAutomizerCandidates;
    MakeReadWriteGlobal( "ProtoEssentialAutomizerCandidates" );
    ProtoEssentialAutomizerCandidates := function( arg )
        local before, r;
        before := FS_Diagnostics.incomplete;
        FS_Diagnostics.incomplete := false;
        if FS39_PEC_EARLY and FS39_PECEarlyNone( arg[1], arg[2] ) then
            Info( InfoFusionSystems, 1, "stage2.g: |P| = ", Size( arg[2] ), ": no automizer candidate by the fusion-pattern test (pattern32.g), before Out(P)" );
            r := [];
        else
            r := CallFuncList( FS39_PECOriginal, arg );
        fi;
        Add( FS39_PECRecord, rec( P := arg[2], incomplete := FS_Diagnostics.incomplete, count := FS_CandCount( r ), cands := r ) );
        FS_Diagnostics.incomplete := before or FS_Diagnostics.incomplete;
        return r;
    end;
    MakeReadOnlyGlobal( "ProtoEssentialAutomizerCandidates" );
fi;
# The last result of ProtoEssentialSubgroups (the Aut(S)-classes of the setup, whose representatives
# are the subgroups recorded in FS39_PECRecord), for the U-test with incomplete classes after the setup
# (29 November 2026).  The wrapper changes no computation.
if not IsBound( FS39_ProtoOriginal ) then
    FS39_ProtoRecord := fail;
    FS39_ProtoOriginal := ProtoEssentialSubgroups;
    MakeReadWriteGlobal( "ProtoEssentialSubgroups" );
    ProtoEssentialSubgroups := function( arg )
        local r;
        r := CallFuncList( FS39_ProtoOriginal, arg );
        if not IsBound( FS39_ProtoRecords ) or not IsList( FS39_ProtoRecords ) then FS39_ProtoRecords := []; fi;
        Add( FS39_ProtoRecords, r );
        FS39_ProtoRecord := r;
        return r;
    end;
    MakeReadOnlyGlobal( "ProtoEssentialSubgroups" );
fi;

# Is there a non-trivial subgroup W, characteristic in S, inside every member of protos and
# characteristic in each?  (The test of FS_CharacteristicSubgroupTest, which first lists all
# Aut(S)-invariant subgroups of the largest Aut(S)-invariant subgroup C inside the intersection:
# far too many when C is large and Aut(S) acts on it with a small image.)  Here the obvious
# characteristic subgroups of S inside C are tried first (C, Z(C), C', Phi(C), Omega_1(Z(C)) and
# the intersections of C with Z(S), Phi(S), S'); the full test only if |C| <= 3^5.  Returns
# true or false (false also when undecided).
FS39_PostCharTest := function( protos, S )
    local Q, P, C, W;
    Q := S;
    for P in protos do Q := Intersection( Q, P ); od;
    if Size( Q ) = 1 then return false; fi;
    C := FS_LargestInvariantSubgroup( Core( S, Q ), GeneratorsOfGroup( FS_AutHandle( S ).group ) );
    if Size( C ) = 1 then return false; fi;
    for W in [ C, Centre( C ), DerivedSubgroup( C ), FrattiniSubgroup( C ), Omega( Centre( C ), PrimePGroup( S ) ),
               Intersection( C, Centre( S ) ), Intersection( C, FrattiniSubgroup( S ) ), Intersection( C, DerivedSubgroup( S ) ) ] do
        if Size( W ) > 1 and ForAll( protos, P -> FS_IsCharacteristicIn( P, W ) ) then return true; fi;
    od;
    if Size( C ) <= PrimePGroup( S )^5 then return FS_CharacteristicSubgroupTest( protos, S ); fi;
    return false;
end;

# the fusion system F on S as a record of integers (exponent vectors with
# respect to the pcgs of S): autS = the images of Pcgs(S) under generators
# of a complement of Inn(S) in Aut_F(S); ess = for the stored essential
# subgroups E their generators and the images of these under generators of
# the stored automizer.  FS39_SystemFromData rebuilds the fusion system.
FS39_SystemData := function( F )
    local S, pcgsS, d, i, E, gens, ex;
    S := F!.S; pcgsS := Pcgs( S );
    ex := x -> ExponentsOfPcElement( pcgsS, x );
    d := rec( autS := List( F!.autSgens, a -> List( pcgsS, x -> ex( ImagesRepresentative( a, x ) ) ) ), ess := [] );
    for i in [ 1 .. Length( F!.ess ) ] do
        E := F!.ess[i];
        gens := FS_PcgsOf( E );
        Add( d.ess, rec( gens := List( gens, ex ),
                         auts := List( F!.essauts[i], a -> List( gens, x -> ex( ImagesRepresentative( a, x ) ) ) ) ) );
    od;
    return d;
end;
FS39_DataString := function( d )
    return Filtered( String( d ), c -> c <> ' ' and c <> '\n' );
end;
FS39_SystemFromData := function( S, d )
    local pcgsS, el, autS, ess, auts, e, E, gens;
    pcgsS := Pcgs( S );
    el := v -> PcElementByExponentsNC( pcgsS, v );
    autS := List( d.autS, imgs -> GroupHomomorphismByImagesNC( S, S, AsList( pcgsS ), List( imgs, el ) ) );
    ess := []; auts := [];
    for e in d.ess do
        gens := List( e.gens, el );
        E := SubgroupNC( S, gens );
        Add( ess, E );
        Add( auts, List( e.auts, imgs -> GroupHomomorphismByImagesNC( E, E, gens, List( imgs, el ) ) ) );
    od;
    return FusionSystem( S, autS, ess, auts );
end;

# The Borel subgroups are lifted to Aut(S) only when they are used
# (FS_Options.lazyBorels): for r6c4.8 the 8524 lifted subgroups of the
# permutation model of Aut(S) exceeded 4 GB.  The key of a Borel subgroup in
# the checkpoint (as FS76_BorelKey of ../order76/scripts/stage2.g): for a
# class read from a list kept in a file (data/borels) a fingerprint of the
# matrices on S/Phi(S) stored there, the same in every process; for a
# record not lifted yet the order, the abelian invariants and a fingerprint
# of the generators of its image in Aut(S)/O_3(Aut(S)); otherwise the order
# and the abelian invariants (FS38_BorelKey).
FS_Options.lazyBorels := true;
# (29 November 2026) the subsystem restrictions of the Borel loop up to 256 choices of overgroup automizers
# (package default 64). Above the bound the package skipped them and could fall back to the lattice of all
# p'-subgroups of a large group: helper B's r4c4.436690, 436691, 436699, 436700 went over 6 GB that way, and
# took 316-1045 s and about 0.5 GB with the bound 256. The restriction groups are the package's own bound,
# so only the cost changes; the nine groups with systems give the same 90 systems (validation/subsystem_bound/).
if not IsBound( FS39_SUBSYSTEM_BOUND ) then FS39_SUBSYSTEM_BOUND := 256; fi;
FS_Options.subsystemBound := FS39_SUBSYSTEM_BOUND;
FS39_BorelKey := function( b )
    local hash, a, x, e, G, ai;
    if IsBound( b.fmats ) then
        hash := 13;
        for a in b.fmats do
            for x in a do for e in x do hash := ( hash * 1000003 + e + 1 ) mod 2305843009213693951; od; od;
            hash := ( hash * 1000003 + 12345 ) mod 2305843009213693951;
        od;
        return Concatenation( String( b.size ), " M", String( hash ) );
    elif IsBound( b.bar ) and not IsBound( b.gens ) then
        G := b.bar;
        ai := AbelianInvariants( G );
        if Length( ai ) = 0 then ai := [ 1 ]; fi;
        hash := 11;
        for a in GeneratorsOfGroup( G ) do
            for e in ListPerm( a, LargestMovedPoint( G ) ) do hash := ( hash * 1000003 + e ) mod 2305843009213693951; od;
            hash := ( hash * 1000003 + 12345 ) mod 2305843009213693951;
        od;
        return Concatenation( String( Size( G ) ), " ", JoinStringsWithSeparator( List( ai, String ), "," ), ":L", String( hash ) );
    fi;
    return FS38_BorelKey( b );
end;

FS39_ReadCheckpoint := function( ckfile, hdr, keys )
    local done, lines, k, w, i, n, j, descs, data;
    done := [];
    if not IsReadableFile( ckfile ) then return fail; fi;
    lines := SplitString( StringFile( ckfile ), "\n" );
    if Length( lines ) = 0 or lines[1] <> hdr then return fail; fi;
    k := 2;
    while k <= Length( lines ) do
        w := SplitString( lines[k], " " );
        if Length( w ) <> 7 or w[1] <> "B" then break; fi;
        i := Int( w[2] );
        if i = fail or i > Length( keys ) or Concatenation( w[3], " ", w[4] ) <> keys[i] then return fail; fi;
        n := Int( w[5] );
        if k + 2 * n + 1 > Length( lines ) or lines[ k + 2 * n + 1 ] <> Concatenation( "E ", w[2] ) then break; fi;
        descs := []; data := [];
        for j in [ 1 .. n ] do
            if Length( lines[ k + 2 * j - 1 ] ) < 3 or lines[ k + 2 * j - 1 ]{ [ 1 .. 3 ] } <> "F: "
               or Length( lines[ k + 2 * j ] ) < 3 or lines[ k + 2 * j ]{ [ 1 .. 3 ] } <> "D: " then return done; fi;
            Add( descs, lines[ k + 2 * j - 1 ]{ [ 4 .. Length( lines[ k + 2 * j - 1 ] ) ] } );
            Add( data, lines[ k + 2 * j ]{ [ 4 .. Length( lines[ k + 2 * j ] ) ] } );
        od;
        done[i] := rec( descs := descs, data := data, incomplete := w[6] = "1", ms := Int( w[7] ) );
        k := k + 2 * n + 2;
    od;
    return done;
end;

# The random sources are reset before the setup, so that a run which is
# continued from its checkpoint finds the Borel subgroups in the same order.
# FS39_SEED (default 1) may be set to another value before the run: for two
# groups of rank 6 the enumeration of the Borel subgroups, which takes about
# a minute from most states of the random sources, did not finish in 40
# minutes with the seed 1 (a randomised routine for permutation groups).
if not IsBound( FS39_SEED ) then FS39_SEED := 1; fi;

FS39_Stage2 := function( S, name, logfile, ckfile )
    local log, t, cheap, opts, d, inc, msgs, descs, data, keys, hdr, done, ck, i, k, b, tb, res, di, ms, nb, rej, pf, pec, uold, ures, ur, ulim;
    log := function( arg )
        local out;
        out := OutputTextFile( logfile, true ); SetPrintFormattingStatus( out, false );
        CallFuncList( AppendTo, Concatenation( [ out ], arg, [ "\n" ] ) );
        CloseStream( out );
    end;
    PrintTo( logfile, "" );
    log( "# Stage 2 for ", name );
    t := Runtime();
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then
        if PClassPGroup( S ) = 2 and IsBound( FS39_UnfilteredCandidates ) then
            log( "# (p-class 2: the candidates of Stage 1a are restricted by Lemmas 1, 4, 9 of pclass2/notes.md, scripts/pclass2_filter.g)" );
        fi;
        log( "# Stage 1a rejects the group: ", cheap.reason, "\n# 0 fusion systems\nDONE" );
        return rec( incomplete := false, descriptions := [], data := [], time := Runtime() - t, nborel := 0, rejectedByCompleteTest := 0 );
    fi;
    log( "# ", Length( cheap.cands ), " candidate essential subgroups from Stage 1a, orders ", List( cheap.cands, c -> c.order ) );
    if PClassPGroup( S ) = 2 and IsBound( FS39_UnfilteredCandidates ) then
        log( "# (p-class 2: the candidates of Stage 1a are restricted by Lemmas 1, 4, 9 of pclass2/notes.md, scripts/pclass2_filter.g)" );
    fi;
    # candidates excluded by the fusion-pattern test (scripts/pattern32.g), and
    # the rules (R3a), (R3), (R3') of Stage 1a applied to the others
    pf := FS39_Pattern32Filter( S, cheap );
    if pf <> fail then
        log( "# ", pf.log );
        if pf.status = "reject" then
            log( "# 0 fusion systems (", Runtime() - t, " ms)\nDONE" );
            return rec( incomplete := false, descriptions := [], data := [], time := Runtime() - t, nborel := 0, rejectedByCompleteTest := 0 );
        fi;
        cheap := pf.cheap;
    fi;
    # the candidates excluded by scripts/e34.g (order 3^7 with |Z(P)| = 3^5, |Phi(P)| = 3 and
    # |N_S(P) : P| = 9; abelian C9 x 3^4 with |N_S(P) : P| = 9; elementary abelian without table
    # candidates), and the rules (R3a), (R3), (R3') applied to the others (on by default from
    # 7 December 2026, 17:35 UTC; validation/e34/README.md)
    if FS39_USE_E34 then
        pf := FS39_E34Filter( S, cheap );
        if pf <> fail then
            log( "# ", pf.log );
            if pf.status = "reject" then
                log( "# 0 fusion systems (", Runtime() - t, " ms)\nDONE" );
                return rec( incomplete := false, descriptions := [], data := [], time := Runtime() - t, nborel := 0, rejectedByCompleteTest := 0 );
            fi;
            cheap := pf.cheap;
        fi;
    fi;
    # candidates which cannot be essential on a group of p-class 2 (scripts/pclass2_filter.g)
    pf := FS39_PClass2Filter( S, cheap );
    if pf <> fail then
        log( "# ", pf.log );
        if pf.status = "reject" then
            log( "# 0 fusion systems (", Runtime() - t, " ms)\nDONE" );
            return rec( incomplete := false, descriptions := [], data := [], time := Runtime() - t, nborel := 0, rejectedByCompleteTest := 0 );
        fi;
        cheap := pf.cheap;
    fi;
    # candidates excluded by the SL_2(9) centre lemma (scripts/sl29.g, validation/p9_6576/notes.md; 13 December
    # 2026): E' <= Z(E) = 3^3, |E : Z(E)| = 3^4, anisotropic commutator pencil, |N_S(E) : E| = 9, and N_S(E)
    # does not centralize Z(E) (or N_S(E)/E is cyclic)
    if IsBound( FS39_USE_SL29 ) and FS39_USE_SL29 = true then
        pf := FS39_SL29Filter( S, cheap );
        if pf <> fail then
            log( "# ", pf.log );
            if pf.status = "reject" then
                log( "# 0 fusion systems (", Runtime() - t, " ms)\nDONE" );
                return rec( incomplete := false, descriptions := [], data := [], time := Runtime() - t, nborel := 0, rejectedByCompleteTest := 0 );
            fi;
            cheap := pf.cheap;
        fi;
    fi;
    opts := rec( protoCandidates := List( cheap.cands, c -> c.E ), candidates := FS39_Stage2Candidates );
    FS_Diagnostics.incomplete := false; FS_Diagnostics.messages := [];
    FS_Diagnostics.rejectedByCompleteTest := 0;
    Reset( GlobalMersenneTwister, FS39_SEED ); Reset( GlobalRandomSource, FS39_SEED );
    if FS39_SEED <> 1 then log( "# random seed ", FS39_SEED ); fi;
    FS39_PECRecord := []; FS39_ProtoRecord := fail; FS39_ProtoRecords := [];
    if FS39_USE_UTEST then
        # the U-test of scripts/utest.g, after the automizer candidates and before the Borel
        # subgroups (through the borelFilter hook of the setup): if it holds, no saturated F on S
        # has O_3(F) = 1, and the setup is stopped (by the error FS39_UTEST_OK, caught here); if
        # the setup fails for another reason, it is repeated without the hook, so that the error
        # appears as before
        FS39_UResult := fail;
        opts.borelFilter := function( S, proto, classcands )
            local pr, ur;
            FS39_UResult := FS39_UTest( S, rec( proto := proto, classcands := classcands ), FS39_PECRecord );
            # (29 November 2026, FS39_U_EARLY) a class whose enumeration is incomplete is not among the
            # classes of proto, which the setup keeps for the Borel loop; the U-test with the bound of
            # FS39_UBoundIncomplete is then made here with the record of the setup's call whose class
            # representatives are the subgroups of FS39_PECRecord, as after the Borel loop below
            if ( FS39_UResult = fail or not FS39_UResult.ok ) and FS39_U_INCOMPLETE and FS39_U_EARLY
               and ForAny( FS39_PECRecord, x -> x.incomplete ) and IsList( FS39_ProtoRecords ) then
                pr := First( Reversed( FS39_ProtoRecords ), r -> Length( r.autreps ) = Length( FS39_PECRecord ) and
                        ForAll( FS39_PECRecord, x -> ForAny( r.autreps, P -> IsIdenticalObj( x.P, P ) ) ) );
                if pr <> fail then
                    ur := List( pr.autreps, P -> First( FS39_PECRecord, x -> IsIdenticalObj( x.P, P ) or x.P = P ) );
                    if ForAll( ur, x -> x <> fail ) then
                        ur := FS39_UTest( S, rec( proto := pr, classcands := List( ur, x -> x.cands ) ), FS39_PECRecord );
                        if ur <> fail and ur.ok then FS39_UResult := ur; fi;
                    fi;
                fi;
            fi;
            if FS39_UResult <> fail and FS39_UResult.ok then Error( "FS39_UTEST_OK" ); fi;
            if FS39_BorelFilter <> fail then return FS39_BorelFilter( S, proto, classcands ); fi;
            return fail;
        end;
        uold := BreakOnError; BreakOnError := false;
        ulim := GASMAN_LIMITS()[2];
        ures := CALL_WITH_CATCH( FS_AllFusionSystemsSetup, [ S, opts ] );
        BreakOnError := uold;
        Unbind( opts.borelFilter );
        if ures[1] then
            d := ures[2];
        elif FS39_UResult <> fail and FS39_UResult.ok then
            log( "# U-test (scripts/utest.g): ", FS39_UResult.reason, " (", FS39_UResult, "): U <> 1 for every saturated F on S, so O_3(F) <> 1" );
            log( "# 0 fusion systems (", Runtime() - t, " ms)\nDONE" );
            return rec( incomplete := false, descriptions := [], data := [], time := Runtime() - t, nborel := 0, rejectedByCompleteTest := 0 );
        else
            # (13 December 2026, helper A) a caught "reached the pre-set memory limit" error raises the limit of -o
            # (GAP doubles it), so the repeat below would run past the limit the process was started with (p9.33061:
            # 7.6 GiB under -o 4g); the error is raised again instead, which ends the process as it did before the
            # U-test hook, and the group goes the usual way of a Stage 2 run that ran out of memory
            if ulim > 0 and GASMAN_LIMITS()[2] > ulim then
                log( "# setup: reached the pre-set memory limit in the U-test attempt (limit raised from ", ulim, " to ", GASMAN_LIMITS()[2], " kB)" );
                Error( "reached the pre-set memory limit (setup of stage2.g, U-test attempt)" );
            fi;
            FS_Diagnostics.incomplete := false; FS_Diagnostics.messages := [];
            Reset( GlobalMersenneTwister, FS39_SEED ); Reset( GlobalRandomSource, FS39_SEED );
            FS39_PECRecord := []; FS39_ProtoRecord := fail; FS39_ProtoRecords := [];
            d := FS_AllFusionSystemsSetup( S, opts );
        fi;
    else
        d := FS_AllFusionSystemsSetup( S, opts );
    fi;
    pec := ShallowCopy( FS39_PECRecord );
    inc := FS_Diagnostics.incomplete; msgs := ShallowCopy( FS_Diagnostics.messages );
    descs := []; data := [];
    if IsBound( d.systems ) then
        descs := List( d.systems, F -> FS38_DescLine( FS38_Describe( F ) ) );
        data := List( d.systems, F -> FS39_DataString( FS39_SystemData( F ) ) );
        ms := Runtime() - t; nb := 0;
        log( "# the setup gives the answer: ", Length( descs ), " systems (", ms, " ms)" );
    else
        keys := List( d.borels, FS39_BorelKey );
        nb := Length( keys );
        hdr := Concatenation( "H ", String( nb ), " ",
                   String( Sum( [ 1 .. nb ], i -> i * Sum( List( keys[i], IntChar ) ) ) mod 1000000007 ) );
        done := FS39_ReadCheckpoint( ckfile, hdr, keys );
        if done = fail then
            done := [];
            PrintTo( ckfile, hdr, "\n" );
        fi;
        log( "# ", Length( d.proto.autreps ), " Aut(S)-classes (", Length( d.proto.sreps ), " S-classes) of proto-essential subgroups of orders ", List( d.proto.autreps, Size ) );
        log( "# ", nb, " Borel subgroups, ", Number( done ), " of them in the checkpoint (setup ", Runtime() - t, " ms)" );
        ms := Runtime() - t;
        for i in [ 1 .. nb ] do
            if IsBound( done[i] ) then
                di := done[i];
            else
                b := d.borels[i];
                FS_Diagnostics.incomplete := false;
                tb := Runtime();
                res := FS_FusionSystemsForBorel( d.S, b, d.proto, d.classcands, d.opts );
                di := rec( descs := List( res, F -> FS38_DescLine( FS38_Describe( F ) ) ),
                           data := List( res, F -> FS39_DataString( FS39_SystemData( F ) ) ),
                           incomplete := FS_Diagnostics.incomplete, ms := Runtime() - tb );
                ck := OutputTextFile( ckfile, true ); SetPrintFormattingStatus( ck, false );
                AppendTo( ck, "B ", i, " ", keys[i], " ", Length( di.descs ), " ", function() if di.incomplete then return 1; else return 0; fi; end(), " ", di.ms, "\n" );
                for k in [ 1 .. Length( di.descs ) ] do AppendTo( ck, "F: ", di.descs[k], "\n", "D: ", di.data[k], "\n" ); od;
                AppendTo( ck, "E ", i, "\n" );
                CloseStream( ck );
                ms := ms + di.ms;
                log( "# Borel ", i, "/", nb, " (|Out_F(S)| = ", Size( b.model ), "): ", Length( di.descs ), " systems (", di.ms, " ms)" );
                Unbind( res ); Unbind( b );
            fi;
            Unbind( d.borels[i] );
            Append( descs, di.descs ); Append( data, di.data );
            inc := inc or di.incomplete;
        od;
        ms := ms + Sum( List( Filtered( [ 1 .. nb ], i -> IsBound( done[i] ) ), i -> done[i].ms ) );
    fi;
    rej := FS_Diagnostics.rejectedByCompleteTest;
    log( "# ", Length( descs ), " fusion systems (", ms, " ms); systems rejected only by the complete saturation test in this run: ", rej );
    # An incomplete enumeration does not matter if (R3) holds for the proto-essential
    # subgroups which can still be essential: those whose Aut(S)-class has automizer
    # candidates or an incomplete enumeration (a class with a complete empty list
    # cannot contain an essential subgroup).  If some non-trivial subgroup W,
    # characteristic in S, lies in all of them and is characteristic in each
    # (FS_CharacteristicSubgroupTest; the conditions are invariant under Aut(S) and
    # S-conjugacy, so the class representatives suffice), then every morphism of a
    # saturated F on S extends to one mapping W to W (Alperin-Goldschmidt), W is
    # normal in F and O_3(F) <> 1: there are no systems, and the result 0 is complete.
    # (The case of a single possible class, normal and Aut(S)-invariant, is (R3a).)
    if inc and Length( pec ) > 0 then
        pf := List( Filtered( pec, x -> x.incomplete or x.count > 0 ), x -> x.P );
        if Length( pf ) = 0 or FS39_PostCharTest( pf, S ) then
            if Length( descs ) > 0 then Error( "FS39_Stage2: systems found although (R3) holds for the possible proto-essential classes" ); fi;
            log( "# the enumeration of automizer candidates was incomplete for the proto-essential subgroups of orders ",
                 List( Filtered( pec, x -> x.incomplete ), x -> Size( x.P ) ), " (",
                 JoinStringsWithSeparator( Concatenation( msgs, FS_Diagnostics.messages ), "; " ), ")" );
            log( "# but a non-trivial subgroup characteristic in S lies in each of the ", Length( pf ),
                 " Aut(S)-classes of proto-essential subgroups which have automizer candidates or an incomplete enumeration (orders ",
                 List( pf, Size ), ") and is characteristic in it (R3 after the automizer enumeration): O_3(F) <> 1 for every saturated F on S, so the result 0 is complete" );
            inc := false;
        fi;
    fi;
    # The U-test with the bound of FS39_UBoundIncomplete (scripts/utest.g) for the classes whose
    # enumeration is incomplete, on the classes of the setup (FS39_ProtoRecord) and their candidates
    # (FS39_PECRecord), when FS39_U_INCOMPLETE is true (29 November 2026)
    # (the record of the setup's call: the one whose class representatives are exactly the subgroups of
    # FS39_PECRecord, as later calls, e.g. in the Borel loop, may have replaced FS39_ProtoRecord)
    if IsBound( FS39_ProtoRecords ) and IsList( FS39_ProtoRecords ) then
        FS39_ProtoRecord := First( Reversed( FS39_ProtoRecords ), r -> Length( r.autreps ) = Length( pec ) and
            ForAll( pec, x -> ForAny( r.autreps, P -> IsIdenticalObj( x.P, P ) ) ) );
    fi;
    if inc and FS39_U_INCOMPLETE and FS39_ProtoRecord <> fail and Length( pec ) > 0 then
        ur := List( FS39_ProtoRecord.autreps, P -> First( pec, x -> IsIdenticalObj( x.P, P ) or x.P = P ) );
        if ForAll( ur, x -> x <> fail ) then
            ur := FS39_UTest( S, rec( proto := FS39_ProtoRecord, classcands := List( ur, x -> x.cands ) ), pec );
        else
            ur := fail;
        fi;
        log( "# U-test with the bound for incomplete classes: ", ur );
        if ur <> fail and ur.ok then
            if Length( descs ) > 0 then Error( "FS39_Stage2: systems found although the U-test holds" ); fi;
            log( "# the enumeration of automizer candidates was incomplete for the proto-essential subgroups of orders ",
                 List( Filtered( pec, x -> x.incomplete ), x -> Size( x.P ) ), " (",
                 JoinStringsWithSeparator( Concatenation( msgs, FS_Diagnostics.messages ), "; " ), ")" );
            log( "# but the U-test with the bound of FS39_UBoundIncomplete for these classes holds (", ur, "): U <> 1 for every saturated F on S, so O_3(F) <> 1, and the result 0 is complete" );
            inc := false;
        fi;
    fi;
    if inc then
        log( "# WARNING: the enumeration of automizer candidates was incomplete: ",
             JoinStringsWithSeparator( Concatenation( msgs, FS_Diagnostics.messages ), "; " ) );
    fi;
    for i in descs do log( "F: ", i ); od;
    log( "DONE" );
    return rec( incomplete := inc, descriptions := descs, data := data, time := ms, nborel := nb, rejectedByCompleteTest := rej );
end;

# Stage 2 for the group number idx of the family (rank r, p-class c)
FS39_RunStage2 := function( r, c, idx )
    local S, label, res, line, f, out, k;
    S := FS39_Group( r, c, idx );
    label := FS39_Label( r, c, idx );
    # a list of the classes of 3'-subgroups of Aut(S) computed beforehand
    # (data/borels/<label>.g, written by BorelSubgroups with
    # FS_Options.borelListFile in a process of its own): the enumeration of
    # these classes uses conjugacy tests in a permutation group whose time
    # depends on the state of the random sources, between a minute and more
    # than 40 minutes for two groups of rank 6
    if IsExistingFile( FS39_Path( "data/borels/", label, ".g" ) ) then
        FS_Options.borelListFile := FS39_Path( "data/borels/", label, ".g" );
    fi;
    res := FS39_Stage2( S, Concatenation( "the group ", label, " of order 3^9" ),
                        FS39_Path( "logs/stage2_", label, ".log" ), FS39_Path( "logs/stage2_", label, "_ckpt.txt" ) );
    line := Concatenation( label, ";", String( Length( res.descriptions ) ), ";", String( res.time ), ";", JoinStringsWithSeparator( res.descriptions, " | " ) );
    if res.incomplete then line := Concatenation( line, ";INCOMPLETE" ); fi;
    PrintTo( FS39_Path( "logs/stage2_", label, "_result.log" ), "" );
    FS39_AppendLine( FS39_Path( "logs/stage2_", label, "_result.log" ), line );
    if Length( res.data ) > 0 then
        f := FS39_Path( "data/systems/", label, ".g" );
        out := OutputTextFile( f, false ); SetPrintFormattingStatus( out, false );
        AppendTo( out, "# the saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on the group ", label, " of order 3^9 (data/groups): for each the description and the data of FS39_SystemData (scripts/stage2.g)\n" );
        AppendTo( out, "FS39_SYSTEMS := [\n" );
        for k in [ 1 .. Length( res.data ) ] do
            AppendTo( out, "rec( desc := \"", res.descriptions[k], "\",\n     data := ", res.data[k], " ),\n" );
        od;
        AppendTo( out, "];\n" );
        CloseStream( out );
    fi;
    return res;
end;
