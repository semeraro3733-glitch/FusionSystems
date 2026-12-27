# rerun_seed2.g (14 December 2026): Stage 2 of p3.20223 with the random seed 2, as a check of the seed-1 run of the
# local p3 loop (logs/stage2_p3.20223*.log, continued by validation/p3_20223/resume.g).  The group is rebuilt from its
# code in data/stage1a/p3/u2111_codes.txt, as in resume.g; no Borel list file is read, so the Borel subgroups are
# computed again.  Systems in validation/p3_20223/systems_20223_seed2.g, log and checkpoint stage2_20223_seed2*; the
# descriptions are printed as "#P" lines, to be compared, as multisets, with those of data/systems/p3.20223.g (seed 1).
# As validation/p9_118932_sys/rerun.g.  run (in order39): gap -q -b -o 6g validation/p3_20223/rerun_seed2.g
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
Print( "#S ", LABEL, ": |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", class ", NilpotencyClassOfGroup( S ),
       ", rank ", RankPGroup( S ), ", S/S' ", AbelianInvariants( S ), "\n" );
FS39_SEED := 2;
t := Runtime();
res := FS39_Stage2( S, "p3.20223 (seed 2)", FS39_Path( "validation/p3_20223/stage2_20223_seed2.log" ),
                    FS39_Path( "validation/p3_20223/stage2_20223_seed2_ckpt.txt" ) );
Print( "#P ", LABEL, " seed 2: ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
o := OutputTextFile( FS39_Path( "validation/p3_20223/systems_20223_seed2.g" ), false );
SetPrintFormattingStatus( o, false );
AppendTo( o, "# the systems of p3.20223, Stage 2 with the random seed 2 (validation/p3_20223/rerun_seed2.g)\n" );
AppendTo( o, "P3_CODE := ", CODE, ";\nP3_SYSTEMS := [\n" );
for i in [ 1 .. Length( res.data ) ] do
    AppendTo( o, "rec( desc := \"", res.descriptions[i], "\",\n     data := ", res.data[i], " ),\n" );
od;
AppendTo( o, "];\n" );
CloseStream( o );
for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
Print( "#P DONE\n" );
QUIT;
