#############################################################################
##  stage2_part.g   Stage 2 (enumeration of the fusion systems) for one group, divided into parts that can run at the same time:
##                  only the groups Aut_F(S) ("Borel subgroups") with the numbers i = RESD modulo MODD are treated
##
##  To be set before:  INFILE (lines <name>;...;<code of S>), LINE (number of the line), WORK (folder), NN ( |S| = 3^NN ), MODD, RESD
##  Output:  WORK/part_<LINE>_<MODD>_<RESD>.log  and the checkpoint  WORK/part_<LINE>_<MODD>_<RESD>_ckpt.txt  (a second start continues the part).
##  merge_parts.py joins the checkpoints of all parts to the checkpoint of stages.g; after that stages.g (Stage 2) gives the result of the group.
##  The Borel subgroups are found in the same order in every part (the random sources are reset; the first line of the checkpoints is the test).
##
STAGES := [ ];; LINES := [ ];; OUT := "";;
i := StringFile( "stages.g" );; Read( InputTextString( i{[ 1 .. PositionSublist( i, "if LINES = fail then" ) - 1 ]} ) );;
S2P_Read := FS39_ReadCheckpoint;;
FS39_ReadCheckpoint := function( ckfile, hdr, keys )
    local done, i;
    done := S2P_Read( ckfile, hdr, keys );
    if done = fail then done := []; PrintTo( ckfile, hdr, "\n" ); fi;
    for i in [ 1 .. Length( keys ) ] do
        if i mod MODD <> RESD and not IsBound( done[i] ) then done[i] := rec( descs := [], data := [], incomplete := false, ms := 0 ); fi;
    od;
    return done;
end;;
S2P_Run := function()
    local s, l, x, f, r;
    s := InputTextFile( INFILE ); l := Filtered( SplitString( ReadAll( s ), "\n" ), y -> Length( y ) > 0 ); CloseStream( s ); x := SplitString( l[LINE], ";" );
    f := Concatenation( WORK, "/part_", String( LINE ), "_", String( MODD ), "_", String( RESD ) );
    r := FS39_Stage2( PcGroupCode( Int( x[ Length( x ) ] ), 3^NN ), x[1], Concatenation( f, ".log" ), Concatenation( f, "_ckpt.txt" ) );
    Print( "PART ", RESD, " mod ", MODD, " of ", x[1], ": ", Length( r.descriptions ), " systems, incomplete: ", r.incomplete, "\n" );
end;;
S2P_Run(); Print( "CHUNKEND\n" );
QUIT;
