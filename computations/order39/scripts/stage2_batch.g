#############################################################################
##
##  stage2_batch.g   Stage 2 (scripts/stage2.g) for several groups of a family
##                   in one GAP process (2 December 2026).
##
##  For the survivors of Stage 1b of r3c3 Stage 2 takes about 5 s per group,
##  and the start of a GAP process with scripts/stage2.g about 3.6 s more
##  (the follow loop scripts/helper_follow.sh needed about 18 s per group on
##  the loaded machine).  FS39_RunStage2Batch( r, c, idxs ) calls
##  FS39_RunStage2( r, c, i ) for each i in idxs whose result file
##  logs/stage2_<label>_result.log is missing or empty, so that each group is
##  computed as in a process of its own:
##    * the random sources are reset before each group to their state when
##      FS39_RunStage2Batch is called, which is their state in a process
##      started for one group (FS39_Stage2 resets them again with FS39_SEED
##      before the setup, as before);
##    * FS_Options.borelListFile is restored before each group (FS39_RunStage2
##      sets it when data/borels/<label>.g exists);
##  the other state of Stage 2 is reset by FS39_Stage2 itself (FS_Diagnostics,
##  FS39_PECRecord, FS39_UResult, ...), and the caches that stay are those
##  that are already shared by the groups of a unit in Stage 1a
##  (scripts/stage1a_cache.g, the GL_n(3) tables).  A group whose computation
##  fails (an error or the memory limit) ends the process: the runner then
##  computes the groups without a result one by one, as before.
##  Validated against the results of single processes on 2 December 2026
##  (validation/stage2_batch/).
##
##  usage: gap -q -b -o 3g -l ";<repo>/gap" scripts/stage2_batch.g \
##             -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage2Batch( 3, 3, [ 5236, 5237 ] ); QUIT;'
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );

FS39_RunStage2Batch := function( r, c, idxs )
    local st1, st2, hadbl, bl, i, f;
    st1 := State( GlobalMersenneTwister ); st2 := State( GlobalRandomSource );
    hadbl := IsBound( FS_Options.borelListFile );
    if hadbl then bl := FS_Options.borelListFile; fi;
    for i in idxs do
        f := FS39_Path( "logs/stage2_", FS39_Label( r, c, i ), "_result.log" );
        if IsExistingFile( f ) and Length( StringFile( f ) ) > 0 then continue; fi;
        Reset( GlobalMersenneTwister, st1 ); Reset( GlobalRandomSource, st2 );
        if hadbl then FS_Options.borelListFile := bl; else Unbind( FS_Options.borelListFile ); fi;
        FS39_RunStage2( r, c, i );
    od;
end;
