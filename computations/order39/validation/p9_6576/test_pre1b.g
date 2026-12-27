# The prefilter of Stage 1b (FS39_PreFilter1b, scripts/stage1b.g) with the SL_2(9) centre filter on (13 December 2026):
# for the sample lines LNS of 2187#6576, the outcome with FS39_USE_SL29 = true and = false.  A string is a rejection by
# the prefilter, fail means that the group goes on to the rest of Stage 1b and to Stage 2.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
PORD := 2187; PID := 6576;
Read( FS_Repo( "order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/stage1b.g" ) );
Read( FS39_Path( "validation/c3gen/setup9.g" ) );
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( LNS ) then LNS := [ 1478, 1774, 887, 2365, 592, 2660, 5320, 1183 ]; fi;
PB_lines := SplitString( StringFile( FS39_Path( "validation/c3gen/res9x_2187_6576.txt" ) ), "\n" );
PB_Group := function( ln )
    local w, P;
    w := SplitString( PB_lines[ln], " " );
    P := List( [ 1 .. m ], i -> [ IntChar( w[2][2*i-1] ) - 48, IntChar( w[2][2*i] ) - 48 ] ) * one;
    return PcGroupCode( CodePcGroup( MakeS9( P ) ), 3^9 );
end;
Print( "# FS39_PREFILTER_E34 = ", FS39_PREFILTER_E34, ", FS39_USE_E34 = ", FS39_USE_E34, ", FS39_USE_SL29 = ", FS39_USE_SL29, "\n" );
for PB_ln in LNS do
    for PB_flag in [ true, false ] do
        FS39_USE_SL29 := PB_flag;
        S := PB_Group( PB_ln );
        t0 := Runtime();
        r := FS39_PreFilter1b( S );
        Print( "# line ", PB_ln, ", FS39_USE_SL29 = ", PB_flag, ": ", r, " (", Runtime() - t0, " ms)\n" );
    od;
od;
Print( "# done\n" );
QUIT;
