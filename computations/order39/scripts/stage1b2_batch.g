#############################################################################
##
##  stage1b2_batch.g   Stage 1b (scripts/stage1b.g) and Stage 2 (scripts/stage2.g)
##                     together, for several groups of a family in one GAP
##                     process (2 December 2026).
##
##  For the survivors of Stage 1a of r3c3 (profile of 2 December 2026,
##  validation/stage2_batch/): Aut(S) takes about 0.1 s, but Stage 1b computes
##  the candidates of Stage 1a again with the reference code of ../order38
##  (FS38_Cheap, 2-4 s) and ProtoEssentialSubgroups (1-2 s); Stage 2, in a
##  process of its own for each group, starts GAP (3.6 s) and computes
##  FS38_Cheap a third time.  FS39_RunStage1b2Batch( r, c, idxs, file ) does,
##  for each i in idxs:
##    * the random sources are reset to their state when the function was
##      called (the state of a fresh process), S is made as by FS39_Group
##      (PcGroupCode, FS39_PresetAut), and the candidates of Stage 1a are
##      computed once, FS38_Cheap( S ), as the first computation on S, as in a
##      process for Stage 2 alone; during the batch FS38_Cheap returns this
##      record again when it is called with the same group object;
##    * Stage 1b as in FS39_RunStage1b (the line is appended to file; its time
##      includes the time of FS38_Cheap);
##    * if Stage 1b keeps the group and logs/stage2_<label>_result.log is
##      missing or empty: Stage 2 as in FS39_RunStage2 on the same group
##      object, with the random sources reset to their state after FS38_Cheap
##      (as in a process for Stage 2 alone).  Aut(S) and the automorphism
##      groups of the candidates are those computed in Stage 1b (FS_AutHandle
##      keeps them on the groups), so details of the log of Stage 2 that
##      depend on their generators may differ from a run in a process of its
##      own; the result does not.
##  The process loads scripts/stage1b.g first and then scripts/stage2.g (by
##  scripts/stage2_batch.g), so the definitions of Stage 2 are those of a
##  process for Stage 2 alone; Stage 1b uses the same functions as in a
##  process of its own (the wrappers of stage2.g around
##  ProtoEssentialSubgroups and ProtoEssentialAutomizerCandidates only record
##  their results).  A group whose Stage 2 fails (an error or the memory limit)
##  ends the process; its Stage 1b line is already written, and the runner
##  computes Stage 2 of the groups without a result afterwards.
##  Validated against the results of the separate runs (validation/stage2_batch/).
##
##  usage: gap -q -b -o 4g -l ";<repo>/gap" scripts/stage1b2_batch.g \
##             -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage1b2Batch( 3, 3, [ 5236, 5237 ], "<part file>" ); QUIT;'
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage1b.g" ) );
Read( FS39_Path( "scripts/stage2_batch.g" ) );
# the three shortcuts of Stage 1a with the same outcome (as in scripts/stage1a.g) for the candidates of
# Stage 1a computed here: the radical test by chains, the centralizer test only for elementary abelian
# candidates and the order of Aut(E) through characteristic series, Omega_1(S) through the classes
# (from 7 December 2026, about 18:10 UTC: the same Stage 1b lines and Stage 2 results on 113 groups,
# 14-18% less time in Stage 1b; validation/stage1b_fast/README.md).  FS39_BATCH_SHORTCUTS := false
# switches them off.
if not IsBound( FS39_BATCH_SHORTCUTS ) then FS39_BATCH_SHORTCUTS := true; fi;
if FS39_BATCH_SHORTCUTS = true then
    Read( FS39_Path( "scripts/radical_chains.g" ) );
    Read( FS39_Path( "scripts/stage1a_shortcuts.g" ) );
    Read( FS39_Path( "scripts/stage1a_omega.g" ) );
fi;

FS39_RunStage1b2Batch := function( r, c, idxs, file )
    local name, fam, st1, st2, inner, grp, memo, cur, i, S, t, ch, tc, after1, after2, pre, res, line, f, old;
    name := FS39_FamilyName( r, c );
    fam := FS39_ReadFamily( r, c );
    st1 := State( GlobalMersenneTwister ); st2 := State( GlobalRandomSource );
    inner := FS38_Cheap; grp := FS39_Group;
    memo := fail; cur := fail;
    FS38_Cheap := function( X )
        if memo <> fail and IsIdenticalObj( memo[1], X ) then return memo[2]; fi;
        return inner( X );
    end;
    FS39_Group := function( r1, c1, i1 )
        if cur <> fail and [ r1, c1, i1 ] = [ r, c, cur[1] ] then return cur[2]; fi;
        return grp( r1, c1, i1 );
    end;
    for i in idxs do
        Reset( GlobalMersenneTwister, st1 ); Reset( GlobalRandomSource, st2 );
        S := PcGroupCode( fam[ i ].code, FS39_ORDER );
        FS39_PresetAut( name, i, S );
        cur := [ i, S ];
        # the candidates of Stage 1a, first on S (an error is left to Stage 1b, which catches it)
        old := BreakOnError; BreakOnError := false;
        tc := Runtime();
        ch := CALL_WITH_CATCH( inner, [ S ] );
        tc := Runtime() - tc;
        BreakOnError := old;
        if ch[1] then memo := [ S, ch[2] ]; else memo := fail; tc := 0; fi;
        after1 := State( GlobalMersenneTwister ); after2 := State( GlobalRandomSource );
        # Stage 1b as in FS39_RunStage1b
        old := BreakOnError; BreakOnError := false;
        t := Runtime();
        pre := CALL_WITH_CATCH( FS39_PreFilter1b, [ S ] );
        if pre[1] and pre[2] <> fail then
            line := Concatenation( String( i ), ";reject;|Aut(S)|=not computed;", ReplacedString( pre[2], ";", "," ), ";;", String( Runtime() - t + tc ) );
            res := fail;
        else
            res := CALL_WITH_CATCH( FS38_Stage1b, [ S ] );
            if res[1] then
                res[2].time := res[2].time + tc;
                line := FS38_Stage1bLine( i, res[2] );
            else
                line := Concatenation( String( i ), ";error;", ReplacedString( String( res[2] ), "\n", " " ), ";", String( Runtime() - t + tc ) );
            fi;
        fi;
        BreakOnError := old;
        FS39_AppendLine( file, line );
        # Stage 2 for a survivor without a result
        if res <> fail and res[1] and res[2].status = "survive" then
            f := FS39_Path( "logs/stage2_", FS39_Label( r, c, i ), "_result.log" );
            if not ( IsExistingFile( f ) and Length( StringFile( f ) ) > 0 ) then
                Reset( GlobalMersenneTwister, after1 ); Reset( GlobalRandomSource, after2 );
                FS39_RunStage2( r, c, i );
            fi;
        fi;
        memo := fail; cur := fail;
    od;
    FS38_Cheap := inner; FS39_Group := grp;
end;
