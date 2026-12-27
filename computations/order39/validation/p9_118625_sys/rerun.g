# rerun.g (14 December 2026, 17:35 UTC): p9.118625 (parent 2187#9107, unit u184).  Helper B's p9k run found 10
# systems (result line sent at 17:23 UTC in a block of 8 lines with sha256 prefix 470d275fd6518013; the line is
# b_line.txt here, sha256 prefix c6bf12c336e11c38).  B ran the group in a worktree of d5658dd9 with
# helper_follow.sh p9, seed 1, from scratch.
# Here:
#  (1) seed 1 through FS39_RunStage2, as the local p9 loop runs it.  It resumes from the local checkpoint
#      logs/stage2_p9.118625_ckpt.txt (Borels 1-150 of 238, 0 systems, written by the batch of 14 December that
#      hit its time limit at 09:22 UTC), and writes logs/stage2_p9.118625_result.log and data/systems/p9.118625.g.
#      Its number of systems and its descriptions are compared with B's line, in order and as multisets.
#  (2) seed 2 from scratch (stage2_118625_seed2.log, stage2_118625_seed2_ckpt.txt, systems_118625_seed2.g here);
#      its descriptions are compared, as multisets, with those of seed 1.
# run (in order39): gap -q -b -o 6g validation/p9_118625_sys/rerun.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
ID9 := 118625;
LABEL := Concatenation( "p9.", String( ID9 ) );
S := FS39_Group( "p9", 0, ID9 );
Print( "#S ", LABEL, ": |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", nilpotency class ",
       NilpotencyClassOfGroup( S ), ", rank ", RankPGroup( S ), ", abelian invariants ", AbelianInvariants( S ),
       ", |S'| = ", Size( DerivedSubgroup( S ) ), "\n" );
# the descriptions as multisets of (|Out_F(S)| part, sorted essential parts)
Key := function( line )
    local pos;
    pos := PositionSublist( line, "; essentials: " );
    if pos = fail then return [ line, [] ]; fi;
    return [ line{ [ 1 .. pos - 1 ] }, SortedList( List( SplitString( line{ [ pos + 14 .. Length( line ) ] }, ";" ), NormalizedWhitespace ) ) ];
end;
# B's line: label;k;ms;descriptions joined by " | "
BL := Chomp( StringFile( FS39_Path( "validation/p9_118625_sys/b_line.txt" ) ) );
BW := SplitString( BL, ";" );
if BW[1] <> LABEL then Error( "b_line.txt: wrong label" ); fi;
BK := Int( BW[2] );
BD := BL{ [ Length( BW[1] ) + Length( BW[2] ) + Length( BW[3] ) + 4 .. Length( BL ) ] };
BD := List( SplitString( ReplacedString( BD, " | ", "\n" ), "\n" ), NormalizedWhitespace );
if Length( BD ) <> BK then Error( "b_line.txt: ", Length( BD ), " descriptions for k = ", BK ); fi;
# (1) seed 1, as the local loop
FS39_SEED := 1;
t := Runtime();
res1 := FS39_RunStage2( "p9", 0, ID9 );
Print( "#P ", LABEL, " seed 1 (here, resumed from Borel 151): ", Length( res1.descriptions ), " systems, incomplete ",
       res1.incomplete, ", ", Runtime() - t, " ms in this run\n" );
d1 := List( res1.descriptions, NormalizedWhitespace );
Print( "#P seed 1 against helper B: k ", Length( d1 ), " and ", BK, "; same descriptions in the same order: ", d1 = BD,
       "; same multiset: ", SortedList( List( d1, Key ) ) = SortedList( List( BD, Key ) ), "\n" );
# (2) seed 2 from scratch
FS39_SEED := 2;
t := Runtime();
res2 := FS39_Stage2( S, Concatenation( LABEL, " (seed 2)" ), FS39_Path( "validation/p9_118625_sys/stage2_118625_seed2.log" ),
                     FS39_Path( "validation/p9_118625_sys/stage2_118625_seed2_ckpt.txt" ) );
Print( "#P ", LABEL, " seed 2: ", Length( res2.descriptions ), " systems, incomplete ", res2.incomplete, ", ", Runtime() - t, " ms\n" );
o := OutputTextFile( FS39_Path( "validation/p9_118625_sys/systems_118625_seed2.g" ), false );
SetPrintFormattingStatus( o, false );
AppendTo( o, "# the systems of p9.118625, Stage 2 with the random seed 2 (validation/p9_118625_sys/rerun.g)\n" );
AppendTo( o, "P9_CODE := ", CodePcGroup( S ), ";\nP9_SYSTEMS := [\n" );
for i in [ 1 .. Length( res2.data ) ] do
    AppendTo( o, "rec( desc := \"", res2.descriptions[i], "\",\n     data := ", res2.data[i], " ),\n" );
od;
AppendTo( o, "];\n" );
CloseStream( o );
d2 := List( res2.descriptions, NormalizedWhitespace );
Print( "#P seed 1: ", Length( d1 ), " systems; seed 2: ", Length( d2 ), "; same multiset of descriptions: ",
       SortedList( List( d1, Key ) ) = SortedList( List( d2, Key ) ), "\n" );
for x in d1 do Print( "#P   ", x, "\n" ); od;
Print( "#P DONE\n" );
QUIT;
