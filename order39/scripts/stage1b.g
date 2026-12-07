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
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../order39/scripts/common.g" ) );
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
FS39_PreFilter1b := function( S )
    local r, f, filt, filts;
    if PClassPGroup( S ) = 2 then
        filts := [ FS39_Pattern32Filter, FS39_PClass2Filter ];
    elif FS39_PREFILTER_E34 = true and IsBound( FS39_E34Filter ) and IsBound( FS39_USE_E34 ) and FS39_USE_E34 = true then
        filts := [ FS39_Pattern32Filter, FS39_E34Filter ];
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
    for filt in filts do
        f := filt( S, r );
        if f <> fail then
            if f.status = "reject" then return f.log; fi;
            r := f.cheap;
        fi;
    od;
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
