# check_code.g (14 December 2026): helper A's codes of p9.30641 and p9.30807 (A's work/p9/codes_all.txt, handovers of
# 10:55 and 14:30 UTC) against the groups rebuilt here from validation/c3gen/res9x_2187_6478.txt (unit 34 of
# units9s_manifest.txt: parent 2187#6478, 553 groups, offset 30309, so line = index - 30309; units9s_manifest.txt: "The index of a group in the family is offset + its line number").
#   run (in order39): gap -q -b validation/p9_30807/check_code.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
PORD := 2187; PID := 6478;
Read( FS39_Path( "validation/c3gen/setup9.g" ) );
Check9B( FS39_Path( "validation/c3gen/nodes9x_2187_6478.txt" ) );
LINES9 := SplitString( StringFile( FS39_Path( "validation/c3gen/res9x_2187_6478.txt" ) ), "\n" );
Print( "#N ", Length( LINES9 ), " lines\n" );
for pair in [ [ 30641, 155921098001364143174559841566861057 ], [ 30807, 20138403960341299850409133076870909518677761 ] ] do
    W9 := SplitString( LINES9[pair[1] - 30309], " " );
    if W9[1] <> "R" or Length( W9[2] ) <> 2 * m then Error( "bad line ", pair[1] - 30309 ); fi;
    P9 := List( [ 1 .. m ], i -> [ IntChar( W9[2][2*i-1] ) - 48, IntChar( W9[2][2*i] ) - 48 ] ) * one;
    c := CodePcGroup( MakeS9( P9 ) );
    Print( "#CODE p9.", pair[1], " rebuilt ", c, "; equal to A's code: ", c = pair[2], "\n" );
od;
QUIT;
