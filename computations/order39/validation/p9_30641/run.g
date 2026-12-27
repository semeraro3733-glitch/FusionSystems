# p9.30641 (parent 2187#6478; helper A's handover of 10:55 UTC 14 December 2026): Stage 2 ran out of memory at -o 8g
# in the first Borel subgroup (|Out_F(S)| = 1; 3 B-classes of proto-essential subgroups of orders [ 6561, 6561, 2187 ];
# P of order 6561 with Out/O_3 = GL(5,3) x GL(2,3) and 26 classes of automizer candidates).  Here: Stage 2 with the
# current defaults and InfoFusionSystems at level 2, to see the step that needs the memory; log and checkpoint in this
# directory (a resumed run continues from the checkpoint).
#   run: gap -q -b -o 7g validation/p9_30641/run.g > validation/p9_30641/run.out
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
SetInfoLevel( InfoFusionSystems, 2 );
S := PcGroupCode( 155921098001364143174559841566861057, 3^9 );
Print( "#S |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", class ", NilpotencyClassOfGroup( S ),
       ", rank ", RankPGroup( S ), ", S/S' ", AbelianInvariants( S ), "\n" );
t := Runtime();
res := FS39_Stage2( S, "p9.30641", FS39_Path( "validation/p9_30641/stage2.log" ), FS39_Path( "validation/p9_30641/stage2_ckpt.txt" ) );
Print( "#P p9.30641: ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
Print( "#P DONE\n" );
QUIT;
