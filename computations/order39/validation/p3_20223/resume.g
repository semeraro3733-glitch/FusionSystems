# resume.g (14 December 2026, 16:38 UTC): Stage 2 of p3.20223 continued from its checkpoint.
# The local p3 loop (scripts/helper_follow.sh p3) computes Stage 1b and Stage 2 in batches of 40 groups, each GAP process
# stopped after 3600 s (scripts/stage1b2_batch.g).  The batch started at 16:05:49 UTC spent almost all of its hour on the
# Stage 2 of p3.20223 (1816 Borel subgroups, the first fusion systems at Borel 469) and is stopped at about 17:06; the loop
# does not try such a group again (logs/stage2_unfinished.txt).  Here Stage 2 is continued from the checkpoint of that run,
# exactly as FS39_RunStage2( "p3", 0, 20223 ) would do it (the same log, checkpoint, result log and data/systems file, the
# random seed 1 of the run), with the group rebuilt from its code in data/stage1a/p3/u2111_codes.txt (data/groups/p3.txt is
# a working file of the loop which holds only the groups of its current step).
#   run (in order39): sh validation/p3_20223/resume.sh  (after the batch has ended)
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
SetInfoLevel( InfoFusionSystems, 1 );
ID := 20223; LABEL := "p3.20223";
CODE := fail;
for l in SplitString( StringFile( FS39_Path( "data/stage1a/p3/u2111_codes.txt" ) ), "\n" ) do
    if StartsWith( l, Concatenation( String( ID ), ";" ) ) then CODE := Int( SplitString( l, ";" )[5] ); fi;
od;
if CODE = fail then Error( "no code for ", LABEL ); fi;
Print( "#CODE ", LABEL, " ", CODE, "\n" );
S := PcGroupCode( CODE, FS39_ORDER );
FS39_PresetAut( "p3", ID, S );
Print( "#S ", LABEL, ": |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", class ", NilpotencyClassOfGroup( S ),
       ", rank ", RankPGroup( S ), ", S/S' ", AbelianInvariants( S ), "\n" );
if IsExistingFile( FS39_Path( "data/borels/", LABEL, ".g" ) ) then
    FS_Options.borelListFile := FS39_Path( "data/borels/", LABEL, ".g" );
fi;
t := Runtime();
res := FS39_Stage2( S, Concatenation( "the group ", LABEL, " of order 3^9" ),
                    FS39_Path( "logs/stage2_", LABEL, ".log" ), FS39_Path( "logs/stage2_", LABEL, "_ckpt.txt" ) );
line := Concatenation( LABEL, ";", String( Length( res.descriptions ) ), ";", String( res.time ), ";", JoinStringsWithSeparator( res.descriptions, " | " ) );
if res.incomplete then line := Concatenation( line, ";INCOMPLETE" ); fi;
PrintTo( FS39_Path( "logs/stage2_", LABEL, "_result.log" ), "" );
FS39_AppendLine( FS39_Path( "logs/stage2_", LABEL, "_result.log" ), line );
if Length( res.data ) > 0 then
    f := FS39_Path( "data/systems/", LABEL, ".g" );
    out := OutputTextFile( f, false ); SetPrintFormattingStatus( out, false );
    AppendTo( out, "# the saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on the group ", LABEL, " of order 3^9 (data/groups): for each the description and the data of FS39_SystemData (scripts/stage2.g)\n" );
    AppendTo( out, "FS39_SYSTEMS := [\n" );
    for k in [ 1 .. Length( res.data ) ] do
        AppendTo( out, "rec( desc := \"", res.descriptions[k], "\",\n     data := ", res.data[k], " ),\n" );
    od;
    AppendTo( out, "];\n" );
    CloseStream( out );
fi;
Print( "#P ", LABEL, ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", res.time, " ms (this run ", Runtime() - t, " ms)\n" );
Print( "#P DONE\n" );
QUIT;
