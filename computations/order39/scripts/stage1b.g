#############################################################################
##
##  stage1b.g   Stage 1b (the tests with automorphism groups of
##              ../order38/scripts/stage1b.g, FS38_Stage1b) for survivors of
##              Stage 1a among the groups of a family of order 3^9.
##
##  One line per group (the format of ../order38: FS38_Stage1bLine, with the
##  index of the group in its family) is appended to the output file.
##
##  usage: gap -q -b -l ";<repo>/gap" scripts/stage1b.g -c 'FS39_RunStage1b( 2, 7, [ 3, 5 ], "data/stage1b/r2c7.txt" ); QUIT;'
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/common.g" ) );
Read( Concatenation( FS39_REPO, "/order38/scripts/stage1b.g" ) );
Read( FS39_Path( "scripts/pattern32.g" ) );
Read( FS39_Path( "scripts/pclass2_filter.g" ) );
# rule (R3a) only with the characteristic check (scripts/r3a_rule.g, from 23 November 2026)
Read( FS39_Path( "scripts/r3a_rule.g" ) );

# For a group of p-class 2: Stage 1a with the filters of Stage 2 (the fusion-pattern test,
# scripts/pattern32.g, and Lemmas 1, 4, 9 of pclass2/notes.md, scripts/pclass2_filter.g) before
# Stage 1b, which first computes Aut(S).  Returns the reason of a rejection, or fail.  (From 18
# November 2026, 11:30 UTC; such a group gets a Stage 1b line without |Aut(S)|.)
# From 7 December 2026, about 18:10 UTC (validation/stage1b_fast/README.md), also for the groups of
# p-class > 2 when scripts/e34.g is loaded (as in scripts/stage1b2_batch.g, which reads
# scripts/stage2.g): the filters of Stage 2 that need no Aut(S), scripts/pattern32.g and
# scripts/e34.g, each followed by the rules (R3a), (R3), (R3').  They run on a copy of the record of
# Stage 1a with new subgroup objects for the candidates, so that Stage 1b of a group they keep sees
# the candidates without the attributes computed by the filters.  FS39_PREFILTER_E34 := false
# switches this off.
if not IsBound( FS39_PREFILTER_E34 ) then FS39_PREFILTER_E34 := true; fi;
# From 8 December 2026 (about 21:00 UTC), for p-class > 2: after the filters, the characteristic-subgroup
# test of the package (FS_CharacteristicSubgroupTest, the test of FS_AllFusionSystemsSetup) on the
# candidates left: a non-trivial subgroup of their intersection that is characteristic in S and in every
# candidate is normalized by Aut_F(S) and by Aut_F(E) for every fully normalized essential E (each is
# S-conjugate to a candidate), so it is normal in F (Alperin) and O_3(F) <> 1.  Unlike (R3') it finds
# every characteristic subgroup (through generators of Aut(S), FS_AutHandle), not only the visibly
# characteristic ones.  On the q425 survivors Stage 2 rejected the groups by this test after 2-3 s, while
# Stage 1b had taken about 10 s first (validation/r4c3_425/notes.md).  FS39_PREFILTER_CHAR := false
# switches it off.
if not IsBound( FS39_PREFILTER_CHAR ) then FS39_PREFILTER_CHAR := true; fi;
# From 8 December 2026 (about 22:30 UTC): the same test, computed differently.  A subgroup W is
# characteristic in S and in every candidate E iff it is invariant under generators of Aut(S) and of each
# Aut(E); such subgroups are normal in S, so their product is one of them, and the largest one is reached
# from X = the intersection of the candidates by X := X meet X^a over all these generators until X is
# stable.  The test succeeds iff that subgroup is not trivial, which is exactly when the package test (the
# Aut(S)-invariant subgroups of the largest Aut(S)-invariant subgroup of the core of the intersection,
# each tested with FS_IsCharacteristicIn in every candidate) finds a W; so the outcome is the same.  The
# generators of Aut(E) are those of the record of AutomorphismGroupPGroup that Stage 1a has stored in the
# candidate record (field aut; glAutos and agAutos generate Aut(E)), computed here only for candidates
# without it (the elementary abelian ones).  On the q425 survivors this takes a few hundredths of a second
# instead of 1.3 - 2.4 s (validation/r4c3_425/prefilter_char/README.md).  FS39_PREFILTER_CHAR_AUTREC :=
# false: the package function.
if not IsBound( FS39_PREFILTER_CHAR_AUTREC ) then FS39_PREFILTER_CHAR_AUTREC := true; fi;
FS39_CharacteristicSubgroupTestCands := function( cands, S )
    local Q, c, auts, a, X, X0, ar, img;
    Q := S;
    for c in cands do Q := Intersection( Q, c.E ); od;
    if Size( Q ) = 1 then return false; fi;
    # the generators: those of Aut(S) (acting on S), then those of Aut(E) for each candidate E (acting on E)
    auts := ShallowCopy( GeneratorsOfGroup( FS_AutHandle( S ).group ) );
    for c in cands do
        if IsBound( c.aut ) and IsRecord( c.aut ) then ar := c.aut; else ar := AutomorphismGroupPGroup( c.E ); fi;
        Append( auts, Concatenation( ar.glAutos, ar.agAutos ) );
    od;
    X := Q;
    repeat
        X0 := X;
        for a in auts do
            img := SubgroupNC( S, List( GeneratorsOfGroup( X ), x -> ImagesRepresentative( a, x ) ) );
            if not IsSubset( img, X ) then X := Intersection( X, img ); fi;
            if Size( X ) = 1 then return false; fi;
        od;
    until Size( X ) = Size( X0 );
    return true;
