# harness run of a group of order 7^6 (Stage 2 of ../order76) with the comparison harness
# (log and checkpoint in the scratchpad, with the suffix FS_HARNESS_TAG)
if not IsBound( FS_HARNESS_TAG ) then FS_HARNESS_TAG := ""; fi;
FS_HarnessRun76 := function( id )
    local S, r;
    S := SmallGroup( 7^6, id );
    r := FS76_Stage2( S, Concatenation( "harness 7^6 #", String( id ) ),
                      Concatenation( SCR, "harness/76_", String( id ), FS_HARNESS_TAG, ".log" ), Concatenation( SCR, "harness/76_", String( id ), FS_HARNESS_TAG, "_ckpt.txt" ) );
    Print( "#CMP 7^6 #", id, ": ", Length( r.descriptions ), " systems, incomplete ", r.incomplete, "; ", FS_CMP, "\n" );
end;
