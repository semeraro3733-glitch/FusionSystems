# the harness with a low coset bound (both versions take the fallback FS_CandidatesFromClosures
# much more often, and the new one its test FS_ClosureMeetsAutB) and an optional cap on the
# number of Borel subgroups (the later ones return no systems: for the comparison only)
FS_Options.closureCosetBound := FS_HARNESS_BOUND;
FS_HARNESS_NB := 0;
FS_ORIG_FFB := FS_FusionSystemsForBorel;
MakeReadWriteGlobal( "FS_FusionSystemsForBorel" );
FS_FusionSystemsForBorel := function( arg )
    FS_HARNESS_NB := FS_HARNESS_NB + 1;
    if FS_HARNESS_CAP <> fail and FS_HARNESS_NB > FS_HARNESS_CAP then return []; fi;
    return CallFuncList( FS_ORIG_FFB, arg );
end;