end;
FS39_PreFilter1b := function( S )
    local r, f, filt, filts, logs;
    if PClassPGroup( S ) = 2 then
        filts := [ FS39_Pattern32Filter, FS39_PClass2Filter ];
    elif FS39_PREFILTER_E34 = true and IsBound( FS39_E34Filter ) and IsBound( FS39_USE_E34 ) and FS39_USE_E34 = true then
        filts := [ FS39_Pattern32Filter, FS39_E34Filter ];
        # the SL_2(9) centre test (scripts/sl29.g, read by scripts/stage2.g; 13 December 2026)
        if IsBound( FS39_USE_SL29 ) and FS39_USE_SL29 = true and IsBound( FS39_SL29Filter ) then
            Add( filts, FS39_SL29Filter );
        fi;
    else
        return fail;
    fi;
    r := FS38_Cheap( S );
    if r.status <> "survive" then return Concatenation( "Stage 1a: ", r.reason ); fi;
    if PClassPGroup( S ) <> 2 then
        r := rec( status := r.status, inv := r.inv, cands := List( r.cands, function( c )
                 local d;
                 d := ShallowCopy( c );
                 d.E := SubgroupNC( S, GeneratorsOfGroup( c.E ) );
                 return d;
             end ) );
    fi;
    logs := [];
    for filt in filts do
        f := filt( S, r );
        if f <> fail then
            if f.status = "reject" then return f.log; fi;
            r := f.cheap;
            Add( logs, f.log );
        fi;
    od;
    if PClassPGroup( S ) <> 2 and FS39_PREFILTER_CHAR = true and IsBound( FS_CharacteristicSubgroupTest )
       and ( ( FS39_PREFILTER_CHAR_AUTREC = true and FS39_CharacteristicSubgroupTestCands( r.cands, S ) )
             or ( FS39_PREFILTER_CHAR_AUTREC <> true and FS_CharacteristicSubgroupTest( List( r.cands, c -> c.E ), S ) ) ) then
        Add( logs, Concatenation( "a characteristic subgroup of S lies in all ", String( Length( r.cands ) ),
                                  " remaining candidates and is characteristic in each (FS_CharacteristicSubgroupTest)" ) );
        return JoinStringsWithSeparator( logs, ", " );
    fi;
    return fail;
end;

FS39_RunStage1b := function( r, c, indices, file )
    local fam, idx, S, res, line, old, t, pre;
    fam := FS39_ReadFamily( r, c );
    old := BreakOnError; BreakOnError := false;
    for idx in indices do
        S := PcGroupCode( fam[ idx ].code, FS39_ORDER );
        # Aut(S) from data/aut/<family>.txt if it is there (scripts/common.g, 29 November 2026)
        FS39_PresetAut( FS39_FamilyName( r, c ), idx, S );
        t := Runtime();
        pre := CALL_WITH_CATCH( FS39_PreFilter1b, [ S ] );
        if pre[1] and pre[2] <> fail then
            FS39_AppendLine( file, Concatenation( String( idx ), ";reject;|Aut(S)|=not computed;", ReplacedString( pre[2], ";", "," ), ";;", String( Runtime() - t ) ) );
            continue;
        fi;
        res := CALL_WITH_CATCH( FS38_Stage1b, [ S ] );
        if res[1] then
            line := FS38_Stage1bLine( idx, res[2] );
        else
            line := Concatenation( String( idx ), ";error;", ReplacedString( String( res[2] ), "\n", " " ), ";", String( Runtime() - t ) );
        fi;
        FS39_AppendLine( file, line );
    od;
    BreakOnError := old;
end;
