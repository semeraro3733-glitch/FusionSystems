# check of FusionSystems 1.2.11 (linear tuple orbits, tupleBound 10^7) against the Stage 2 results with systems
Read( "scripts/stage1b2_batch.g" );
Read( "validation/tuples_1.2.11/borel_1211a.g" );
FS_Options.tupleBound := 10^7;
SetInfoLevel( InfoFusionSystems, 1 );
V1211 := [ [ 2, 8, 3 ], [ 3, 4, 124374 ], [ 3, 4, 116444 ], [ "known", 0, 3 ], [ 4, 5, 23638 ], [ 4, 5, 23620 ], [ 4, 4, 6981759 ], [ 4, 4, 6984357 ] ];
for v in V1211 do
    label := FS39_Label( v[1], v[2], v[3] );
    S := FS39_Group( v[1], v[2], v[3] );
    FS39_PresetAut( FS39_FamilyName( v[1], v[2] ), v[3], S );
    FS_Options.borelListFile := fail;
    if IsExistingFile( FS39_Path( "data/borels/", label, ".g" ) ) then FS_Options.borelListFile := FS39_Path( "data/borels/", label, ".g" ); fi;
    res := FS39_Stage2( S, Concatenation( "the group ", label, " (check of 1.2.11)" ), Concatenation( "validation/tuples_1.2.11/out/stage2_", label, ".log" ), Concatenation( "validation/tuples_1.2.11/out/stage2_", label, "_ckpt.txt" ) );
    AppendTo( "validation/tuples_1.2.11/out/results.txt", label, ";", Length( res.descriptions ), ";", res.time, ";", JoinStringsWithSeparator( res.descriptions, " | " ), "\n" );
od;
AppendTo( "validation/tuples_1.2.11/out/results.txt", "# done\n" );
