# final.g (25 December 2026): the last normal run of a group whose Borel loop was split into parts
# (notes.md, "Why the result is that of a normal run", point 3).  Read after run_part.g, which reads scripts/stage2.g
# and scripts/stage2_wq.g and sets the Info level as for the parts; FS39_PART stays fail, so its wrappers do what
# FS39_Stage2 does.  FS39_FinalRun( fam, id, code ) calls FS39_RunStage2( fam, 0, id ), the runner of every group, which
# reads logs/stage2_<fam>.<id>_ckpt.txt, computes the Borel subgroups that are in no block of it, applies the test after
# the loop and writes logs/stage2_<fam>.<id>_result.log (and data/systems/<fam>.<id>.g if there are systems).  The family
# list of the helper sessions need not have a line for the group: the code given is put in, and a line that is there
# must have the same code.  Started by final.sh.
FS39_FinalRun := function( fam, id, code )
    local list;
    # FS39_ReadFamily needs data/groups/<fam>.txt or the directory data/stage1a/<fam>
    if not IsBound( FS39_FamilyCache.( fam ) ) then
        if IsExistingFile( FS39_Path( "data/groups/", fam, ".txt" ) ) or IsDirectoryPath( FS39_Path( "data/stage1a/", fam ) ) then
            FS39_ReadFamily( fam, 0 );
        else
            FS39_FamilyCache.( fam ) := [];
        fi;
    fi;
    list := FS39_FamilyCache.( fam );
    if IsBound( list[ id ] ) then
        if list[ id ].code <> code then Error( "final.g: the family list has another code for ", fam, ".", id ); fi;
    else
        list[ id ] := rec( idx := id, porder := fail, pid := fail, age := fail, code := code );
    fi;
    Print( "#FINAL ", fam, ".", id, " ", code, "\n" );
    return FS39_RunStage2( fam, 0, id );
end;
